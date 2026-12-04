# BIS – seminární práce: Drupal (Open Source CMS) s AI agentem

Předmět Bezpečnost IS (VŠE, ZS 2026). Úkol: zprovoznit a zabezpečit Drupal na linuxovém
serveru včetně propojení s LDAP. Student je přihlášen k volitelnému rozšíření „AI agenti“:
agent (ty) pracuje **samostatně** na zadaných úkolech a **vše dokumentuje**. Logy a deník jsou
povinnou přílohou k závěrečnému protokolu, takže dokumentace je stejně důležitá jako samotná práce.

## Server
- Konkrétní server (SSH alias, login, hostname, specifika) je v **`CLAUDE.local.md`**, který se
  nesdílí. V tomto souboru i v příkazech `<alias>` znamená SSH alias odtamtud.
- Školní firewall pouští ze světa jen porty 22, 80 a 443. Pokud sshd běží na jiném portu,
  je dostupný jen ze školní sítě nebo přes VPN. Pokud spojení nejde, ověř port a VPN.
  `~/.ssh/config` sám neupravuj, nejdřív se zeptej.
- Příkazy na serveru spouštěj jako `ssh <alias> 'sudo …'`. Sudo je dočasně bez hesla
  (`/etc/sudoers.d/90-agent`). Pokud přesto vyžaduje heslo, **zastav a ozvi se**: heslo nikdy
  nehádej, neukládej ani neobcházej. Soubor `90-agent` se **před auditem maže**: připomeň to
  uživateli, ale sám ho nemaž bez pokynu.
- SSH spojení je sdílené (ControlMaster), takže opakované `ssh <alias> …` je rychlé. Delší
  sekvence posílej jedním voláním (`ssh <alias> 'sudo bash -s' <<'EOF' … EOF`).
- Na serveru se vlastní hostname překládá přes `/etc/hosts` na 127.0.1.1. Omezení podle IP (např. `/lam`
  jen z 146.102.0.0/16) proto ze serveru testuj s veřejnou IP jako zdrojem:
  `curl --resolve <hostname>:443:<veřejná IP> https://<hostname>/…`, jinak dostaneš falešné 403.
- Kontrola stavu: `./kontrola.sh` (jen čte; `--lynis` spustí i lynis, `AUDITOR=login` zkontroluje
  auditora). Spouštěj ho na začátku a na konci každého úkolu.
- Příkazy: `/spust-ukol <cíl>`, `/uzavri-ukol`, `/kontrola`.
- Po celou dobu auditu (auditor má účet + sudo) na serveru **nic neměň**. Pokud uživatel
  oznámí, že audit probíhá, odmítni změnové úkoly.

## Jak pracovat (autonomní režim)
Dostaneš úkol na úrovni cíle (např. „zprovozni HTTPS s certifikátem a ověř A na SSL Labs“).
1. **Nejdřív dokumentace**: přečti oficiální dokumentaci (drupal.org, Debian/Ubuntu wiki,
   man stránky) a do deníku zapiš zdroje.
2. **Plán**: krátce zapiš kroky do deníku a pak je bez čekání prováděj.
3. **Malé kroky + ověření po každém**: po každé změně otestuj funkčnost (`systemctl status`,
   `apachectl configtest`, `sshd -t`, `curl -I`, `drush status` …). Nikdy neměň víc věcí najednou.
4. **Záloha před každou změnou konfigurace**: na serveru běží (nebo poběží jako první krok)
   **etckeeper** a celý `/etc` je v gitu. Před změnou `sudo etckeeper commit "před: <co a proč>"`, po ověřené změně
   `sudo etckeeper commit "<co se změnilo>"`. Na konci úkolu ulož diff do `config-backup/` (viz `/uzavri-ukol`).
   Po `apt-get install` už změny uložil apt hook etckeeperu, takže ruční `etckeeper commit` hlásí „nothing to commit“
   a vrací chybu. Ve skriptech se `set -e` proto piš `etckeeper commit … || true`.
   Soubory mimo `/etc` (např. `settings.php` Drupalu) zálohuj ručně: `sudo cp -a soubor soubor.bak-$(date +%F-%H%M)`.
5. **Chyba = opravit a zapsat**: neúspěšné pokusy jsou součást povinné přílohy, nic nezamlčuj.
6. Na konci úkolu: ověř výsledek, zapiš záznam do deníku a odhadni čas.
7. Zastav a zeptej se uživatele, pokud: hrozí ztráta SSH přístupu, je potřeba heslo nebo
   tajemství, jde o nevratnou změnu (mazání dat, DB drop, reinstalace) nebo úkol není jasný.

