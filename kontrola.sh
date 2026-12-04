#!/bin/bash
# kontrola.sh – ověří požadavky semestrální úlohy BIS (4bis.vse.cz). Jen čte, nic nemění.
# Použití:  ./kontrola.sh                 (rychlá kontrola)
#           ./kontrola.sh --lynis         (navíc spustí lynis, trvá pár minut)
#           AUDITOR=xnovj01 ./kontrola.sh (navíc zkontroluje účet auditora)
cd "$(dirname "$0")"
[ -f lokalni.env ] && . ./lokalni.env   # HOST, SSH_ALIAS, AUDITOR (viz lokalni.env.example)
[ -n "$HOST" ] && [ -n "$SSH_ALIAS" ] || { echo "Chybí HOST/SSH_ALIAS – zkopíruj lokalni.env.example na lokalni.env a vyplň."; exit 1; }
RUN_LYNIS=0; [ "$1" = "--lynis" ] && RUN_LYNIS=1

G=$'\e[32m'; R=$'\e[31m'; Y=$'\e[33m'; N=$'\e[0m'
ok()   { echo "  ${G}[OK]${N}    $*"; }
bad()  { echo "  ${R}[CHYBA]${N} $*"; }
warn() { echo "  ${Y}[POZOR]${N} $*"; }
info() { echo "          $*"; }

echo "=== Kontrola $HOST – $(date '+%F %T') ==="

# ---------------------------------------------------------------- server ---
echo; echo "## Server (přes ssh $SSH_ALIAS)"
if ! ssh -o BatchMode=yes -o ConnectTimeout=10 "$SSH_ALIAS" true 2>/dev/null; then
  bad "SSH nefunguje bez interakce (klíč v ssh-agentovi? VPN?) – serverovou část přeskakuji"
else
ssh -o BatchMode=yes "$SSH_ALIAS" "sudo -n bash -s -- $RUN_LYNIS '${AUDITOR:-}'" <<'REMOTE'
RUN_LYNIS=$1; AUDITOR=$2
G=$'\e[32m'; R=$'\e[31m'; Y=$'\e[33m'; N=$'\e[0m'
ok()   { echo "  ${G}[OK]${N}    $*"; }
bad()  { echo "  ${R}[CHYBA]${N} $*"; }
warn() { echo "  ${Y}[POZOR]${N} $*"; }
info() { echo "          $*"; }
active() { systemctl is-active --quiet "$1"; }

. /etc/os-release; info "OS: $PRETTY_NAME, jádro $(uname -r)"

# SSH
S=$(sshd -T 2>/dev/null)
pa=$(echo "$S" | awk '$1=="passwordauthentication"{print $2}')
ki=$(echo "$S" | awk '$1=="kbdinteractiveauthentication"{print $2}')
pr=$(echo "$S" | awk '$1=="permitrootlogin"{print $2}')
[ "$pa" = "no" ] && [ "$ki" = "no" ] && ok "SSH: přihlášení heslem zakázáno" || bad "SSH: PasswordAuthentication=$pa KbdInteractive=$ki"
info "SSH: PermitRootLogin=$pr, port(y): $(echo "$S" | awk '$1=="port"{printf "%s ",$2}')"

# Aktualizace
up=$(apt list --upgradable 2>/dev/null | grep -c upgradable)
[ "$up" -eq 0 ] && ok "Aktualizace: nic nečeká" || warn "Aktualizace: $up balíčků k aktualizaci"
# platná hodnota z apt-config (20auto-upgrades může spravovat Ansible a přepisovat ji pozdější soubor)
if dpkg -s unattended-upgrades >/dev/null 2>&1 && apt-config dump 2>/dev/null | grep -q '^APT::Periodic::Unattended-Upgrade "1"'; then
  ok "unattended-upgrades nainstalováno a zapnuto (apt-config)"
  ls /var/log/unattended-upgrades/unattended-upgrades.log >/dev/null 2>&1 && info "poslední běh: $(stat -c %y /var/log/unattended-upgrades/unattended-upgrades.log | cut -d. -f1)"
