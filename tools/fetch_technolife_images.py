#!/usr/bin/env python3
"""Refresh Gheymat Yar product images from Technolife.

Run from the project root:
    python tools/fetch_technolife_images.py

Downloads only publicly returned product images. It does not bypass login,
CAPTCHA, access controls, or rate limits. Existing images are left untouched
when a request fails or an unexpected image format is returned.
"""
from __future__ import annotations

import json
import re
import time
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urljoin
from urllib.request import Request, urlopen

BASE = "https://www.technolife.com"
PROJECT = Path(__file__).resolve().parents[1]
ASSETS = PROJECT / "assets" / "images"
API_HEADERS = {
    "User-Agent": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
                  "(KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36",
    "Accept": "application/json",
    "Content-Type": "application/json",
    "Accept-Language": "fa-IR,fa;q=0.9,en;q=0.8",
    "Referer": BASE + "/",
    "Origin": BASE,
}
IMAGE_HEADERS = {
    "User-Agent": API_HEADERS["User-Agent"],
    "Accept": "image/avif,image/webp,image/apng,image/*,*/*;q=0.8",
    "Referer": BASE + "/",
}

# The product image filenames are the names already used by the Flutter pages.
PHONES = {
    "a56": ("سامسونگ گلکسی A56", (("a56",),)),
    "redmi_note_14": ("شیائومی ردمی نوت ۱۴", (("redmi", "note", "14"), ("ردمی", "نوت", "14"))),
    "iphone_16": ("آیفون ۱۶", (("iphone", "16"), ("آیفون", "16"))),
    "s24_fe": ("سامسونگ گلکسی S24 FE", (("s24", "fe"),)),
    "s25_fe": ("سامسونگ گلکسی S25 FE", (("s25", "fe"),)),
    "s25_ultra": ("سامسونگ گلکسی S25 اولترا", (("s25", "ultra"), ("s25", "اولترا"))),
    "s26_ultra": ("سامسونگ گلکسی S26 اولترا", (("s26", "ultra"), ("s26", "اولترا"))),
    "redmi_note_14_pro": ("شیائومی ردمی نوت ۱۴ پرو", (("redmi", "note", "14", "pro"), ("ردمی", "نوت", "14", "پرو"))),
    "redmi_15c": ("شیائومی ردمی ۱۵C", (("redmi", "15c"), ("ردمی", "15c"))),
    "poco_c71": ("شیائومی پوکو C71", (("poco", "c71"), ("پوکو", "c71"))),
}

LAPTOPS = {
    "rog_strix_g16": ("ایسوس ROG Strix G16", (("rog", "strix", "g16"),)),
    "macbook_pro_14": ("اپل مک بوک پرو ۱۴", (("macbook", "pro"), ("مک", "بوک", "پرو"))),
    "rog_strix_g18": ("ایسوس ROG Strix G18", (("rog", "strix", "g18"),)),
    "macbook_air_15": ("اپل مک بوک ایر ۱۵", (("macbook", "air"), ("مک", "بوک", "ایر"))),
    "lenovo_loq": ("لنوو LOQ 15", (("loq", "15"),)),
    "victus_15": ("اچ پی Victus 15", (("victus", "15"),)),
    "expertbook": ("ایسوس ExpertBook", (("expertbook",),)),
    "omnibook_5": ("اچ پی OmniBook 5", (("omnibook", "5"),)),
    "vivobook_15": ("ایسوس Vivobook 15", (("vivobook", "15"),)),
    "ideapad_slim_3": ("لنوو IdeaPad Slim 3", (("ideapad", "slim", "3"),)),
    "lenovo_v15": ("لنوو V15 G4", (("v15",),)),
    "hp_255": ("اچ پی 255R G10", (("255r", "g10"), ("255", "g10"))),
    "ideapad_1": ("لنوو IdeaPad 1 15IJL7", (("ideapad", "15ijl7"), ("ideapad", "1"))),
}

# Known category URLs from Technolife's public navigation. Desktop/computer
# categories are discovered from the live navigation tree to avoid guessing.
CATEGORY_URLS = {
    "phones": "category/mobile/mobile-phone",
    "laptops": "category/laptop-equipment/laptop",
}

SEARCH_QUERY = """query search ($text: String!) {
  search (text: $text) { products { name code image } }
}"""
NAV_QUERY = "query { getNavBar }"
CATEGORY_QUERY = """query get_menu_products ($url: String, $filterObj: filter_obj) {
  get_menu_products (url: $url, filterObj: $filterObj) {
    results { name code image normal_price discount discounted_price marketing_group available deadline }
    count
  }
}"""
HOME_QUERY = """query {
  get_landing_page {
    type componentConfig { title }
    banners { link title alt }
    product_tabs {
      TabTitle
      TabContent { name code image normal_price discount discounted_price marketing_group available deadline }
    }
  }
}"""


