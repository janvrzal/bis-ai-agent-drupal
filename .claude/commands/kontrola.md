---
description: Zkontroluje server proti požadavkům zadání (jen čte) a řekne, co chybí
argument-hint: [--lynis] [auditor=<login>]
---

Spusť `./kontrola.sh` (s `--lynis`, pokud je v argumentech `$ARGUMENTS`; pokud je tam `auditor=<login>`,
nastav `AUDITOR=<login>`). Nic na serveru neměň.

Výsledek shrň jako seznam toho, co **chybí nebo je špatně**, seřazený podle priorit v CLAUDE.md. U každé položky
uveď jednou větou, jaký úkol (`/spust-ukol …`) by ji vyřešil. Pokud je blízko kontrola před auditem nebo obhajoba,
zdůrazni položky, za které se strhávají body.