else bad "unattended-upgrades není nainstalováno nebo zapnuto"; fi

# Služby
active apache2 && ok "Apache běží" || bad "Apache neběží"
if active slapd; then ok "slapd běží"
  l=$(ss -ltnH 'sport = :389' | awk '{print $4}' | tr '\n' ' ')
  echo "$l" | grep -qvE '^(127\.0\.0\.1|\[::1\]):389 ?$|^((127\.0\.0\.1|\[::1\]):389 )+$' && warn "slapd poslouchá na: $l (má jen 127.0.0.1)" || ok "slapd poslouchá jen lokálně ($l)"
  n=$(ldapsearch -x -LLL -H ldap://127.0.0.1 -b ou=People,dc=vse,dc=cz '(uid=*)' dn 2>/dev/null | grep -c '^dn:')
  [ "$n" -gt 0 ] && ok "LDAP: $n uživatelů v ou=People" || warn "LDAP: žádní uživatelé v ou=People,dc=vse,dc=cz"
else bad "slapd neběží"; fi
active mariadb && ok "MariaDB běží" || info "MariaDB neběží"
ls /etc/php/*/fpm >/dev/null 2>&1 && info "PHP-FPM: $(ls -d /etc/php/*/fpm | cut -d/ -f4 | tr '\n' ' ')"
apache2ctl -M 2>/dev/null | grep -q mpm_event && ok "Apache mpm_event (nutné pro HTTP/2 s PHP)" || { apache2ctl -M 2>/dev/null | grep -q mpm_ && warn "Apache nepoužívá mpm_event: $(apache2ctl -M 2>/dev/null | grep -o 'mpm_[a-z]*')"; }
apache2ctl -M 2>/dev/null | grep -q http2_module && ok "Apache mod_http2 zapnut" || warn "Apache mod_http2 není zapnut"
[ -d /etc/ldap-account-manager ] || [ -d /usr/share/ldap-account-manager ] && ok "LAM nainstalován" || warn "LAM (ldap-account-manager) není nainstalován"
command -v drush >/dev/null || ls /var/www/*/vendor/bin/drush >/dev/null 2>&1 && ok "Drupal/drush nalezen" || warn "Drupal (drush) nenalezen"
[ -d /etc/.git ] && info "etckeeper: $(git -C /etc log --oneline 2>/dev/null | wc -l) commitů v /etc" || info "etckeeper nenainstalován"

# Porty
echo; info "Naslouchající porty (TCP/UDP):"
ss -tulnpH | awk '{printf "            %-5s %-28s %s\n",$1,$5,$7}' | sed 's/users:((//; s/,pid=[0-9]*,fd=[0-9]*//g; s/))//'

# Auditor
if [ -n "$AUDITOR" ]; then echo
  if id "$AUDITOR" >/dev/null 2>&1; then ok "Účet auditora $AUDITOR existuje"
    id -nG "$AUDITOR" | grep -qw sudo && ok "auditor je ve skupině sudo" || bad "auditor NENÍ ve skupině sudo"
    [ -s "$(getent passwd "$AUDITOR" | cut -d: -f6)/.ssh/authorized_keys" ] && ok "auditor má authorized_keys" || bad "auditor nemá ~/.ssh/authorized_keys"
    info "poslední přihlášení: $(lastlog -u "$AUDITOR" 2>/dev/null | tail -1 | awk '{$1="";print}')"
  else bad "Účet auditora $AUDITOR neexistuje"; fi
fi
[ -f /etc/sudoers.d/90-agent ] && warn "/etc/sudoers.d/90-agent (NOPASSWD pro agenta) – PŘED AUDITEM SMAZAT"