def normalize(value: str) -> str:
    table = str.maketrans({"۰":"0", "۱":"1", "۲":"2", "۳":"3", "۴":"4", "۵":"5",
                           "۶":"6", "۷":"7", "۸":"8", "۹":"9", "ي":"ی", "ك":"ک"})
    value = value.lower().translate(table).replace("\u200c", " ")
    value = re.sub(r"[^a-z0-9آ-ی]+", " ", value)
    return " ".join(value.split())


def gql(service: str, query: str, variables: dict | None = None) -> dict:
    payload = json.dumps({"query": query, "variables": variables or {}}, ensure_ascii=False).encode("utf-8")
    req = Request(f"{BASE}/{service}", data=payload, headers=API_HEADERS, method="POST")
    with urlopen(req, timeout=35) as response:
        body = response.read()
        content_type = response.headers.get("Content-Type", "")
    if "json" not in content_type.lower():
        raise RuntimeError(f"Technolife returned non-JSON content from /{service}; it may be a bot-check page.")
    decoded = json.loads(body.decode("utf-8"))
    if decoded.get("errors"):
        messages = "; ".join(str(e.get("message", e)) for e in decoded["errors"])
        raise RuntimeError(f"GraphQL error at /{service}: {messages}")
    return decoded.get("data") or {}


def search_product(query: str, token_groups: tuple[tuple[str, ...], ...]) -> dict | None:
    data = gql("searchapi", SEARCH_QUERY, {"text": query})
    products = (data.get("search") or {}).get("products") or []
    for product in products:
        name = normalize(product.get("name") or "")
        if product.get("image") and any(all(normalize(token) in name.split() for token in group)
                                         for group in token_groups):
            return product
    return None


def image_bytes(image: str) -> bytes:
    url = urljoin(BASE, image)
    req = Request(url, headers=IMAGE_HEADERS)
    with urlopen(req, timeout=35) as response:
        data = response.read()
        content_type = response.headers.get("Content-Type", "").lower()
    # The Technolife product CDN currently serves these image paths as WebP.
    if not (len(data) >= 12 and data[:4] == b"RIFF" and data[8:12] == b"WEBP"):
        raise RuntimeError(f"Unexpected image data ({content_type or 'unknown'}); expected WebP.")
    return data


def save_image(image: str | None, folder: Path, stem: str) -> str | None:
    if not image:
        return None
    destination = folder / f"{safe_stem(stem)}.webp"
    data = image_bytes(image)
    folder.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(data)
    return str(destination.relative_to(PROJECT))


def safe_stem(value: str) -> str:
    value = re.sub(r"[^a-zA-Z0-9_-]+", "_", value).strip("_")
    return value[:90] or "product"


def fetch_exact_models(group: str, configs: dict) -> list[dict]:
    folder = ASSETS / group
    folder.mkdir(parents=True, exist_ok=True)
    manifest = []
    for index, (stem, (query, tokens)) in enumerate(configs.items(), 1):
        try:
            product = search_product(query, tokens)
            if not product:
                print(f"[MISS] {group}/{stem}: no matching result for {query}")
            else:
                local = save_image(product.get("image"), folder, stem)
                manifest.append({"group": group, "name": product.get("name"), "code": product.get("code"),
                                 "image_url": urljoin(BASE, product["image"]), "local_image": local})
                print(f"[ OK ] {group}/{stem}: {product.get('name')}")
        except (HTTPError, URLError, TimeoutError, OSError, ValueError, RuntimeError) as exc:
            print(f"[FAIL] {group}/{stem}: {exc}")
        if index < len(configs):
            time.sleep(0.8)
    return manifest


def flatten_nav(nodes, parents=()):
    found = []
    for node in nodes or []:
        title = (node.get("title") or "").strip()
        raw_url = (node.get("url_name") or "").lstrip("/")
        path = parents + ((title,) if title else ())
        if raw_url.startswith("category/"):
            found.append((title, raw_url, path))
        found.extend(flatten_nav(node.get("children") or [], path))
    return found


def discover_computer_categories() -> list[str]:
    data = gql("shop_tree_ts", NAV_QUERY)
    tree = data.get("getNavBar") or {}
    candidates = []
    for title, url, path in flatten_nav(tree.get("children") or []):
        text = normalize(" ".join(path) + " " + title)
        has_computer = any(word in text for word in ("کامپیوتر", "رایانه", "desktop", "all in one", "mini pc", "مینی پی سی"))
        excluded = any(word in text for word in ("لوازم جانبی", "قطعات", "ماوس", "کیبورد", "مانیتور", "پرینتر"))
        if has_computer and not excluded:
            candidates.append(url)
    # Prefer the deepest matching paths and remove parent paths when a child exists.
    unique = list(dict.fromkeys(candidates))
    leaves = [u for u in unique if not any(v.startswith(u.rstrip("/") + "/") for v in unique)]
    return leaves or unique[:3]


