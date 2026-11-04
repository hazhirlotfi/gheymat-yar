"""Tiny API your Flutter app calls:  GET /rates"""
import json
import os
from pathlib import Path

from dotenv import load_dotenv
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

load_dotenv()
OUT_FILE = Path(os.getenv("OUT_FILE", "rates.json"))

app = FastAPI()
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["GET"])


@app.get("/rates")
def rates():
    if not OUT_FILE.exists():
        raise HTTPException(503, "no data yet")
    return json.loads(OUT_FILE.read_text(encoding="utf-8"))
