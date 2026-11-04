"""Combine the latest post of every channel into one averaged rate set."""
from datetime import datetime, timezone
from statistics import mean, median


def aggregate(snapshots: dict, max_age_min: int = 120, outlier_pct: float = 0.03):
    """snapshots: {channel: {"time": aware datetime, "rates": {key: number}}}

    - channels whose last post is older than max_age_min are ignored
    - if every channel is that old, their data is still used but "stale": true
    - per key: with >=3 values, anything further than outlier_pct from the
      median is dropped, then the rest is averaged
    - updated_at = time of the newest post that was used
    """
    now = datetime.now(timezone.utc)
    status, fresh = {}, {}
    for ch, snap in snapshots.items():
        age = (now - snap["time"]).total_seconds() / 60
        status[ch] = {"age_minutes": round(age, 1), "used": age <= max_age_min}
        if age <= max_age_min:
            fresh[ch] = snap
    stale = not fresh
    used = snapshots if stale else fresh
    for ch in used:
        status[ch]["used"] = True

    result = {}
    for key in sorted({k for s in used.values() for k in s["rates"]}):
        nums = [s["rates"][key] for s in used.values() if key in s["rates"]]
        kept = nums
        if len(nums) >= 3:
            med = median(nums)
            kept = [v for v in nums if abs(v - med) / med <= outlier_pct] or nums
        avg = mean(kept)
        result[key] = {
            "price": round(avg, 2) if avg < 10000 else round(avg),
            "min": min(nums),
            "max": max(nums),
            "sources": len(kept),
            "of": len(nums),
        }

    newest = max(s["time"] for s in used.values())
    return {
        "updated_at": newest.isoformat(timespec="seconds"),
        "stale": stale,
        "rates": result,
        "channels": status,
    }
