import json
import re
import time
import urllib.parse
import urllib.request
from pathlib import Path

ROOT = Path("assets/images")
CREDITS = Path("tools/phone_image_credits.txt")
API = "https://commons.wikimedia.org/w/api.php"
UA = "GheymatYarImageFetcher/0.1 (personal dev tool; you@example.com)"
VARIANT_WORDS = {"pro", "plus", "max", "ultra", "fe", "lite", "mini", "edge"}

GROUPS = {
    "phones": {
        "a56": "Galaxy A56",
        "redmi_note_14": "Redmi Note 14",
        "iphone_16": "iPhone 16",
        "s24_fe": "Galaxy S24 FE",
        "s25_fe": "Galaxy S25 FE",
        "s25_ultra": "Galaxy S25 Ultra",
        "s26_ultra": "Galaxy S26 Ultra",
        "redmi_note_14_pro": "Redmi Note 14 Pro",
        "redmi_15c": "Redmi 15C",
        "poco_c71": "Poco C71",
    },
    "laptops": {
        "rog_strix_g16": "ROG Strix G16",
        "rog_strix_g18": "ROG Strix G18",
        "macbook_pro_14": "MacBook Pro",
        "macbook_air_15": "MacBook Air",
        "lenovo_loq": "Lenovo LOQ",
        "victus_15": "Victus 15",
        "expertbook": "ExpertBook",
        "omnibook_5": "OmniBook 5",
        "vivobook_15": "Vivobook 15",
        "ideapad_slim_3": "IdeaPad Slim 3",
        "lenovo_v15": "Lenovo V15",
        "hp_255": "HP 255",
        "ideapad_1": "IdeaPad 1",
    },
    "cars": {
        "peugeot_207": [("Peugeot 207i Iran Khodro", "207"), ("Peugeot 207i", "207")],
        "dena": [("Iran Khodro Dena", "dena"), ("IKCO Dena", "dena")],
        "tara": [("Iran Khodro Tara", "tara"), ("IKCO Tara", "tara")],
        "soren": [("Iran Khodro Soren", "soren"), ("Samand Soren", "soren")],
        "sahand": [("Saipa Sahand", "sahand")],
        "saina": [("Saipa Saina", "saina"), ("Saipa Saina Iran", "saina")],
        "quick": [("Saipa Quick", "saipa quick")],
        "shahin": [("Saipa Shahin", "shahin")],
        "atlas": [("Saipa Atlas", "saipa atlas")],
        "saipa_151": [("Saipa 151", "151"), ("Saipa Pride 151", "151")],
    },
}


def words(text):
    return re.findall(r"[a-z0-9]+", text.lower())


def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent": UA})
    with urllib.request.urlopen(req, timeout=30) as r:
        return r.read()


def search(query):
    params = {
        "action": "query",
        "format": "json",
        "generator": "search",
        "gsrnamespace": 6,
        "gsrsearch": f"{query} filetype:bitmap",
        "gsrlimit": 20,
        "prop": "imageinfo",
        "iiprop": "url|mime|extmetadata",
        "iiurlwidth": 600,
    }
    data = json.loads(fetch(API + "?" + urllib.parse.urlencode(params)))
    pages = data.get("query", {}).get("pages", {}).values()
    return sorted(pages, key=lambda p: p.get("index", 0))


def matches(title, must, strict):
    name = title.removeprefix("File:").rsplit(".", 1)[0]
    t, q = words(name), words(must)
    if strict:
        return all(w in t for w in q) and not any(
            w in VARIANT_WORDS and w not in q for w in t
        )
    return all(any(tok.startswith(w) for tok in t) for w in q)


def pick(candidates, strict):
    for query, must in candidates:
        for page in search(query):
            info = (page.get("imageinfo") or [{}])[0]
            if info.get("mime") == "image/jpeg" and matches(page["title"], must, strict):
                return page["title"], info
        time.sleep(1)
    return None


def candidates_of(value):
    if isinstance(value, str):
        return [(value, value)]
    return value


def main():
    CREDITS.parent.mkdir(parents=True, exist_ok=True)
    for group, items in GROUPS.items():
        out = ROOT / group
        out.mkdir(parents=True, exist_ok=True)
        for stem, value in items.items():
            target = out / f"{stem}.jpg"
            if target.exists():
                print(f"skip  {group}/{stem} (already exists)")
                continue
            try:
                found = pick(candidates_of(value), strict=group != "cars")
                if not found:
                    print(f"miss  {group}/{stem}")
                else:
                    title, info = found
                    target.write_bytes(fetch(info.get("thumburl") or info["url"]))
                    meta = info.get("extmetadata", {})
                    artist = re.sub(r"<[^>]+>", "", meta.get("Artist", {}).get("value", "?"))
                    lic = meta.get("LicenseShortName", {}).get("value", "?")
                    with CREDITS.open("a", encoding="utf-8") as f:
                        f.write(f"{group}/{stem}.jpg | {title} | {artist} | {lic} | {info.get('descriptionurl', '')}\n")
                    print(f"ok    {group}/{stem} <- {title}")
            except Exception as e:
                print(f"error {group}/{stem}: {e}")
            time.sleep(1)


if __name__ == "__main__":
    main()
