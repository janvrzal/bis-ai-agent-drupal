# BIS AI agent – konfigurace Claude Code pro semestrální úlohu 4SA313

Konfigurace agenta [Claude Code](https://claude.com/claude-code), se kterou agent **samostatně** instaluje
a zabezpečuje webovou aplikaci (zde Drupal) na studentském serveru Debian podle zadání semestrální úlohy
předmětu 4SA313 Bezpečnost informačních systémů (VŠE). Zadání: <https://4bis.vse.cz/dokuwiki/doku.php/semestralniuloha>.

Konfigurace zajišťuje:
- **autonomní práci podle pravidel** (`CLAUDE.md`): dokumentace → plán → malé kroky → ověření, zálohy
  konfigurace přes etckeeper, bezpečnostní mantinely a priority podle zadání,
- **automatické logování** (hooky v `.claude/hooks/`): každý příkaz agenta s časem a výstupem (hesla maskována),
  začátek a konec session s verzí Claude Code, modelem a commitem konfigurace, kopie celého přepisu,
- **kontrolu požadavků** (`kontrola.sh`): co ze zadání chybí (SSH, aktualizace, slapd, Apache, HTTP/2, TLS 1.3,
  HSTS, lynis ≥ 65 %, účet auditora…). Jen čte, nic nemění,
- **příkazy** `/spust-ukol <cíl>`, `/uzavri-ukol`, `/kontrola`.

## Co je potřeba
- macOS nebo Linux, `bash`, `jq`, `git`, `curl`, `openssl`, `dig`
- Claude Code (verze použitá v práci je v protokolu) a účet nebo API klíč Anthropic
- SSH přístup k serveru klíčem; klíč načtený v ssh-agentovi (agent heslo ke klíči zadat neumí)
- sudo bez hesla na dobu práce agenta, např. `/etc/sudoers.d/90-agent` (**před auditem smazat**)

## Instalace
```bash
git clone https://github.com/janvrzal/bis-ai-agent-drupal.git bis && cd bis
cp CLAUDE.local.md.example CLAUDE.local.md   # vyplň svůj server
cp lokalni.env.example lokalni.env           # HOST a SSH_ALIAS pro kontrola.sh
mkdir -p agent-log config-backup && cp sablony/denik.md sablony/naklady.md agent-log/ && cp sablony/priloha-ai-agent.md sablony/ukoly.md .
```
Do `~/.ssh/config` přidej alias serveru, doporučeně se sdíleným spojením:
```
Host bisXXX
    HostName bisXXX.vse.cz
    User <login>
    IdentityFile ~/.ssh/<klic>
    IdentitiesOnly yes
    AddKeysToAgent yes
    UseKeychain yes          # jen macOS
    ControlMaster auto
    ControlPath ~/.ssh/cm-%C
    ControlPersist 15m
```
Volitelně povol agentovi SSH na server bez ptaní v `.claude/settings.local.json`:
```json
{ "permissions": { "allow": ["Bash(ssh bisXXX *)", "Bash(scp bisXXX:* *)", "Bash(scp * bisXXX:*)"] } }
```

## Použití
Každý úkol v nové session (`claude` v této složce):
```
/spust-ukol Inventura serveru a instalace etckeeper
… agent pracuje …
/uzavri-ukol
```
Stav kdykoli: `./kontrola.sh` (`--lynis` spustí i lynis, `AUDITOR=login ./kontrola.sh` ověří účet auditora).

## Co se nesdílí
Logy (`agent-log/`), zálohy konfigurace serveru (`config-backup/`), vyplněná příloha protokolu
a lokální údaje (`CLAUDE.local.md`, `lokalni.env`, `.claude/settings.local.json`) zůstávají jen lokálně.
Obsahují údaje o konkrétním serveru a mohou obsahovat citlivá data.

## Verze konfigurace
Konfigurace se během semestru upravuje podle chyb, na které agent narazil. Každá změna je samostatný
commit se zdůvodněním a každá session si zapíše commit, se kterým běžela. Historie commitů je tak
zároveň záznamem toho, co agent nezvládl a jak se to řešilo.