# lynis
echo
if [ "$RUN_LYNIS" = 1 ]; then
  command -v lynis >/dev/null && lynis audit system --quick --no-colors >/dev/null 2>&1 || warn "lynis není nainstalován"
fi
if [ -f /var/log/lynis-report.dat ]; then
  hi=$(grep -m1 '^hardening_index=' /var/log/lynis-report.dat | cut -d= -f2)
  d=$(stat -c %y /var/log/lynis-report.dat | cut -d. -f1)
  [ "${hi:-0}" -ge 65 ] && ok "lynis hardening index $hi (min. 65), běh $d" || bad "lynis hardening index $hi < 65 (běh $d)"
else warn "lynis ještě neběžel (spusť ./kontrola.sh --lynis)"; fi
REMOTE
fi

# ----------------------------------------------------------------- web -----
echo; echo "## Web (z tohoto počítače)"
r=$(curl -s -o /dev/null -m 10 -w '%{http_code} %{redirect_url}' "http://$HOST/")
case "$r" in 30[1278]\ https://*) ok "http → https přesměrování ($r)";; *) bad "http nepřesměrovává na https (dostal: ${r:-nic})";; esac

if curl -s -o /dev/null -m 10 "https://$HOST/"; then
  ok "HTTPS: certifikát je platný a důvěryhodný"
  exp=$(echo | openssl s_client -connect "$HOST:443" -servername "$HOST" 2>/dev/null | openssl x509 -noout -enddate -issuer 2>/dev/null | tr '\n' ' ')
  info "$exp"
  v=$(curl -s -o /dev/null -m 10 --http2 -w '%{http_version}' "https://$HOST/")
  [ "$v" = "2" ] && ok "HTTP/2" || bad "HTTP/2 nefunguje (verze $v)"
  echo | openssl s_client -tls1_3 -connect "$HOST:443" -servername "$HOST" 2>/dev/null | grep -q 'TLSv1.3' && ok "TLS 1.3" || bad "TLS 1.3 nefunguje"
  for p in tls1 tls1_1; do echo | openssl s_client -$p -connect "$HOST:443" -servername "$HOST" 2>/dev/null | grep -q 'Cipher is [A-Z]' && bad "Server přijímá zastaralý $p"; done
  H=$(curl -sI -m 10 "https://$HOST/")
  hsts=$(echo "$H" | grep -i '^strict-transport-security' | tr -d '\r')
  [ -n "$hsts" ] && ok "HSTS: ${hsts#*: }" || bad "chybí HSTS hlavička"
  info "Bezpečnostní hlavičky: $(echo "$H" | grep -ioE '^(content-security-policy|x-frame-options|x-content-type-options|referrer-policy|permissions-policy)' | tr '\n' ' ')"
  # Chybný Host / SNI
  ip=$(dig +short "$HOST" | tail -1)
  c=$(curl -sk -o /dev/null -m 10 -w '%{http_code}' --resolve "neexistuje.example:443:$ip" "https://neexistuje.example/")
  info "Chybný Host+SNI (neexistuje.example → $ip): HTTP $c – nesmí vracet aplikaci (ověř ručně: curl -sk --resolve neexistuje.example:443:$ip https://neexistuje.example/)"
  c=$(curl -s -o /dev/null -m 10 -w '%{http_code}' "https://$HOST/lam/")
  myip=$(curl -s -m 5 https://ifconfig.me)
  case "$myip" in 146.102.*) info "/lam ze školní sítě: HTTP $c";;
    *) [ "$c" = "403" ] || [ "$c" = "404" ] && ok "/lam zvenku blokováno (HTTP $c)" || warn "/lam zvenku vrací HTTP $c (má být omezeno na 146.102.0.0/16)";; esac
else
  bad "HTTPS nefunguje nebo certifikát není důvěryhodný"
fi
echo; info "Externí testy ručně: https://www.ssllabs.com/ssltest/analyze.html?d=$HOST  a  https://securityheaders.com/?q=$HOST"
