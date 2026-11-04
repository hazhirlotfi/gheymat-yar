"""Polls the Telegram channels, parses the newest rate post of each one,
averages them and writes rates.json.

First run asks for your phone number + login code (creates rates.session).
"""

import asyncio
import json
import logging
import os
import time
import base64
from pathlib import Path
from urllib.parse import parse_qs, urlparse

from dotenv import load_dotenv
from telethon import TelegramClient
from telethon.network.connection.tcpmtproxy import (
    ConnectionTcpMTProxyRandomizedIntermediate,
)
from telethon.errors import FloodWaitError

from aggregate import aggregate
from rate_parser import parse_rates

load_dotenv()
API_ID = int(os.environ["TG_API_ID"])
API_HASH = os.environ["TG_API_HASH"]
CHANNELS = [
    c.strip().lstrip("@") for c in os.environ["TG_CHANNELS"].split(",") if c.strip()
]
POLL_SECONDS = int(os.getenv("POLL_SECONDS", "60"))
MAX_AGE_MIN = int(os.getenv("MAX_AGE_MINUTES", "120"))
OUTLIER_PCT = float(os.getenv("OUTLIER_PCT", "0.03"))
OUT_FILE = Path(os.getenv("OUT_FILE", "rates.json"))
HISTORY_FILE = Path(os.getenv("HISTORY_FILE", "history.json"))
MSG_LIMIT = 15  # how many recent posts to look through per channel
logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s")
log = logging.getLogger("collector")


MIN_FIELDS = 4  # a post must yield at least this many rates to count
TG_PROXY_URL = os.getenv("TG_PROXY_URL", "").strip()


import base64
from urllib.parse import urlparse, parse_qs

from telethon import TelegramClient
from telethon.network.connection import ConnectionTcpMTProxyRandomizedIntermediate


def create_telegram_client():
    """Create a Telegram client, optionally routing it through an MTProxy URL."""

    if not TG_PROXY_URL:
        log.info("TG_PROXY_URL is not set; connecting directly to Telegram")
        return TelegramClient("rates", API_ID, API_HASH)

    parsed = urlparse(TG_PROXY_URL)
    params = parse_qs(parsed.query)

    server = params.get("server", [None])[0]
    port = params.get("port", [None])[0]
    secret = params.get("secret", [None])[0]

    if not all((server, port, secret)):
        raise ValueError(
            "Invalid TG_PROXY_URL: expected a Telegram MTProxy link containing "
            "server, port, and secret parameters"
        )

    try:
        port = int(port)
    except ValueError as exc:
        raise ValueError("Invalid Telegram MTProxy port in TG_PROXY_URL") from exc

    try:
        padded_secret = secret + "=" * (-len(secret) % 4)
        secret = base64.urlsafe_b64decode(padded_secret).hex()
    except Exception as exc:
        raise ValueError("Invalid Telegram MTProxy secret") from exc

    log.info("Using Telegram MTProxy at %s:%s", server, port)

    return TelegramClient(
        "rates",
        API_ID,
        API_HASH,
        connection=ConnectionTcpMTProxyRandomizedIntermediate,
        proxy=(server, port, secret),
    )


async def latest_from_channel(client, ch):
    async for msg in client.iter_messages(ch, limit=MSG_LIMIT):
        rates = parse_rates(msg.message or "")
        if len(rates) >= MIN_FIELDS:
            # edit_date: these bots usually edit one message instead of posting new ones
            t = msg.edit_date or msg.date
            return {"time": t, "rates": rates}
    return None


def write_atomic(data, path=OUT_FILE):
    tmp = path.with_suffix(".tmp")
    tmp.write_text(json.dumps(data, ensure_ascii=False, indent=2), encoding="utf-8")
    tmp.replace(path)


def add_change(result, history):
    """Adds "change" (% vs the oldest price in the last 24h, needs >=30 min of
    history) to every rate. history = {key: [[unix_ts, price], ...]}"""
    now = time.time()
    for key, r in result["rates"].items():
        points = [p for p in history.get(key, []) if now - p[0] <= 86400]
        if not result["stale"] and (not points or now - points[-1][0] >= 600):
            points.append([now, r["price"]])
        history[key] = points
        change = None
        if points and now - points[0][0] >= 1800 and points[0][1]:
            change = round((r["price"] - points[0][1]) / points[0][1] * 100, 2)
        r["change"] = change


def load_history():
    try:
        return json.loads(HISTORY_FILE.read_text(encoding="utf-8"))
    except Exception:
        return {}


async def main():
    snapshots = {}
    history = load_history()
    async with create_telegram_client() as client:
        while True:
            for ch in CHANNELS:
                try:
                    snap = await latest_from_channel(client, ch)
                    if snap:
                        snapshots[ch] = snap
                    else:
                        log.warning("%s: no parseable post found (format changed?)", ch)
                except FloodWaitError as e:
                    log.warning("flood wait %ss", e.seconds)
                    await asyncio.sleep(e.seconds + 1)
                except Exception as e:  # keep the old snapshot, try again next cycle
                    log.error("%s: %s", ch, e)
            if snapshots:
                result = aggregate(snapshots, MAX_AGE_MIN, OUTLIER_PCT)
                add_change(result, history)
                write_atomic(history, HISTORY_FILE)
                write_atomic(result)
                log.info("rates.json updated (%d channels)", len(snapshots))
            await asyncio.sleep(POLL_SECONDS)


if __name__ == "__main__":
    asyncio.run(main())
