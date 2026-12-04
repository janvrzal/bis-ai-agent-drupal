---
description: Uzavře právě dokončený úkol – zápis do deníku, záloha změn konfigurace, kontrola, náklady
---

Uzavři úkol, na kterém jsi v této session pracoval:

1. **Kontrola:** spusť `./kontrola.sh` a výstup stručně shrň (co se úkolem zlepšilo, co ještě chybí).
2. **Změny konfigurace:** pokud běží etckeeper, ulož diff za dobu úkolu do
   `config-backup/<YYYY-MM-DD>/<krátký-název-úkolu>.patch`. Soubory s tajemstvími vždy vynech pathspecem:
   `ssh <alias> "sudo git -C /etc log -p --since='…' -- . ':!shadow*' ':!gshadow*' ':!ssh/ssh_host_*_key' ':!ssl/private/*' ':!letsencrypt/*'"`
   (etckeeper verzuje celé `/etc` včetně `shadow` a privátních klíčů). Pokud úkol obsahuje první commit celého `/etc`,
   ulož místo patche jen `git show --stat`. Bez etckeeperu ověř, že máš soubory `.pred`/`.po` podle CLAUDE.md.
   Před uložením zkontroluj, že ve výstupu nejsou hesla a tajné klíče (případně je nahraď `***`).
3. **Deník:** připiš na konec `agent-log/denik.md` záznam podle šablony v souboru. Pravdivě uveď,
   co se nepovedlo, které kroky jsi opakoval a co musel udělat uživatel ručně. Verzi Claude Code zjisti
   z `agent-log/sessions.jsonl`, model z kontextu session. Čas spočítej z prvního a posledního záznamu této session
   v `agent-log/commands.jsonl`.
4. **Příloha a seznam úkolů:** přidej řádek do tabulky (b) v `priloha-ai-agent.md`. V `ukoly.md` odškrtni
   odpovídající úkol (`- [x] … – hotovo YYYY-MM-DD (session <prvních 8 znaků>)`), při částečném výsledku připiš, co zbývá.
5. **Náklady:** požádej uživatele, ať napíše `/cost` (nebo `/usage`) a pošle výsledek. Pak přidej řádek do
   `agent-log/naklady.md`. Náklady neodhaduj.
6. **Konfigurace agenta:** pokud jsi během úkolu narazil na chybu, které by šlo předejít úpravou CLAUDE.md,
   příkazu nebo `kontrola.sh`, navrhni konkrétní změnu a zdůvodnění. Neprováděj ji, dokud ji uživatel neschválí.
7. Na závěr napiš uživateli 3–5 vět: co je hotové, co si má sám vyzkoušet v prohlížeči nebo terminálu, aby tomu
   rozuměl na obhajobě, a jaký úkol doporučuješ jako další podle priorit v CLAUDE.md.
