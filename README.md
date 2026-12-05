# ORIGEN · sitio para 0rigen.com

Landing de una página, sin dependencias ni build step: HTML + CSS + un poco de JS.
Con un fondo fijo de página completa (`assets/hero-bg.webp`) que se queda detrás de todo el contenido, y dos iris que siguen al cursor.

> **Para publicar:** sigue [PUBLICAR.md](PUBLICAR.md). Ahí está el paso a paso para GitHub Pages,
el cambio de DNS y cómo salir de GoDaddy por completo.

![Vista previa](preview-desktop.jpg)

![Página completa](preview-full.jpg)

## Archivos

| Archivo | Para qué sirve |
|---|---|
| `index.html` | El sitio (versión normal, imagen aparte). **Es el que se publica.** |
| `index-standalone.html` | El mismo sitio con la imagen incrustada en base64: un solo archivo, ~110 KB. Útil si tu hosting solo acepta subir un HTML. |
| `assets/hero-bg.webp` | Fondo del hero sin texto (1008×608), generado a partir de la imagen original con las leyendas eliminadas. |
| `assets/og-image.jpg` | Imagen para redes sociales (1200×630). |
| `favicon.svg` | Ícono de pestaña. |
| `404.html` | Página de error. |
| `robots.txt`, `sitemap.xml` | SEO básico. |
| `.htaccess` | Solo si publicas en Apache/cPanel: fuerza HTTPS, redirige `www` y activa el 404. |
| `CNAME` | Dice a GitHub Pages que el dominio es `0rigen.com`. **No borrar.** |
| `.nojekyll` | Evita que GitHub procese el sitio con Jekyll. |
| `build.py` | Regenera el standalone y el ZIP (`python3 build.py`). |
| [PUBLICAR.md](PUBLICAR.md) | Guía de publicación, DNS, HTTPS y salida de GoDaddy. |
| `0rigen-site.zip` | Paquete listo para arrastrar a Netlify/Cloudflare o extraer en cPanel. |

## Antes de publicar (3 cosas obligatorias)

1. **El correo no existe todavía.** El dominio no tiene registros MX, así que `hola@0rigen.com`
   rebota. O contratas buzón (GoDaddy/Microsoft 365, Zoho, Google Workspace) o cambias la
   dirección en `index.html` (`CONFIG.email` y los enlaces `mailto:`).
2. **El formulario no tiene backend.** Como aún no hay buzón, el envío abre **WhatsApp** con el
   mensaje ya escrito (no se pierde ningún lead). Cambia el número en `CONFIG.whatsapp` y en el
   enlace visible `wa.me/...`. Si más adelante quieres recibirlo por correo o en un CRM, crea un
   formulario gratis en [Formspree](https://formspree.io) y pega la URL en `CONFIG.formEndpoint`:
   el sitio hará `POST` automáticamente y dejará de abrir WhatsApp.
3. **WhatsApp configurado:** `+52 55 1008 8414` (`wa.me/525510088414`). Está en el HTML (`CONFIG.whatsapp` y el enlace de contacto) y en el formulario, que abre WhatsApp con el mensaje ya escrito.

## Cómo publicar

El sitio se publica en **GitHub Pages**, con el dominio apuntando por DNS. El paso a paso completo
—con la tabla de registros y la verificación— está en **[PUBLICAR.md](PUBLICAR.md)**. Resumen:

1. Crea el repo público `0rigen-site` y sube esta carpeta (`git push`).
2. Settings → Pages → *Deploy from a branch* · `main` · `/ (root)`.
3. Añade el dominio `0rigen.com` en Pages y verifica con el TXT que te dé GitHub.
4. En el DNS: 4 registros `A` y 4 `AAAA` al apex, y `CNAME www → TU-USUARIO.github.io`.
5. Activa **Enforce HTTPS** cuando el certificado esté listo.

Con eso, `https://www.0rigen.com` deja de fallar (GitHub emite certificado para el apex y para `www`,
y redirige `www` al dominio raíz) y el sitio deja de depender del hosting de GoDaddy.

## Detalles técnicos del sitio

- **Tipografía:** Playfair Display (títulos) + Inter (texto), vía Google Fonts. Si quieres cero
  dependencias externas, descarga las dos familias y sirve los `.woff2` locales.
- **Paleta:** fondo `#070b10`, acento turquesa `#3fe0cf`, ámbar `#e8a35c` — tomados de la imagen.
- **Accesibilidad:** skip link, foco visible, `aria-*`, contraste alto, `prefers-reduced-motion`.
- **Rendimiento:** una sola imagen (80 KB), sin librerías. LCP ~0.4 s en local.
- **SEO:** `title`, `description`, Open Graph, canonical, `sitemap.xml`, `robots.txt`, favicon.
  La imagen Open Graph usa `assets/hero-origen.webp` (idealmente reemplázala por un JPG/PNG de 1200×630).
- **Reveal on scroll:** animación solo de `transform` y con red de seguridad; si el JS falla,
  el contenido se ve igual.

## Qué conviene mejorar después

- Reemplazar el hero por una versión de 1600 px de ancho (la actual es 639 px: se ve suave en pantallas retina).
- Añadir una foto real del equipo o capturas del producto: hoy todo el peso visual recae en una sola imagen.
- Poner el número de WhatsApp real y un buzón de correo antes de difundir el dominio.
- Añadir analítica ligera (Plausible, Umami o Cloudflare Web Analytics) para medir el formulario.
