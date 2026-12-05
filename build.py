#!/usr/bin/env python3
"""Genera la versión de un solo archivo y el ZIP listo para subir.

Uso:  python3 build.py
Salidas: index-standalone.html, 0rigen-site.zip
"""
import base64
import pathlib
import zipfile

ROOT = pathlib.Path(__file__).parent
HTML = ROOT / "index.html"
IMG = ROOT / "assets" / "hero-bg.webp"
OUT_SINGLE = ROOT / "index-standalone.html"
OUT_ZIP = ROOT / "0rigen-site.zip"
SHIP = ["index.html", "404.html", "favicon.svg", "robots.txt", "sitemap.xml", ".htaccess", "assets/hero-bg.webp", "assets/og-image.jpg"]


def standalone() -> None:
    html = HTML.read_text(encoding="utf-8")
    b64 = base64.b64encode(IMG.read_bytes()).decode()
    html = html.replace('src="assets/hero-bg.webp"', f'src="data:image/webp;base64,{b64}"')
    html = html.replace('href="assets/hero-bg.webp"', f'href="data:image/webp;base64,{b64}"')
    # el preload del archivo externo ya no aplica
    html = html.replace(
        '<link rel="preload" as="image" href="data:image/webp;base64,' + b64 + '" fetchpriority="high">\n', ""
    )
    OUT_SINGLE.write_text(html, encoding="utf-8")
    print(f"✓ {OUT_SINGLE.name} ({OUT_SINGLE.stat().st_size/1024:.0f} KB)")


def bundle() -> None:
    with zipfile.ZipFile(OUT_ZIP, "w", zipfile.ZIP_DEFLATED) as z:
        for rel in SHIP:
            path = ROOT / rel
            if not path.exists():
                raise SystemExit(f"Falta {rel}")
            z.write(path, rel)
    print(f"✓ {OUT_ZIP.name} ({OUT_ZIP.stat().st_size/1024:.0f} KB)")


if __name__ == "__main__":
    standalone()
    bundle()
