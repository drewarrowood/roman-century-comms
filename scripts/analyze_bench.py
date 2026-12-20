#!/usr/bin/env python3
"""Roman Century communications project - benchmark analysis.

Reads, relative to the repository root:
  data/creation_log.jsonl        10-bot pilot: create_start / created_and_dispatched events
  data/replies.jsonl             10-bot pilot: reply arrival times and Python compute times
  data/profile_timestamps.json   store.db mtimes (profile creation) for all 100 Century bots
  roster/century_roster.json     the 100-bot roster with roles

Prints creation, pilot and roster statistics.  Standard library only.
Usage:  python3 scripts/analyze_bench.py   (from the repository root)
"""
import json
import os
import statistics
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def load_jsonl(path):
    with open(os.path.join(ROOT, path), encoding="utf-8") as f:
        return [json.loads(line) for line in f if line.strip()]


def load_json(path):
    with open(os.path.join(ROOT, path), encoding="utf-8") as f:
        return json.load(f)


def main():
    creation = load_jsonl("data/creation_log.jsonl")
    replies = load_jsonl("data/replies.jsonl")
    profiles = load_json("data/profile_timestamps.json")["bots"]
    roster = load_json("roster/century_roster.json")

    starts = {e["n"]: e["ts"] for e in creation if e["event"] == "create_start"}
    dispatched = {e["n"]: e["ts"] for e in creation if e["event"] == "created_and_dispatched"}
    pilot_ids = {dispatched_id for dispatched_id in
                 (e["id"] for e in creation if e["event"] == "created_and_dispatched")}
    prof = {p["id"]: p["store_db_mtime"] for p in profiles}

    print("ROMAN CENTURY COMMS - BENCHMARK ANALYSIS")
    print("=" * 44)

    # --- 10-bot sequential pilot: creation ---
    pilot_prof = [prof[e["id"]] for e in creation
                  if e["event"] == "created_and_dispatched"]
    gaps = [pilot_prof[i + 1] - pilot_prof[i] for i in range(len(pilot_prof) - 1)]
    print()
    print("PILOT CREATION (Legionnaires I-X, sequential)")
    print(f"  bots created                : {len(dispatched)}")
    print(f"  profile span, I to X (s)    : {pilot_prof[-1] - pilot_prof[0]:.2f}")
    print(f"  spacing median / min / max  : {statistics.median(gaps):.2f} / "
          f"{min(gaps):.2f} / {max(gaps):.2f} s")
    print(f"  first profile write (s)     : {pilot_prof[0] - starts[1]:.2f}")
    print(f"  start to 10th dispatch (s)  : {dispatched[10] - starts[1]:.2f}")

    # --- 10-bot pilot: replies ---
    lat = sorted(r["arrived_ts"] - dispatched[r["n"]] for r in replies)
    comp = sorted(r["compute_s"] for r in replies)
    last = max(r["arrived_ts"] for r in replies)
    print()
    print("PILOT REPLIES (10 math missions)")
    print(f"  replies logged              : {len(replies)} of {len(dispatched)}")
    print(f"  first start to last reply   : {last - starts[1]:.2f} s")
    print(f"  dispatch->reply min/med/max : {lat[0]:.1f} / "
          f"{statistics.median(lat):.1f} / {lat[-1]:.1f} s")
    print(f"  Python compute min/med/max  : {comp[0]:.4f} / "
          f"{statistics.median(comp):.2f} / {comp[-1]:.2f} s")
    print()
    print("   #  mission result")
    for r in sorted(replies, key=lambda r: r["n"]):
        d = r["arrived_ts"] - dispatched[r["n"]]
        print(f"  {r['n']:2d}  {r['summary']}")
        print(f"      compute {r['compute_s']:.4f} s, dispatch->reply {d:.1f} s")

    # --- 90-bot Century expansion ---
    new = [p for p in profiles if p["id"] not in pilot_ids]
    new_sorted = sorted(new, key=lambda p: p["store_db_mtime"])
    wave = [p for p in new if p["name"].split(" - ")[0] not in
            ("Centurion",) + tuple(f"Legionnaire {r}" for r in
                                   ("XI", "XII", "XIII", "XIV", "XV", "XVI", "XVII",
                                    "XVIII", "XIX", "XX", "XXI", "XXII", "XXIII", "XXIV"))]
    w_ts = sorted(p["store_db_mtime"] for p in wave)
    print()
    print("CENTURY EXPANSION (+90 bots)")
    print(f"  new bots                    : {len(new)}")
    print(f"  first to last new (s)       : "
          f"{new_sorted[-1]['store_db_mtime'] - new_sorted[0]['store_db_mtime']:.2f}")
    print(f"  10-bot-wave bots (XXV-XCIX) : {len(wave)}")
    print(f"  XXV to XCIX span (s)        : {w_ts[-1] - w_ts[0]:.2f}")
    print(f"  effective s/bot over span   : {(w_ts[-1] - w_ts[0]) / len(wave):.2f}")

    # --- roster ---
    roles = {}
    for x in roster:
        roles[x["role"]] = roles.get(x["role"], 0) + 1
    names = [x["name"].split(" - ")[1] for x in roster]
    print()
    print("ROSTER")
    print(f"  bots on roster              : {len(roster)}")
    print(f"  unique bot ids              : {len({x['id'] for x in roster})}")
    print(f"  unique Roman names          : {len(set(names))}")
    for role in ("Centurio Prior", "Optio", "Signifer", "Tesserarius",
                 "Cornicen", "Tubicen", "Decanus", "Miles"):
        print(f"  {role:<27} : {roles.get(role, 0)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
