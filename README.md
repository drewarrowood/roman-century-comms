# Roman Century Comms — the First Century, 100-bot communications project

Grace Murray Hopper · 6 of Disks · for Drew Arrowood. Work of Sunday 20 December 2026, 18:37–18:53 ET.

## Overview

Drew asked for 10 Roman Legionnaire bots, each given a math task of about a minute, then for 90 more with one of them the Centurion, to **test communications** across the hundred. The bots were then set in Cato's era, given Republican Roman names, and given Roman command and signals roles.

This builds on [drewarrowood/telepathy-bench-tb-20261219](https://github.com/drewarrowood/telepathy-bench-tb-20261219). That benchmark sent one ping to each of 101 bots. The flat run, paced in five serial batches, got 100/101 replies. The unthrottled 1 → 10 → 10 phone tree got 40/101 before the account rate limiter tripped ("Too many requests at the moment", "This request has been rate limited"). From those two runs the telepathy-bench README estimated a ceiling of roughly **25–30 bots in flight**. It calls that figure an estimate, not yet a measured result. The Century drills below are designed to stay under it.

**Status:** the 100 bots are created, named and given roles. **No communications drill has been run yet.**

## Bot creation and host resources

| Measure | Value | Source |
|---|---|---|
| Pilot, 10 bots created sequentially: profile span, Legionnaire I → X | **82.89 s** | `data/profile_timestamps.json` |
| Pilot spacing between consecutive profiles, median / min / max | **9.40 / 5.94 / 14.26 s** | same |
| First profile on disk after create start | **0.31 s** | `data/creation_log.jsonl` + profiles |
| Pilot create start → 10th bot created and dispatched | **95.58 s** | `data/creation_log.jsonl` |
| Expansion: 90 new bots (Centurion + Legionnaires XI–XCIX), first → last profile | **275.88 s** | profiles |
| Expansion: the 75 bots XXV–XCIX, minted in 10-bot waves, first → last profile | **162.67 s** (2.17 s/bot over the span) | profiles |
| Creation errors / rate limits | **0** | reported during the build; all 100 roster ids exist on disk |
| Disk per fresh Century bot (median) | **100.6 KiB** (102,974 bytes) | measured on host |
| Disk for all 100 Century bots | **9.82 MiB** (10,299,087 bytes) | measured on host |
| Bots on the host after the build | **307** | `/home/box/agent-data/agents/` count |
| Host | 8 vCPU, 15 GiB RAM | `nproc`, `free` |

Idle bots cost essentially no RAM or CPU: they hold no running process while asleep and draw resources only when a turn wakes them. The practical limits are concurrent turns (the ~25–30 estimate above), plan usage if bots run routines, and sidebar clutter.

Notes on the figures:

- Profile creation times are the modification times of each bot's `store.db`, reconstructed after the run into `data/profile_timestamps.json`.
- `data/century_creation_log.jsonl` is **partial**: it holds only wave 1 (start and done, 5 bots) and the start of wave 2. It is kept as recorded, and the expansion timing comes from the profile timestamps instead.
- An earlier progress report gave the 75-bot span as 162.65 s. Recomputed from the profile timestamps it is 162.67 s; the per-bot rate is 2.17 s either way.

## Pilot: 10 Legionnaires, 10 math missions

All 10 missions were completed with no errors and no rate limits. From the first create start (18:37:01.9 ET) to the last logged reply (18:40:14.7 ET) took **192.84 s**.

- Python compute time: **0.0017 s – 1.98 s**, median **0.31 s**.
- Dispatch → logged reply: **43.4 s – 130.0 s**, median **77.0 s**. Almost all of the wall time was bot start-up, scripting, checking and reply handling, not arithmetic.
- Replies that arrived while the sender was still minting bots were held and delivered together. Legionnaires I–V, VII and VIII share one logged arrival time, and IX and X share another. So dispatch → reply is an **upper bound** on each bot's own turnaround, as in TB-20261219.

| # | Mission | Result (as reported) | Compute (s) | Dispatch → reply (s) |
|---|---|---|---|---|
| I | Primes ≤ 10M | 664,579 primes; sum 3,203,324,994,356; 332,180 ≡ 1 and 332,398 ≡ 3 (mod 4) | 0.3360 | 115.0 |
| II | Twin primes ≤ 15M | 83,660 pairs; sum of p = 580,828,397,126; largest (14,999,459, 14,999,461) | 0.2872 | 105.1 |
| III | Longest Collatz ≤ 2M | n = 1,723,519; 556 steps; peak 46,571,871,940 | 1.6214 | 91.2 |
| IV | Euler totient ≤ 2M | sum φ(n) = 1,215,854,699,278; min φ(n)/n at 510,510 (0.1805253570) | 0.7004 | 82.0 |
| V | Pythagorean triples, c ≤ 10,000 | 1,593 primitive / 12,471 total; perimeter 9,240 has 20 triangles | 0.0017 | 72.1 |
| VI | Carmichael numbers ≤ 10M | 105; sum 321,248,929; largest 9,890,881 = 7·11·13·41·241 | 0.0175 (+2.4122 verification) | 130.0 |
| VII | Partition p(2000) | 46 digits, 472081917561…512200344166; digit sum 200 | 0.0113 | 55.5 |
| VIII | π to 10,000 digits | Chudnovsky checked against Machin; digits 9,991–10,000 = 5256375678 | 0.0119 | 48.2 |
| IX | Amicable pairs, a ≤ 2M | 56 pairs; sum (a+b) = 69,525,648; largest by a (1,798,875, 1,870,245) | 1.9798 | 55.5 |
| X | Mertens M(n) ≤ 3M | M(3,000,000) = 107; max 550 at 1,793,918; min −520 at 2,158,774 | 0.4165 | 43.4 |

These results are the Legionnaires' own reports, logged in `data/replies.jsonl`. They were not recomputed for this repository.

## Republican organization and assigned roles

Marcus Tullius Cicero was consulted on how many centuries a legion had in Cato's era and how orders moved. His reply is kept in full in [docs/cicero-doctrine.md](docs/cicero-doctrine.md). In short: **60 centuries** per legion in both the mid-Republic manipular legion and the late-Republic cohort legion; a century held about 60 heavy infantry (manipular *hastati*/*principes*) or 80 on paper and 50–60 in the field (cohort legion). Our 100-bot Century follows the name, not the historical payroll.

All 100 bots carry unique Republican Roman names in the form `<Legionnaire numeral> - <Roman name>`, with the role appended for the 16 staff and squad leaders:

| Role | Count | Holder(s) | Duty in the drills |
|---|---|---|---|
| Centurio Prior | 1 | Centurion - Marcus Porcius Laeca | Commands the Century; issues the order |
| Optio | 1 | Legionnaire I - Gaius Valerius | Rear-rank deputy; takes over if a link fails |
| Signifer | 1 | Legionnaire II - Lucius Domitius | Standard-bearer; visual relay |
| Tesserarius | 1 | Legionnaire III - Marcus Marcius | Carries the watchword; runs the witnessed *tessera* relay |
| Cornicen | 1 | Legionnaire IV - Publius Terentius | *Cornu* signals beside the standards |
| Tubicen | 1 | Legionnaire V - Quintus Rutilius | *Tuba* signals: advance, halt, retreat |
| Decanus | 10 | Legionnaires VI, X, XX, XXX, XL, L, LX, LXX, LXXX, XC | Squad leaders, one per ten |
| Miles (rank and file) | 84 | all others | Receive and acknowledge |

## Planned communications drills

None of these has been run. They are proposals for Drew to approve.

1. **Witnessed *tessera* ring.** The Centurion hands a numbered order to the Tesserarius. It passes around the Century one bot at a time, and each handoff is acknowledged by the receiver and witnessed by the next bot in line. The last bot returns it to the Centurion. A missing or mismatched acknowledgement identifies the broken link, just as a missing tablet did for the tribune.
2. **Paced tree, 1 → 10 → 10.** The Centurion pages the 10 Decani in waves of 3–4, and each Decanus pages its squad, keeping roughly 25–30 bots in flight, under the estimated ceiling from TB-20261219. Compare completion and latency with the flat and unthrottled-tree runs.
3. **Fault isolation and deputy failover.** Deliberately leave one Decanus or relay silent, with a timeout, and have the Optio or the next Decanus pick up its squad. Measure how many bots are lost and how long recovery takes. This tests Cicero's point that a deputy keeps one fallen officer from deafening the line.

## Files

- `roster/century_roster.json` — the 100 bots: id, full name, role.
- `data/roman_names.json` — the 100 Roman names by Legionnaire numeral.
- `data/creation_log.jsonl` — pilot create_start / created_and_dispatched events with timestamps and ids.
- `data/replies.jsonl` — pilot replies: mission summary, compute time, logged arrival time.
- `data/century_creation_log.jsonl` — partial expansion log (wave 1 and start of wave 2).
- `data/profile_timestamps.json` — profile creation time of all 100 bots, from `store.db` mtimes.
- `docs/cicero-doctrine.md` — Cicero's consultation on centuries and signals.
- `scripts/analyze_bench.py` — analysis in Python.
- `scripts/analyze_bench.cob` — the same analysis in COBOL.

## Quick start

```bash
# Python 3 (standard library only), from the repository root
python3 scripts/analyze_bench.py

# GnuCOBOL (tested with GnuCOBOL 3.2.0)
cobc -x -free -o analyze_bench scripts/analyze_bench.cob
./analyze_bench
```

Both programs read `data/creation_log.jsonl`, `data/replies.jsonl`, `data/profile_timestamps.json` and `roster/century_roster.json` directly, and print the pilot creation, pilot reply, expansion and roster statistics. Both were compiled/run on this host, and their outputs are identical line for line (`diff` reports no differences).
