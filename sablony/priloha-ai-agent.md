# Příloha k závěrečnému protokolu: využití AI agenta

Student: … · Aplikace: Drupal (Open Source CMS) · Server: bisXXX.vse.cz

## (a) Přesná verze agenta / agentů
- Agent: Claude Code, verze … (`claude --version`; každá session je zapsaná v `agent-log/sessions.jsonl`)
- Model: …
- Režim práce: agent dostával úkoly na úrovni cíle, samostatně je prováděl na serveru přes SSH,
  ověřoval výsledky a vedl deník. Student kontroloval výsledky každého úkolu.

- Co je potřeba nainstalovat pro zopakování: Claude Code (`npm`/instalátor, verze výše), účet nebo API klíč
  Anthropic, SSH klíč k serveru, `jq` (logovací hooky), konfigurace v `.claude/` a `CLAUDE.md` z této složky.

## (b) Na co byl agent použit, s jakým výsledkem a za jakou cenu
Rozlišit, **co agent zvládl sám** a **co ne** (kde musel zasáhnout student).

| # | Úkol | Výsledek | Čas | Náklady | Co se nepovedlo / ruční zásahy |
|---|------|----------|-----|---------|--------------------------------|
| 1 | … | | | | |

Shrnutí nákladů: …

Co se nepovedlo celkově, kde agent chyboval a jak byla jeho práce kontrolována: …

## (c) Logy / protokoly
- `agent-log/denik.md` – čitelný deník po úkolech
- `agent-log/commands.jsonl` – každý příkaz a úprava souboru s časem a výstupem (automaticky, hesla maskována)
- `agent-log/sessions.jsonl` – začátky a konce sessions, verze, model
- `agent-log/transcripts/` – kompletní přepisy sessions
- `config-backup/` – konfigurační soubory před a po změnách
