#!/usr/bin/env bash
# Verifica que 0rigen.com esté bien publicado en GitHub Pages.
# Uso: ./verificar.sh
set -uo pipefail

DOMAIN="0rigen.com"
WWW="www.${DOMAIN}"
IPS=(185.199.108.153 185.199.109.153 185.199.110.153 185.199.111.153)
ok=0; warn=0; fail=0

p()  { printf '%b\n' "$*"; }
ok_()   { p "  ✅ $*"; ok=$((ok+1)); }
warn_() { p "  ⚠️  $*"; warn=$((warn+1)); }
fail_() { p "  ❌ $*"; fail=$((fail+1)); }

p "== DNS =="
a_records=$(dig +short "$DOMAIN" A | sort -u)
p "  A actuales: $(echo "$a_records" | tr '\n' ' ')"
missing=0
for ip in "${IPS[@]}"; do
  grep -qx "$ip" <<<"$a_records" || missing=$((missing+1))
done
if [ "$missing" -eq 0 ]; then ok_ "los 4 registros A de GitHub Pages están presentes"
else fail_ "faltan $missing de los 4 A de GitHub Pages"; fi

if [ -n "$(dig +short "$DOMAIN" AAAA)" ]; then ok_ "AAAA / IPv6 configurado"
else warn_ "sin AAAA (opcional, pero recomendado)"; fi

www_target=$(dig +short "$WWW" | tr '\n' ' ')
p "  www resuelve a: ${www_target:-nada}"
if grep -qi 'github.io' <<<"$www_target"; then ok_ "CNAME www apunta a github.io"
elif [ -z "$www_target" ]; then fail_ "www no resuelve"
else fail_ "www no apunta a github.io (¿sigue el CNAME al apex?)"; fi

p "\n== HTTPS sitio raíz =="
if out=$(curl -sS -o /dev/null -w '%{http_code} %{ssl_verify_result}' -m 20 "https://${DOMAIN}/" 2>&1); then
  code=${out%% *}
  if [ "$code" = "200" ]; then ok_ "https://${DOMAIN} responde 200 con certificado válido"
  else fail_ "https://${DOMAIN} responde ${code}"; fi
else
  fail_ "no se pudo conectar: ${out}"
fi

p "\n== Redirección www → apex =="
code=$(curl -sS -o /dev/null -w '%{http_code}' -m 20 "https://${WWW}/" 2>/dev/null); code=${code:-000}
loc=$(curl -sSI -m 20 "https://${WWW}/" 2>/dev/null | awk 'tolower($1)=="location:"{print $2}' | tr -d '\r' | tail -1)
if [ "$code" = "301" ] || [ "$code" = "302" ]; then
  ok_ "https://${WWW} redirige (${code}) → ${loc:-?}"
else
  fail_ "https://${WWW} responde ${code} (se espera 301 al dominio raíz)"
fi

p "\n== Certificado de www =="
sans=$(echo | openssl s_client -connect "${WWW}:443" -servername "$WWW" 2>/dev/null \
        | openssl x509 -noout -ext subjectAltName 2>/dev/null | tr -d '\n')
if grep -qi "$WWW" <<<"$sans"; then ok_ "el certificado incluye ${WWW}"
elif [ -z "$sans" ]; then fail_ "no se pudo leer el certificado de ${WWW}"
else fail_ "el certificado NO incluye ${WWW} → ${sans}"; fi

p "\n== HTTP → HTTPS =="
code=$(curl -sS -o /dev/null -w '%{http_code}' -m 20 "http://${DOMAIN}/" 2>/dev/null); code=${code:-000}
case "$code" in
  301|302|307|308) ok_ "http:// responde ${code} y manda a HTTPS" ;;
  200) warn_ "http:// responde 200 sin redirigir (activa Enforce HTTPS)" ;;
  *)   fail_ "http:// responde ${code}" ;;
esac

p "\n== Página 404 =="
code=$(curl -sS -o /dev/null -w '%{http_code}' -m 20 "https://${DOMAIN}/esta-pagina-no-existe" 2>/dev/null); code=${code:-000}
if [ "$code" = "404" ]; then ok_ "devuelve 404 (y sirve 404.html si la personalizaste)"
else warn_ "responde ${code} en una URL inexistente"; fi

p "\n== Resumen =="
p "  ${ok} correctos · ${warn} avisos · ${fail} fallos"
[ "$fail" -eq 0 ] || exit 1
