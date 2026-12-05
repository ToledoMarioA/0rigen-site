# Publicar en GitHub Pages y arreglar HTTPS + www

> **Estado: publicado y funcionando (5-dic-2026).** El sitio vive en GitHub Pages, el DNS está en
> Cloudflare, `https://0rigen.com` y `https://www.0rigen.com` validan con un certificado que cubre
> ambos nombres, y `hola@0rigen.com` se reenvía al Gmail del titular.
> Este documento queda como registro de lo que se hizo y como guía si hay que rehacerlo.

## Estado actual

| Pieza | Valor |
|---|---|
| Registrador | GoDaddy (expira 2027-12-05; transferible desde ~3-feb-2027) |
| DNS | Cloudflare · `novalee.ns.cloudflare.com` · `odin.ns.cloudflare.com` |
| Registros | 4 `A` + 4 `AAAA` (apex) · `CNAME www` · `TXT _dmarc` — todos **DNS only** |
| Hosting | GitHub Pages · repo `ToledoMarioA/0rigen-site` · branch `main` · `/ (root)` |
| Certificado | Let's Encrypt `CN=0rigen.com` · SAN `0rigen.com` + `www.0rigen.com` · vence 2027-03-05 (renovación automática) |
| HTTP | `http://` → 301 → `https://` (Enforce HTTPS activo) |
| `www` | 301 → `https://0rigen.com/` |
| Correo | Email Routing · MX `route1/2/3.mx.cloudflare.net` · `hola@` + **catch-all** → Gmail verificado |
| DMARC | `p=quarantine` · `rua` todavía en `onsecureserver.net` (pendiente) |

Verificación rápida de todo lo anterior:

```bash
./verificar.sh
```

### Pendientes conocidos

- Cambiar el `rua` del `TXT _dmarc` a `dmarc@0rigen.com` (el catch-all ya lo reenvía al Gmail).
- Valorar Formspree para que el formulario llegue por correo en vez de abrir WhatsApp.
- Transferir el registro a Cloudflare Registrar a partir de febrero de 2027.
- Regenerar `preview-desktop.png` / `preview-mobile.png` (muestran el WhatsApp anterior).

---

## Cómo se hizo (registro)


## Fase 0 · Requisitos

- Cuenta de GitHub (gratis). El repositorio debe ser **público**: Pages gratis solo publica repos públicos.
- Acceso al panel DNS de GoDaddy del dominio `0rigen.com`.
- 15 minutos.

---

## Fase 1 · Subir el repo

Esta carpeta ya es un repositorio git con todo listo (incluye `CNAME` con `0rigen.com`
y `.nojekyll`). Solo falta crear el repo remoto y empujar.

1. Crea el repositorio en <https://github.com/new>:
   - Nombre: **`0rigen-site`**
   - Visibilidad: **Public**
   - **Sin** README, sin .gitignore, sin licencia (para que no choque con lo que ya tienes).
2. En tu terminal:

```bash
cd ~/tmp/DeepSeek/0rigen-site
git remote add origin https://github.com/TU-USUARIO/0rigen-site.git
git push -u origin main
```

Si prefieres que los commits salgan con tu nombre y correo:

```bash
git config user.name "Tu Nombre"
git config user.email "tu@correo.com"
git commit --amend --reset-author --no-edit
git push -u origin main --force
```

---

## Fase 2 · Activar Pages

1. En el repo: **Settings → Pages**.
2. *Build and deployment* → Source: **Deploy from a branch**.
3. Branch: **main** · carpeta: **/ (root)** → **Save**.
4. En 1–2 minutos el sitio vive en `https://TU-USUARIO.github.io/0rigen-site/`.
   Ábrelo y confirma que se ve igual que en local. Todavía **no** toca el dominio.

---

## Fase 3 · Verificar el dominio (recomendado, 2 min)

Evita que alguien más pueda reclamar `0rigen.com` en GitHub si algún día desactivas Pages.

1. **Settings → Pages → Custom domain**: escribe `0rigen.com` y **Save**.
   GitHub te muestra un registro TXT de verificación (`_github-pages-challenge-TU-USUARIO`).
2. En GoDaddy → DNS, añade ese **TXT** con el valor que te dio GitHub. TTL 1 hora.
3. Vuelve a Pages y pulsa **Verify**. Debe quedar en verde (puede tardar unos minutos).

---

## Fase 4 · Cambiar el DNS en GoDaddy

GoDaddy → **Mis productos → 0rigen.com → DNS**. Ahora mismo hay registros del Website Builder
que hay que quitar.

**Borrar:**

| Tipo | Nombre | Valor actual |
|---|---|---|
| A | `@` | `76.223.105.230` |
| A | `@` | `13.248.243.5` |
| CNAME | `www` | `0rigen.com` |

> El `CNAME www → 0rigen.com` es justo lo que rompe HTTPS hoy. No debe quedarse.

**Añadir (TTL 600 / 10 min):**

