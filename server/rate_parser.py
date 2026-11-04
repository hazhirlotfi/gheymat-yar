"""Parses one Telegram rate-post (Persian) into {key: number}.

Keyword-based on the LABEL (text before the first ':'), so small format
differences between channels don't break it. Add aliases in LABELS to
support new wording.
"""
import re

_DIGITS = str.maketrans("۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩", "01234567890123456789")

# Keys match the liveKey values in the Flutter app (rates.dart).
# Order matters: first match wins. Keywords are compared after normalisation
# (Arabic ي/ك -> ی/ک, ZWNJ removed, digits -> ASCII).
LABELS = [
    ("OUNCE",   ["انس"]),             # before USD: "انس جهانی ... دلار"
    ("GOLD18",  ["طلای18", "طلا18", "18عیار"]),
    ("MESGHAL", ["مثقال"]),
    ("BAHAR",   ["بهار"]),            # before EMAMI
    ("NIM",     ["نیمسکه", "نیم"]),
    ("ROB",     ["ربع"]),
    ("GRAM",    ["گرمی"]),
    ("EMAMI",   ["امامی", "تمامسکه"]),
    ("USDT",    ["تتر"]),
    ("CAD",     ["دلارکانادا", "کانادا"]),   # before USD
    ("USD",     ["دلار"]),
    ("EUR",     ["یورو"]),
    ("GBP",     ["پوند"]),
    ("AED",     ["درهم"]),
    ("TRY",     ["لیرترکیه", "لیر"]),
    ("CNY",     ["یوان"]),
    ("CHF",     ["فرانک"]),
    ("SAR",     ["ریالعربستان", "ریالسعودی"]),
    ("KWD",     ["دینارکویت", "دینار"]),
]

_NUM = re.compile(r"\d+(?:\.\d+)?")


def normalize(s: str) -> str:
    s = s.translate(_DIGITS)
    s = s.replace("ي", "ی").replace("ك", "ک")
    s = s.replace("\u200c", "").replace("\u200f", "").replace("\u200e", "")
    return s


def _label_key(label: str):
    label = normalize(label)
    label = re.sub(r"\s+", "", label)  # "طلای 18" == "طلای18"
    for key, words in LABELS:
        if any(normalize(w).replace(" ", "") in label for w in words):
            return key
    return None


def _to_number(value: str):
    v = normalize(value)
    v = v.replace("٫", ".")
    v = re.sub(r"[,٬،]", "", v)
    m = _NUM.search(v)
    if not m:
        return None
    n = float(m.group())
    return int(n) if n.is_integer() else n


def parse_rates(text: str) -> dict:
    out = {}
    for line in text.splitlines():
        if ":" not in line and "：" not in line:
            continue
        label, _, value = line.replace("：", ":").partition(":")
        key = _label_key(label)
        if not key or key in out:
            continue
        n = _to_number(value)
        if n is not None and n > 0:
            out[key] = n
    return out


if __name__ == "__main__":
    sample = """💰 نرخ لحظه‌ای ارز، طلا و سکه

💱 ارز
💵 دلار: 272,400 تومان
₮ تتر: 271,425 تومان
💶 یورو: 304,700 تومان
💷 پوند: 365,600 تومان
💠 درهم: 74,150 تومان

🥇 طلا
🌍 انس جهانی: 3,926.47 دلار
✨ طلای ۱۸ عیار: 25,497,483 تومان
⚖️ مثقال طلا: 110,450,000 تومان

🪙 سکه
🔸 امامی: 261,500,000 تومان
🔸 نیم سکه: 139,500,000 تومان
🔸 ربع سکه: 75,500,000 تومان
🔸 گرمی: 37,000,000 تومان

🕒 آخرین بروزرسانی
سه‌شنبه ۱۲ آبان ۱۴۰۵ | ۲۰:۳۰
@RateRooz"""
    for k, v in parse_rates(sample).items():
        print(k, v)
