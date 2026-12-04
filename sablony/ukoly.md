# Úkoly pro agenta

Každý úkol pouštěj v nové session a na konci zavolej `/uzavri-ukol`, který ho tady odškrtne.
Co chybí, ukáže kdykoli `/kontrola`. Pořadí odpovídá prioritám v `CLAUDE.md`.

**Termíny:** předběžný protokol … · protokol auditora … · závěrečný … (doplň z odevzdáren v InSIS)

## Do kontroly před auditem (12. týden)
- [ ] 1. `/spust-ukol Inventura serveru a instalace etckeeper`
- [ ] 2. `/spust-ukol Aktualizace systému, Apache s HTTPS (Let's Encrypt) a přesměrování z http na https`
- [ ] 3. `/spust-ukol Instalace OpenLDAP (slapd, ldap-utils) s base dc=vse,dc=cz a ověření přes ldapsearch`
- [ ] 4. `/spust-ukol Instalace MariaDB, PHP-FPM a Drupalu 11 (funkční základ)`
- [ ] 5. `/spust-ukol Založ účet auditora <login> s jeho veřejným klíčem a sudo` (login a klíč dodá student)

## Do předběžného protokolu
- [ ] 6. `/spust-ukol LAM na /lam omezený na 146.102.0.0/16, OU People a group, testovací uživatelé`
- [ ] 7. `/spust-ukol unattended-upgrades, minimalizace portů, logování přístupu a lynis aspoň 65 %`
- [ ] 8. `/spust-ukol Naplň Drupal realistickými daty: typy obsahu, články, stránky, taxonomie, role, uživatelé`

## Do závěrečného protokolu
- [ ] 9. `/spust-ukol Propojení Drupalu s LDAP včetně automatického zakládání účtů`
- [ ] 10. `/spust-ukol Navrhni řešení změny hesla uživatelem` (agent jen navrhuje, rozhoduje student)
- [ ] 11. `/spust-ukol TLS 1.3, HTTP/2, HSTS a výchozí vhost pro chybný Host/SNI, ověření na SSL Labs`
- [ ] 12. Volitelně: `/spust-ukol fail2ban`, `/spust-ukol ModSecurity`
- [ ] 13. `/spust-ukol HTTP hlavičky (cíl A na securityheaders.com) a znovu otestovat přihlášení přes LDAP`

## Audit
- [ ] Před auditem smazat `/etc/sudoers.d/90-agent` (student ručně, agent jen připomene)
- [ ] Během auditu na serveru nic neměnit
- [ ] Po auditu: `/spust-ukol Oprav nálezy z protokolu auditora` (protokol přiložit)
