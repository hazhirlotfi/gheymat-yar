#!/usr/bin/env python3
"""
Refresh GheymatYar's bundled phone images from Technolife.

Run from the project root:
    python tools/fetch_phone_images_technolife.py

This is a build-time asset fetcher. It does not make network requests from
the Flutter app when a user opens the phone category.
"""

from __future__ import annotations

import json
import re
import time
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urljoin
from urllib.request import Request, urlopen

BASE_URL = "https://www.technolife.com"
API_URL = f"{BASE_URL}/searchapi"
PROJECT_ROOT = Path(__file__).resolve().parents[1]
IMAGE_DIR = PROJECT_ROOT / "assets" / "images" / "phones"

# Each query is intentionally specific. The model tokens prevent a search for
# "Redmi Note 14" from accidentally selecting the Pro model (or vice versa).
PHONES = {
    "a56": {
        "query": "سامسونگ گلکسی A56",
        "match": (("a56",),),
    },
    "redmi_note_14": {
        "query": "شیائومی ردمی نوت ۱۴",
        "match": (("redmi", "note", "14"), ("ردمی", "نوت", "14")),
    },
    "iphone_16": {
        "query": "آیفون ۱۶",
        "match": (("iphone", "16"), ("آیفون", "16")),
    },
    "s24_fe": {
        "query": "سامسونگ گلکسی S24 FE",
        "match": (("s24", "fe"),),
    },
    "s25_fe": {
        "query": "سامسونگ گلکسی S25 FE",
        "match": (("s25", "fe"),),
    },
    "s25_ultra": {
        "query": "سامسونگ گلکسی S25 اولترا",
        "match": (("s25", "ultra"), ("s25", "اولترا")),
    },
    "s26_ultra": {
        "query": "سامسونگ گلکسی S26 اولترا",
        "match": (("s26", "ultra"), ("s26", "اولترا")),
    },
    "redmi_note_14_pro": {
        "query": "شیائومی ردمی نوت ۱۴ پرو",
        "match": (("redmi", "note", "14", "pro"), ("ردمی", "نوت", "14", "پرو")),
    },
    "redmi_15c": {
        "query": "شیائومی ردمی ۱۵C",
        "match": (("redmi", "15c"), ("ردمی", "15c")),
    },
    "poco_c71": {
        "query": "شیائومی پوکو C71",
        "match": (("poco", "c71"), ("پوکو", "c71")),
    },
}

GRAPHQL_QUERY = """
query search ($text: String!) {
  search (text: $text) {
    products {
      name
      code
      image
    }
  }
}
"""

HEADERS = {
    "User-Agent": (
        "Mozilla/5.0 (X11; Linux x86_64) "
        "AppleWebKit/537.36 (KHTML, like Gecko) "
        "Chrome/128.0.0.0 Safari/537.36"
    ),
    "Accept": "application/json",
    "Content-Type": "application/json",
    "Accept-Language": "fa-IR,fa;q=0.9,en;q=0.8",
    "Referer": f"{BASE_URL}/",
    "Origin": BASE_URL,
}


def normalize_text(value: str) -> str:
    """Normalize Persian digits/letters and collapse whitespace."""
    translation = str.maketrans({
        "۰": "0", "۱": "1", "۲": "2", "۳": "3", "۴": "4",
        "۵": "5", "۶": "6", "۷": "7", "۸": "8", "۹": "9",
        "ي": "ی", "ك": "ک",
    })
    value = value.lower().translate(translation)
    value = re.sub(r"[\u200c\u200f]", " ", value)
    value = re.sub(r"[^a-z0-9آ-ی]+", " ", value)
    return " ".join(value.split())


def matches_model(product_name: str, token_groups: tuple[tuple[str, ...], ...]) -> bool:
    name = normalize_text(product_name)
    return any(
        all(normalize_text(token) in name.split() for token in group)
        for group in token_groups
    )


def post_graphql(query_text: str) -> dict:
    payload = json.dumps({
        "query": GRAPHQL_QUERY,
        "variables": {"text": query_text},
    }).encode("utf-8")

    request = Request(API_URL, data=payload, headers=HEADERS, method="POST")

    with urlopen(request, timeout=30) as response:
        body = response.read()
        content_type = response.headers.get("Content-Type", "")
        if "json" not in content_type.lower():
            raise RuntimeError(
                "Technolife did not return JSON. It may be showing a bot-check page."
            )

    data = json.loads(body.decode("utf-8"))

    if data.get("errors"):
        messages = "; ".join(
            str(error.get("message", error)) for error in data["errors"]
        )
        raise RuntimeError(f"Technolife GraphQL error: {messages}")

    return data.get("data") or {}


def find_product(config: dict) -> dict | None:
    data = post_graphql(config["query"])
    products = (data.get("search") or {}).get("products") or []

    for product in products:
        name = product.get("name") or ""
        if product.get("image") and matches_model(name, config["match"]):
            return product

    return None


def download_image(image_path: str, destination: Path) -> None:
    image_url = urljoin(BASE_URL, image_path)
    request = Request(image_url, headers={
        "User-Agent": HEADERS["User-Agent"],
        "Accept": "image/avif,image/webp,image/apng,image/*,*/*;q=0.8",
        "Referer": f"{BASE_URL}/",
    })

    with urlopen(request, timeout=30) as response:
        content_type = response.headers.get("Content-Type", "").lower()
        image_bytes = response.read()

    # Technolife serves these product image paths as WebP, even when the URL
    # suffix looks like .png. Verify the actual file signature before saving.
    if not (len(image_bytes) >= 12
            and image_bytes[:4] == b"RIFF"
            and image_bytes[8:12] == b"WEBP"):
        raise RuntimeError(
            f"Unexpected image format ({content_type or 'unknown'}); "
            "expected WebP. Existing asset was left untouched."
        )

    destination.parent.mkdir(parents=True, exist_ok=True)
    destination.write_bytes(image_bytes)


def main() -> int:
    IMAGE_DIR.mkdir(parents=True, exist_ok=True)
    succeeded = 0
    failed = 0

    print("Refreshing GheymatYar phone images from Technolife...")
    print(f"Destination: {IMAGE_DIR}\n")

    for index, (stem, config) in enumerate(PHONES.items(), start=1):
        destination = IMAGE_DIR / f"{stem}.webp"

        try:
            product = find_product(config)
            if not product:
                print(f"[MISS] {stem}: no exact model match found for {config['query']}")
                failed += 1
                time.sleep(0.6)
                continue

            download_image(product["image"], destination)
            print(f"[ OK ] {stem}: {product.get('name')} -> {destination.name}")
            succeeded += 1

        except HTTPError as error:
            print(f"[FAIL] {stem}: HTTP {error.code} from Technolife")
            failed += 1
        except URLError as error:
            print(f"[FAIL] {stem}: network error: {error.reason}")
            failed += 1
        except (TimeoutError, OSError, ValueError, RuntimeError) as error:
            print(f"[FAIL] {stem}: {error}")
            failed += 1

        # Keep requests sequential and gentle toward the source website.
        if index < len(PHONES):
            time.sleep(0.8)

    print(f"\nFinished: {succeeded} updated, {failed} failed.")
    if failed:
        print("Failed downloads do not overwrite existing image assets.")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
