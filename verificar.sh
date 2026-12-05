#!/usr/bin/env bash
# Verifica que 0rigen.com esté bien publicado en GitHub Pages.
# Consulta DNS público (1.1.1.1) y fuerza las IPs de GitHub en curl,
# para no depender de la caché DNS del equipo.
# Uso: ./verificar.sh
set -uo pipefail

DOMAIN="0rigen.com"
WWW="www.${DOMAIN}"
RES="${RES:-1.1.1.1}"
IPS=(185.199.108.153 185.199.109.153 185.199.110.153 185.199.111.153)
ok=0; warn=0; fail=0

p()     { printf '%b\n' "$*"; }
ok_()   { p "  ✅ $*"; ok=$((ok+1)); }
warn_() { p "  ⚠️  $*"; warn=$((warn+1)); }
fail_() { p "  ❌ $*"; fail=$((fail+1)); }
dns()   { dig +short @${RES} "$@" 2>/dev/null; }

p "== DNS (consultando a ${RES}) =="
a_records=$(dns "$DOMAIN" A | sort -u)
p "  A: $(echo "$a_records" | tr '\n' ' ')"
missing=0
for ip in "${IPS[@]}"; do grep -qx "$ip" <<<"$a_records" || missing=$((missing+1)); done
[ "$missing" -eq 0 ] && ok_ "los 4 A de GitHub Pages están presentes" \
                     || fail_ "faltan $missing de los 4 A de GitHub Pages"

aaaa=$(dns "$DOMAIN" AAAA | sort -u)
[ -n "$aaaa" ] && ok_ "AAAA / IPv6 presente ($(echo "$aaaa" | wc -l | tr -d ' ') registros)" \
               || warn_ "sin AAAA (opcional)"

www_chain=$(dns "$WWW")
p "  www: $(echo "$www_chain" | tr '\n' ' ')"
grep -qi 'github.io' <<<"$www_chain" && ok_ "CNAME www apunta a github.io" \
  || fail_ "www no apunta a github.io"

# IP de GitHub para forzar las pruebas TLS
IP="${IPS[0]}"
if grep -qx "$IP" <<<"$a_records"; then
  p "  (usando ${IP} de GitHub para las pruebas de abajo)"
fi

p "\n== Sitio en GitHub Pages =="
title=$(curl -sSL -m 20 --resolve "${DOMAIN}:443:${IP}" "https://${DOMAIN}/" 2>/dev/null | grep -o -i '<title>[^<]*</title>' | head -1)
[ -n "$title" ] && ok_ "el apex sirve el sitio: ${title}" \
                || fail_ "el apex no devuelve HTML desde GitHub"

code=$(curl -sS -o /dev/null -w '%{http_code}' -m 20 --resolve "${DOMAIN}:443:${IP}" "https://${DOMAIN}/" 2>/dev/null); code=${code:-000}
if [ "$code" = "200" ]; then ok_ "https://${DOMAIN} responde 200 con certificado válido"
elif [ "$code" = "000" ]; then warn_ "https://${DOMAIN} aún sin certificado propio (GitHub lo está emitiendo)"
else fail_ "https://${DOMAIN} responde ${code}"; fi

p "\n== www → apex =="
wcode=$(curl -sS -o /dev/null -w '%{http_code}' -m 20 --resolve "${WWW}:80:${IP}" "http://${WWW}/" 2>/dev/null); wcode=${wcode:-000}
wloc=$(curl -sSI -m 20 --resolve "${WWW}:80:${IP}" "http://${WWW}/" 2>/dev/null | awk 'tolower($1)=="location:"{print $2}' | tr -d '\r' | tail -1)
case "$wcode" in
  301|302|308) ok_ "www redirige (${wcode}) → ${wloc:-?}" ;;
  200) fail_ "www responde 200 sin redirigir al apex" ;;
  *) fail_ "www responde ${wcode}" ;;
esac

p "\n== Certificados =="
sans=$(echo | openssl s_client -connect "${IP}:443" -servername "$WWW" 2>/dev/null | openssl x509 -noout -ext subjectAltName 2>/dev/null | tr -d '\n')
if grep -qi "$WWW" <<<"$sans"; then ok_ "el certificado ya incluye ${WWW}"
elif grep -qi 'github.io' <<<"$sans"; then warn_ "GitHub aún sirve su comodín *.github.io (certificado en emisión)"
else fail_ "certificado inesperado: ${sans:0:120}"; fi

p "\n== Extras =="
hcode=$(curl -sS -o /dev/null -w '%{http_code}' -m 15 "http://${DOMAIN}/" 2>/dev/null); hcode=${hcode:-000}
case "$hcode" in
  301|302|307|308) ok_ "http:// del dominio público redirige (${hcode})" ;;
  200) warn_ "http:// responde 200 (activa Enforce HTTPS)" ;;
  *) warn_ "http:// responde ${hcode} (posible caché DNS local)" ;;
esac

ncode=$(curl -sS -o /dev/null -w '%{http_code}' -m 15 --resolve "${DOMAIN}:443:${IP}" "https://${DOMAIN}/no-existe" 2>/dev/null); ncode=${ncode:-000}
[ "$ncode" = "404" ] && ok_ "URL inexistente devuelve 404" || warn_ "URL inexistente devuelve ${ncode}"

p "\n== Resumen =="
p "  ${ok} correctos · ${warn} avisos · ${fail} fallos"
p "  (los avisos de certificado se resuelven solos; vuelve a correr el script en unos minutos)"
[ "$fail" -eq 0 ] || exit 1