## Pořadí úkolů (priority)
Pokud zadání úkolu není jednoznačné, nebo se uživatel ptá, co dál, drž se tohoto pořadí. Stav úkolů
a připravené prompty jsou v `ukoly.md`. Hotové položky
ověř přes `./kontrola.sh`.
1. **Inventura serveru + etckeeper:** zjisti stav (jen čtení), pak nainstaluj `etckeeper`, aby byly zaznamenané všechny další změny.
2. **Minimum pro kontrolu před auditem** (zadání: do 12. týdne; přesné termíny protokolů podle odevzdáren
   v InSIS jsou v `CLAUDE.local.md`):
   a) aktualizace systému, Apache + HTTPS (Let's Encrypt) + přesměrování z 80 na 443,
   b) `slapd` + `ldap-utils` (base `dc=vse,dc=cz`), ověřit `ldapsearch`,
   c) MariaDB + PHP-FPM + instalace Drupalu (stačí funkční základ),
   d) účet auditora (jméno a veřejný klíč dodá uživatel), sudo a ověření přihlášení.
3. LAM na `/lam` omezený na 146.102.0.0/16, OU People/group, testovací uživatelé.
4. unattended-upgrades, minimalizace portů, logování přístupu, lynis ≥ 65 %.
5. Naplnění Drupalu daty, **předběžný protokol** (podklady pro uživatele).
6. Propojení Drupal ↔ LDAP (automatické zakládání účtu), změna hesla uživatelem.
7. TLS 1.3, HTTP/2, HSTS, výchozí vhost pro chybný Host/SNI, ověření na SSL Labs.
8. Nadstandardní řešení (fail2ban, ModSecurity) a **HTTP hlavičky až nakonec**.
9. Před auditem: připomenout smazání `/etc/sudoers.d/90-agent`. Během auditu nic neměnit.
10. Po auditu: opravy podle protokolu auditora a podklady pro závěrečný protokol.

## Bezpečnostní mantinely
- Nikdy `chmod 777` ani „povolit všechno“. Práva nastav minimální (vlastník `www-data`
  jen tam, kde je zápis nutný, `settings.php` jen pro čtení).
- Před restartem `sshd` vždy spusť `sshd -t` a nech otevřené druhé spojení. Firewall měň tak,
  aby SSH port zůstal povolený.
- Tajemství (hesla k DB a LDAP, hash admina, API klíče) **nikdy nepiš inline do příkazu** ani
  do deníku. Na serveru je drž v souborech s právy 600 (např. `ldapadd -y /root/.ldappw`)
  a v deníku piš jen „heslo uloženo v …“.
- HTTP hlavičky (CSP, HSTS…) až úplně nakonec, po funkčním LDAP. Cíl je A na SSL Labs
  a securityheaders.com, ne A+. Po každé změně hlaviček znovu otestuj přihlášení přes LDAP.

## Dokumentace (povinná příloha)
- `agent-log/commands.jsonl` a `agent-log/sessions.jsonl` plní **automaticky** hooky
  (`.claude/hooks/`). Neupravuj je ručně.
- `agent-log/transcripts/` – na konci session se sem hookem zkopíruje celý přepis.
- `agent-log/denik.md` – **ty** po každém úkolu připíšeš záznam podle šablony v souboru.
- `agent-log/naklady.md` – po každé session přidej řádek (datum, úkol, čas, náklady).
  Náklady neodhaduj: pokud je nevíš, požádej uživatele o výstup `/cost` nebo `/usage`.
- `priloha-ai-agent.md` – kostra přílohy k závěrečnému protokolu, průběžně ji doplňuj.

## Zadání semestrální úlohy (zdroj: https://4bis.vse.cz/dokuwiki/doku.php/semestralniuloha, lokální kopie v `zadani/`)
Server: **Debian** se základní instalací. Před servery je školní firewall: ze světa jsou otevřené
jen porty 22, 80 a 443, ze školní sítě (146.102.0.0/16, příp. VPN) vše kromě SMTP.
Pošta jen v rámci školních domén.

**Aplikace a LDAP**
- Drupal s autentizací uživatelů; **hesla uživatelů uložená v LDAP** (OpenLDAP: `slapd`, `ldap-utils`,
  base `dc=vse,dc=cz`, admin `cn=admin,dc=vse,dc=cz`, uživatelé `ou=People`, skupiny `ou=group`,
  přihlašovací jméno v atributu `uid`).