| Tipo | Nombre | Valor |
|---|---|---|
| A | `@` | `185.199.108.153` |
| A | `@` | `185.199.109.153` |
| A | `@` | `185.199.110.153` |
| A | `@` | `185.199.111.153` |
| AAAA | `@` | `2606:50c0:8000::153` |
| AAAA | `@` | `2606:50c0:8001::153` |
| AAAA | `@` | `2606:50c0:8002::153` |
| AAAA | `@` | `2606:50c0:8003::153` |
| CNAME | `www` | `TU-USUARIO.github.io` |

- Deja el **TXT** de verificación y, si existe, el `TXT _dmarc`.
- El CNAME de `www` va **sin** `https://`, **sin** barra final y **sin** el nombre del repo.

---

## Fase 5 · Dominio personalizado y HTTPS

1. **Settings → Pages → Custom domain**: `0rigen.com` → **Save** (ya hay un archivo `CNAME` en el repo con ese valor).
2. Espera a que el chequeo de DNS salga en verde (de minutos a un par de horas).
3. Aparece la casilla **Enforce HTTPS** → actívala.
   El certificado puede tardar hasta 24 h; lo normal es menos de una hora.
4. Cuando esté, `http://0rigen.com` redirige a `https://0rigen.com` y `www` redirige al dominio raíz.

---

## Fase 6 · Verificar

```bash
dig +short 0rigen.com A          # 4 IPs 185.199.10x.153
dig +short 0rigen.com AAAA       # 4 IPv6 2606:50c0:800x::153
dig +short www.0rigen.com        # TU-USUARIO.github.io

curl -sI https://0rigen.com | head -3
curl -sI https://www.0rigen.com | head -3      # 301 → https://0rigen.com/

echo | openssl s_client -connect www.0rigen.com:443 -servername www.0rigen.com 2>/dev/null \
  | openssl x509 -noout -ext subjectAltName    # debe incluir www.0rigen.com y 0rigen.com
```

Checklist:

- [ ] `https://0rigen.com` responde 200 con candado válido
- [ ] `https://www.0rigen.com` no da aviso y termina en `https://0rigen.com`
- [ ] `http://` redirige a `https://`
- [ ] `https://0rigen.com/404.html` y una URL inventada muestran el 404 propio
- [ ] El formulario abre WhatsApp con el mensaje escrito
- [ ] La consola del navegador no muestra errores

---

## Fase 7 · Salir de GoDaddy (opcional)

Hoy solo necesitas GoDaddy para dos cosas: **el registro del dominio** y **el DNS**.
El hosting ya no se usa. Para no depender de ellos:

### 7.1 Mover el DNS a Cloudflare (gratis, 10 min)

1. Crea cuenta en <https://dash.cloudflare.com> → *Add a site* → `0rigen.com` (plan Free).
2. Cloudflare te da 2 nameservers (algo como `xxx.ns.cloudflare.com`).
3. En GoDaddy → **Nameservers → Cambiar** → *Mis propios nameservers* → pega los 2 de Cloudflare.
4. En Cloudflare → **DNS**, deja solo:
   - `CNAME` · `@` · `TU-USUARIO.github.io` · **DNS only** (nube gris) — Cloudflare hace *CNAME flattening* en el apex.
   - `CNAME` · `www` · `TU-USUARIO.github.io` · **DNS only**.
5. **SSL/TLS → Overview**: modo **Full**. **Rules → Always Use HTTPS**: activado.
6. Si quieres `hola@0rigen.com` sin pagar buzón: **Email Routing** (gratis) reenvía a tu Gmail.

> Mantén los registros en **DNS only** mientras el sitio esté en GitHub Pages: con el proxy
> naranja activado, GitHub no puede emitir el certificado.

### 7.2 Transferir el registro fuera de GoDaddy

El dominio se registró el **5-dic-2026**, así que tiene el bloqueo ICANN de 60 días:
podrás transferirlo a partir del **~3 de febrero de 2027**.

- Destino recomendado: **Cloudflare Registrar** (cobra la tarifa del registro, sin sobreprecio).
- Antes de transferir: desbloquea el dominio y toma el *auth code* en GoDaddy.
- La transferencia añade 1 año de vigencia; el sitio no se cae durante el proceso.

---

## Problemas comunes

| Síntoma | Causa / solución |
|---|---|
| "Certificate not yet available" | Normal. Verifica que apex y `www` resuelvan; luego reintenta *Enforce HTTPS*. |
| 404 en GitHub Pages | Fuente mal configurada: debe ser branch `main`, carpeta `/ (root)`. |
| `www` sigue con error de certificado | El `CNAME www` apunta a `0rigen.com` en lugar de `TU-USUARIO.github.io`. |
| "Domain is already taken" | Ese dominio ya está asociado a otro repo de Pages: quítalo allá primero. |
| Cambios que no aparecen | Espera 1–2 min (build de Pages) y recarga con caché limpia. |
| El sitio viejo sigue saliendo | El DNS todavía no propagó (hasta 24 h) o quedan registros del builder. |