def fetch_category_best_sellers(label: str, url: str, output_prefix: str, limit: int = 20) -> list[dict]:
    variables = {"url": "/" + url.lstrip("/"),
                 "filterObj": {"limit": limit, "skip": 0, "ordering": "order-desc",
                               "available": True, "page_type": "dynamic"}}
    data = gql("shop_plp", CATEGORY_QUERY, variables)
    result = data.get("get_menu_products") or {}
    products = result.get("results") or []
    folder = ASSETS / ("computers" if label == "computers" else "popular")
    saved = []
    for product in products:
        code = safe_stem(product.get("code") or product.get("name") or "item")
        try:
            local = save_image(product.get("image"), folder, f"{output_prefix}_{code}")
            if local:
                saved.append({"section": f"best_selling_{label}", "name": product.get("name"),
                              "code": product.get("code"), "image_url": urljoin(BASE, product["image"]),
                              "local_image": local})
        except (HTTPError, URLError, TimeoutError, OSError, ValueError, RuntimeError) as exc:
            print(f"[FAIL] popular/{output_prefix}_{code}: {exc}")
        time.sleep(0.25)
    print(f"[ OK ] {label}: saved {len(saved)} best-selling category images (of {len(products)} results)")
    return saved


def fetch_home_popular() -> list[dict]:
    data = gql("shop_landing", HOME_QUERY)
    sections = data.get("get_landing_page") or []
    keywords = ("محبوب", "پرفروش", "پرطرفدار", "popular", "best seller", "bestseller")
    saved = []
    for section in sections:
        component_title = ((section.get("componentConfig") or {}).get("title") or "").strip()
        for tab in section.get("product_tabs") or []:
            tab_title = (tab.get("TabTitle") or "").strip()
            label = " ".join(x for x in (component_title, tab_title) if x)
            normalized = normalize(label)
            if not any(normalize(k) in normalized for k in keywords):
                continue
            for product in tab.get("TabContent") or []:
                code = safe_stem(product.get("code") or product.get("name") or "item")
                try:
                    local = save_image(product.get("image"), ASSETS / "popular", f"home_{code}")
                    if local:
                        saved.append({"section": label or "homepage_popular", "name": product.get("name"),
                                      "code": product.get("code"), "image_url": urljoin(BASE, product["image"]),
                                      "local_image": local})
                except (HTTPError, URLError, TimeoutError, OSError, ValueError, RuntimeError) as exc:
                    print(f"[FAIL] homepage popular {code}: {exc}")
                time.sleep(0.25)
    if saved:
        print(f"[ OK ] Technolife homepage popular section(s): saved {len(saved)} images")
    else:
        print("[INFO] No homepage section explicitly titled popular/bestselling was returned.")
    return saved


def main() -> int:
    print("Gheymat Yar — Technolife image scraper")
    print("Images are downloaded as local Flutter assets; no runtime scraping in the app.\n")
    all_items = []

    print("1/5 — Refreshing existing phone images")
    all_items += fetch_exact_models("phones", PHONES)

    print("\n2/5 — Refreshing existing laptop images")
    all_items += fetch_exact_models("laptops", LAPTOPS)

    print("\n3/5 — Collecting popular products from the homepage")
    try:
        all_items += fetch_home_popular()
    except (HTTPError, URLError, TimeoutError, OSError, ValueError, RuntimeError) as exc:
        print(f"[WARN] Homepage popular section could not be read: {exc}")

    print("\n4/5 — Collecting best-selling phones and laptops")
    for label, url, prefix in (
        ("phones", CATEGORY_URLS["phones"], "phone"),
        ("laptops", CATEGORY_URLS["laptops"], "laptop"),
    ):
        try:
            all_items += fetch_category_best_sellers(label, url, prefix)
        except (HTTPError, URLError, TimeoutError, OSError, ValueError, RuntimeError) as exc:
            print(f"[WARN] {label} best-seller category unavailable: {exc}")
        time.sleep(0.8)

    print("\n5/5 — Discovering desktop/computer categories and best sellers")
    try:
        computer_urls = discover_computer_categories()
        if not computer_urls:
            print("[INFO] No desktop/computer category was found in Technolife navigation.")
        for index, url in enumerate(computer_urls, 1):
            try:
                all_items += fetch_category_best_sellers("computers", url, f"computer{index}")
            except (HTTPError, URLError, TimeoutError, OSError, ValueError, RuntimeError) as exc:
                print(f"[WARN] computer category {url} unavailable: {exc}")
            time.sleep(0.8)
    except (HTTPError, URLError, TimeoutError, OSError, ValueError, RuntimeError) as exc:
        print(f"[WARN] Could not inspect computer categories: {exc}")

    manifest_path = ASSETS / "popular" / "technolife_popular_products.json"
    manifest_path.parent.mkdir(parents=True, exist_ok=True)
    manifest_path.write_text(json.dumps(all_items, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"\nDone. Saved {len(all_items)} image records.")
    print(f"Manifest: {manifest_path.relative_to(PROJECT)}")
    print("If Technolife returns HTTP 403/429, stop and retry later; this script does not bypass those controls.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