- Nový uživatel založený v LDAP se musí rovnou přihlásit do Drupalu (modul `drupal/ldap`,
  zapnuté automatické zakládání účtu). Skupiny v LDAP vynech, pokud nejsou nutné.
- **Uživatel si musí umět změnit heslo** (obvykle samostatnou aplikací). Řešení nejdřív prozkoumej
  a navrhni uživateli, nevybírej sám.
- **Správa LDAP přes web:** `ldap-account-manager` (LAM) na `/lam`, přístup **omezený na 146.102.0.0/16**.
- slapd poslouchá jen na `ldap://127.0.0.1`, ne na veřejné IP. LDAP bez TLS (aplikace se připojují lokálně).
- Databáze: **MariaDB**, root jen přes unix socket (`sudo mysql`), aplikace má vlastního DB uživatele
  s minimálními právy (nesmí zakládat uživatele ani měnit hesla). Adminer jen ze školní sítě.
- Drupal musí být funkční a **naplněný daty** (články, stránky, taxonomie, uživatelé, role).
- **Účet pro auditora:** školní přihlašovací jméno, SSH přístup klíčem a sudo. Auditor musí mít i přístup do aplikace.
  Zakládat až podle konečného seznamu auditorů, jméno auditora dodá uživatel.
- **Žádné zbytečné komponenty.** Za software, který aplikace nepoužívá, se strhávají body.

**Bezpečnost**
- Nainstalované aktualizace a automatické aktualizace (unattended-upgrades).
- Minimum otevřených portů (`netstat -luntp`) a logování přístupu.
- SSH jen klíči, žádné přihlášení heslem (to se kontroluje průběžně).
- HTTPS:
  - certifikát Let's Encrypt (certbot nebo Apache `mod_md`),
  - přesměrování z http na https u všech aplikací,
  - **HSTS**, **TLS 1.3**, **HTTP/2** (u PHP to v praxi znamená php-fpm + `mpm_event`, mod_php s prefork HTTP/2 neumí),
  - chybné nebo chybějící SNI či Host vrací chybu nebo neutrální stránku (výchozí vhost).
- SSL Labs **A nebo A+** (povinné), securityheaders.com doporučeno A (D a horší nestačí).
- **lynis aspoň 65 %.**
- Nadstandardní řešení (fail2ban, ModSecurity s logem útoků…) volitelně za body navíc.

**Kontrola před auditem (12. týden):** vyučující kontroluje, že existuje účet auditora (přihlášený, má sudo),
Apache odpovídá na 80 (stačí přesměrování) i 443, běží `slapd` a existuje aspoň pokus o instalaci aplikace.
Tohle má přednost před vším ostatním.

## Pokyny ing. Pavlíčka k AI agentům (stránka „cvičení Ing. Pavlíček“ na 4bis)
- Konfiguraci nebo zkoumání musí dělat agent. Ptát se chatu a příkazy spouštět ručně se nepočítá.
- Protokol musí obsahovat:
  - základní informace,
  - **použité nástroje** (která LLM, kteří agenti a co je potřeba nainstalovat pro zopakování),
  - **výsledky** (co agent zvládl sám, co ne, náklady v čase a kreditech),
  - **logy** (agent má průběh logovat a auditovat). Protokolů může být víc, např. po časových úsecích.
- Body: 4 za placené modely (Claude…), 6 za LLM provozované na škole (klíč u ing. Pavlíčka).
  Cvičící Sedláček v PDF uvádí „až 4 ev. 5 bodů“.

## Změny konfigurace agenta
Konfigurace agenta (tento soubor, `.claude/`, `kontrola.sh`) je verzovaná v gitu. Každá session si do
`agent-log/sessions.jsonl` zapíše `config_commit`, se kterým běžela.
- **Během úkolu konfiguraci neměň.** Jinak by se nedalo říct, co výsledek ovlivnilo.
- Pokud narazíš na chybu, která se může opakovat (např. špatný postup, chybějící pravidlo), navrhni
  úpravu v `/uzavri-ukol`. Uživatel ji schválí a provede se mezi úkoly jako samostatný commit.
- Zpráva commitu: `<soubor>: <co se změnilo> – <proč, odkaz na záznam v deníku YYYY-MM-DD>`.
