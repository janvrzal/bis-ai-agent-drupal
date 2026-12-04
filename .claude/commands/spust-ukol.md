---
description: Spustí úkol na serveru v autonomním režimu (dokumentace → plán → provedení → ověření)
argument-hint: <cíl úkolu, např. "zprovozni HTTPS s Let's Encrypt">
---

Úkol: **$ARGUMENTS**

Postupuj samostatně podle CLAUDE.md, bez čekání na schválení jednotlivých kroků:

1. **Výchozí stav:** spusť `./kontrola.sh` a zjisti stav serveru relevantní pro úkol. Pokud úkol
   nedává smysl vzhledem k pořadí priorit v CLAUDE.md (např. hlavičky před funkčním LDAP), upozorni na to a zeptej se.
2. **Dokumentace:** najdi a přečti oficiální dokumentaci (Debian, Drupal, Apache, OpenLDAP…). Zapamatuj si URL pro deník.
3. **Plán:** napiš do chatu krátký očíslovaný plán (3–10 kroků) a hned začni.
4. **Provedení:** po jednom kroku. Před každou změnou v /etc ulož stav (`etckeeper commit "před: …"`, pokud
   etckeeper běží, jinak záloha podle CLAUDE.md). Po každém kroku ověř funkčnost. Při chybě zjisti příčinu z logů
   (`journalctl -u …`, `/var/log/apache2/error.log`), oprav ji a zapamatuj si ji do deníku.
5. **Ověření:** na konci znovu spusť `./kontrola.sh` a otestuj samotný výsledek úkolu (curl, přihlášení, ldapsearch…).
6. **Uzavření:** proveď postup z `/uzavri-ukol`.

Zastav se a zeptej, jen pokud: je potřeba heslo nebo tajemství, který zná jen uživatel; hrozí ztráta SSH přístupu;
jde o nevratnou změnu dat; je nutné rozhodnutí, které CLAUDE.md nechává na uživateli (např. jméno auditora, způsob
změny hesla).
