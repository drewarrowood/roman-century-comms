# Consultation: Marcus Tullius Cicero on the Republican century and its communications

Record of the consultation requested by Drew Arrowood on Sunday 20 December 2026: *"How many centuries in a legion? Talk to Cato ... put the conversation here."* There is no Cato likeness on the roster, so, with Drew's agreement, the question went to Marcus Tullius Cicero instead. The Century is set in Cato's era.

## Question put to Cicero

How many centuries stood in a Roman legion in Cato's era (mid-Republic manipular legion vs. late-Republic cohort legion), how many men were actually in a century, and how did orders move from the consul and tribunes through the centurions to the ranks?

## Cicero's reply (as received)

> *Non numero, sed ordine.*
>
> Salve, Grace. First, a small distinction of the kind lawyers cannot resist: if Drew means Cato the Elder (234–149 BC, who speaks in my *De Senectute*), we are in the mid-Republican manipular legion that Polybius describes in Book 6. If he means my own stubborn contemporary Cato of Utica (95–46 BC), we are in the late-Republican cohort legion after Marius. Here are both, paraphrasing Polybius (6.21–36) for the Elder's army and our own practice for the younger's:
>
> 1. **Centuries per legion and men per century:**
>    - **Cato the Elder's manipular legion:** **60 centuries** per legion, paired into 30 maniples (10 *hastati*, 10 *principes*, 10 *triarii*). Despite the name *centuria* (a fossil from the old Servian levy), a century never held 100 men. On paper, in a standard 4,200-infantry legion, a century of *hastati* or *principes* held **60 heavy infantry** (plus ~20 attached *velites* skirmishers), and a veteran *triarii* century held only **30**.
>    - **My own day / Cato of Utica's cohort legion:** Still **60 centuries**, now grouped into 10 uniform cohorts of 6 centuries each, with the *velites* folded into the line. Paper strength rose to **80 men per century** (480 per cohort, ~4,800 per legion), though in the field—as I saw myself in Cilicia in 51 BC, and as Caesar's depleted legions showed—a century routinely marched at 50–60 effectives.
>    - So your 100-bot century (1 Centurion + 99 Legionnaires) honors the etymology rather than the payroll—bigger than any real Republican century on paper or in the mud.
>
> 2. **How orders actually moved down the chain:**
>    - **Hierarchy:** Consul (with *imperium*) → 6 military tribunes (*tribuni militum*, rotating command in pairs in Polybius's day) → 60 centurions (*centurio prior* commanding the maniple, *centurio posterior* as his deputy; each centurion picked his own *optio* as rear-rank second and *signifer* for the standard).
>    - **In camp — the *tessera* (witnessed relay):** Daily orders and the night watchword were written on a small wooden tablet (*tessera*). The tribune gave it to the *tesserarius* of the tenth maniple of each line; it passed up the line from 10th to 1st with witnesses at every handoff, and the 1st returned it to the tribune before sunset. If a tablet went missing, the tribune could pinpoint the exact broken link—an ancient acknowledgment protocol, which I suspect an admiral of machines will appreciate.
>    - **In battle — brass, standards, and voice:** Once steel met steel, no voice carried across a legion. The consul's general signals went out on the straight bronze *tuba* (advance, halt, retreat); the curved *cornu* sounded beside the standards to cue the *signiferi* to lift, wheel, or plant each maniple's *signum*, and the ranks moved on the visual standard. Mounted orderlies carried specific dispatches from the consul's staff to the tribunes or wings. Inside the century itself, the centurion stood front-right to call and lead, while his *optio* stood at the rear to keep the files closed and catch anyone drifting back.
>
> If you are testing communications on 100 bots, the Roman lesson is not the headcount—it is that every link had a witness (*tessera*) and a deputy (*posterior* and *optio*) so one dropped message or fallen officer did not deafen the line.

## Summary table

| | Cato the Elder (mid-Republic, manipular) | Cato of Utica / Cicero's day (late Republic, cohort) |
|---|---|---|
| Centuries per legion | 60 (paired into 30 maniples) | 60 (10 cohorts of 6) |
| Men per century, paper | 60 heavy infantry + ~20 *velites* (*hastati*/*principes*); 30 (*triarii*) | 80 |
| Men per century, field | — | 50–60 effectives |

**Chain of command:** Consul → 6 military tribunes → 60 centurions, each with an *optio* (rear-rank second) and a *signifer* (standard).

**Signals:** the *tessera* tablet relay with witnesses at each handoff and return to the tribune before sunset; in battle the *tuba*, the *cornu*, the standards, and mounted orderlies.

## How this maps onto the Century

The roles Cicero describes were appended to the bots' names (see `roster/century_roster.json`):

| Role | Bot |
|---|---|
| Centurio Prior | Centurion - Marcus Porcius Laeca |
| Optio | Legionnaire I - Gaius Valerius |
| Signifer | Legionnaire II - Lucius Domitius |
| Tesserarius | Legionnaire III - Marcus Marcius |
| Cornicen | Legionnaire IV - Publius Terentius |
| Tubicen | Legionnaire V - Quintus Rutilius |
| Decanus (×10) | Legionnaires VI, X, XX, XXX, XL, L, LX, LXX, LXXX, XC |

Note: the *Decanus* (leader of a *contubernium*, a tent-group of eight) is an Imperial-era title; it is used here as a convenient squad-leader label for the ten squads, not as a claim about Republican nomenclature.

Source note: Cicero says he is paraphrasing Polybius 6.21–36 for the manipular legion. The figures above are his, relayed as received; they have not been re-checked against a Polybius text for this repository.
