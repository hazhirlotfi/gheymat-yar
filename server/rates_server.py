import json
import os
import threading
import time
import urllib.request
from datetime import datetime, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

TGJU = os.environ.get("TGJU_URL", "http://localhost:8787")
HOST = os.environ.get("HOST", "0.0.0.0")
PORT = int(os.environ.get("PORT", "8000"))
INTERVAL = int(os.environ.get("INTERVAL", "60"))

KEYS = {
    "currency": {
        "USD": "price_dollar_rl",
        "EUR": "price_eur",
        "GBP": "price_gbp",
        "AED": "price_aed",
        "TRY": "price_try",
        "CNY": "price_cny",
        "CAD": "price_cad",
        "CHF": "price_chf",
        "SAR": "price_sar",
        "KWD": "price_kwd",
    },
    "gold": {
        "GOLD18": "geram18",
        "MESGHAL": "mesghal",
    },
    "coin": {
        "EMAMI": "sekee",
        "BAHAR": "sekeb",
        "NIM": "nim",
        "ROB": "rob",
    },
}

lock = threading.Lock()
state = {"rates": {}, "updated": None, "last_error": None}


def get_json(url):
    with urllib.request.urlopen(url, timeout=20) as r:
        return json.load(r)


def change_of(item):
    ch = item.get("change") or {}
    percent = ch.get("percent")
    if percent is None:
        return None
    status = ch.get("status")
    if status == "high":
        return round(percent, 2)
    if status == "low":
        return round(-percent, 2)
    return 0.0


def refresh():
    with lock:
        rates = dict(state["rates"])
    errors = []
    fetch_failed = False
    for market, keys in KEYS.items():
        try:
            data = get_json(f"{TGJU}/v1/markets/{market}")
            items = {i["key"]: i for c in data["categories"] for i in c["items"]}
            for code, key in keys.items():
                item = items.get(key)
                if item is None:
                    errors.append(f"{market}/{key} missing")
                    continue
                rates[code] = {
                    "price": item["price"]["value"] // 10,
                    "change": change_of(item),
                }
        except Exception as e:
            fetch_failed = True
            errors.append(f"{market}: {e}")
    with lock:
        state["rates"] = rates
        state["last_error"] = "; ".join(errors) or None
        if not fetch_failed:
            state["updated"] = time.time()


def poll():
    while True:
        refresh()
        with lock:
            err = state["last_error"]
        stamp = datetime.now().strftime("%H:%M:%S")
        print(f"[{stamp}] refresh " + ("ok" if err is None else f"problem: {err}"), flush=True)
        time.sleep(INTERVAL)


class Handler(BaseHTTPRequestHandler):
    def send_json(self, code, payload):
        body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Cache-Control", "no-store")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        path = self.path.split("?")[0]
        if path == "/health":
            self.send_json(200, {"ok": True})
            return
        if path != "/rates":
            self.send_json(404, {"error": "not found"})
            return
        with lock:
            rates = dict(state["rates"])
            updated = state["updated"]
        if not rates:
            self.send_json(503, {"error": "warming up"})
            return
        stale = updated is None or time.time() - updated > INTERVAL * 3
        self.send_json(
            200,
            {
                "source": "tgju.org",
                "updated_at": datetime.fromtimestamp(
                    updated or 0, tz=timezone.utc
                ).isoformat(),
                "stale": stale,
                "rates": rates,
            },
        )

    def log_message(self, *args):
        pass


if __name__ == "__main__":
    threading.Thread(target=poll, daemon=True).start()
    print(f"rates server on http://{HOST}:{PORT}/rates  (TGJU at {TGJU}, every {INTERVAL}s)", flush=True)
    ThreadingHTTPServer((HOST, PORT), Handler).serve_forever()
