#!/usr/bin/env bash
# Aplica las mejoras del sitio, valida sintaxis y publica en main.
# Uso: bash scripts/apply-mejoras.sh   (desde la raíz del repo)
set -euo pipefail
cd "$(dirname "$0")/.."

# 1) Fuentes al propio dominio (mismos archivos que servía Google Fonts)
mkdir -p fonts
UA="Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120 Safari/537.36"
curl -fsS -A "$UA" -o fonts/bricolage.woff2 "https://fonts.gstatic.com/s/bricolagegrotesque/v9/3y9H6as8bTXq_nANBjzKo3IeZx8z6up5BeSl5jBNz_19PpbpMXuECpwUxJBOm_OJWiawA1Xp.woff2"
curl -fsS -A "$UA" -o fonts/dmsans.woff2 "https://fonts.gstatic.com/s/dmsans/v17/rP2Yp2ywxg089UriI5-g4vlH9VoD8Cmcqbu0-K4.woff2"
curl -fsS -A "$UA" -o fonts/pinyon.woff2 "https://fonts.gstatic.com/s/pinyonscript/v24/6xKpdSJbL9-e9LuoeQiDRQR8WOXaOg.woff2"
printf '%s  fonts/bricolage.woff2\n%s  fonts/dmsans.woff2\n%s  fonts/pinyon.woff2\n' \
  a97804dc9fbe5fc972a08018c5eda4dab7ef2346f64c57e61419d05e6de4ea1c \
  9fea608a947e67020c33cad9a6fe3d60c54119dfb8cff87768a8117a15ed7543 \
  3e1f69a201572cad4aabea7ccf720f093a7dbc005380b2a1b89e0b94476d3e42 > /tmp/f.sha
sha256sum -c /tmp/f.sha

# 2) Cambios en index.html
python3 - <<'PY'
import hashlib

p = 'index.html'
s = open(p, encoding='utf-8').read()


def rep(old, new):
    global s
    c = s.count(old)
    assert c == 1, ('ancla no unica: %r (%d)' % (old[:70], c))
    s = s.replace(old, new)


# Fuentes locales en vez de la hoja de Google que bloqueaba el render
rep('  <link rel="preconnect" href="https://fonts.googleapis.com"><link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>', '')
viejo = [l for l in s.split('\n') if l.startswith('  <link href="https://fonts.googleapis.com/css2?family=')]
assert len(viejo) == 1, len(viejo)
rep(viejo[0], '  <link rel="preload" href="fonts/dmsans.woff2" as="font" type="font/woff2" crossorigin>\n  <link rel="preload" href="fonts/bricolage.woff2" as="font" type="font/woff2" crossorigin>')

# Google Tag Manager después del render
gtm = [l for l in s.split('\n') if 'GTM-WPLRR83' in l and 'getElementsByTagName' in l]
assert len(gtm) == 1, len(gtm)
nuevo_gtm = """  <!-- Google Tag Manager: se carga cuando la página ya está lista, para no competir con el render -->
  <script>(function(w,d){w.dataLayer=w.dataLayer||[];w.dataLayer.push({'gtm.start':new Date().getTime(),event:'gtm.js'});function load(){var j=d.createElement('script');j.async=true;j.src='https://www.googletagmanager.com/gtm.js?id=GTM-WPLRR83';d.head.appendChild(j)}(('requestIdleCallback' in w)?w.requestIdleCallback(load,{timeout:3500}):w.addEventListener('load',load))})(window,document);</script>"""
rep('  <!-- Google Tag Manager (snippet estándar) -->\n' + gtm[0], nuevo_gtm)

# @font-face locales
rep('  <style>\n    :root{--bg:#f6f8f4;', """  <style>
    /* Fuentes servidas desde el sitio (antes: 1 hoja de Google que bloqueaba el render + 3 archivos remotos) */
    @font-face{font-family:'DM Sans';font-style:normal;font-weight:400 600;font-display:swap;src:url(fonts/dmsans.woff2) format('woff2')}
    @font-face{font-family:'Bricolage Grotesque';font-style:normal;font-weight:600 800;font-display:swap;src:url(fonts/bricolage.woff2) format('woff2')}
    @font-face{font-family:'Pinyon Script';font-style:normal;font-weight:400;font-display:swap;src:url(fonts/pinyon.woff2) format('woff2')}
    :root{--bg:#f6f8f4;""")

# Huecos de foto, botón de WhatsApp y objetivos táctiles
css = """    /* ===== Hueco de foto por prenda: proporción fija 4/3, sin deformar ===== */
    .ph{margin:0;border-radius:12px;overflow:hidden;background:var(--soft)}
    .ph-empty{display:grid;place-items:center;gap:2px;aspect-ratio:4/3;border:2px dashed var(--line);border-radius:12px;color:var(--muted);font-size:13px;line-height:1.3;text-align:center;padding:10px}
    .ph-empty span{font-weight:600;color:#43513f}
    .ph-empty small{font-size:11px;line-height:1.25}
    .pimg{display:block;width:100%;height:auto;aspect-ratio:4/3;object-fit:cover;background:var(--soft)}
    /* ===== Cotización directa por WhatsApp ===== */
    .wa-quote{margin:0 0 16px}
    /* ===== Objetivos táctiles de al menos 44 px ===== */
    nav a{min-height:44px;display:inline-flex;align-items:center}
    .logo{min-height:44px;display:inline-flex;align-items:center}
    .cart-pill{min-height:44px}
    .season-cta{min-height:44px}
    .season-close{width:44px;height:44px}
    .footer-link-btn{min-height:44px;display:inline-flex;align-items:center}
    .chip{min-height:44px;display:inline-flex;align-items:center}"""
rep('    .link-btn{background:none;border:0;color:var(--green);font:inherit;font-weight:600;text-decoration:underline;cursor:pointer;padding:0;text-align:left}',
    '    .link-btn{background:none;border:0;color:var(--green);font:inherit;font-weight:600;text-decoration:underline;cursor:pointer;padding:0;text-align:left}\n' + css)

# Botón de cotización con mensaje ya escrito
rep('<p class="swipe-hint">Desliza para ver más colegios',
    '<a class="btn green wa-quote" href="https://wa.me/56934486112?text=Hola%2C%20quiero%20cotizar%20uniformes%20escolares" target="_blank" rel="noopener noreferrer">Cotizar uniformes por WhatsApp</a><p class="swipe-hint">Desliza para ver más colegios')

# Mapa de fotos por prenda
mapa = """// Fotos de las prendas: deja el archivo en la carpeta fotos/ y escribe aquí su nombre.
// Ej.: guarda "fotos/camisa-blusa.jpg" y pon 'camisa-blusa.jpg'. Si queda vacío se muestra el
// marcador "Foto próximamente". Recomendado: 800x600 px (4:3), JPG o WebP.
const FOTOS='fotos/';
const FOTO={
  'Camisa / Blusa Escolar':'',
  'Polera Escolar Piqué':'',
  'Pantalón de Casimir / Tela Escolar':'',
  'Falda / Pollerón Escolar':'',
  'Pantalón de Educación Física (Buzo)':'',
  'Polerón de Educación Física o Institucional':'',
  'Pantalón de Buzo en Algodón':'',
  'Polera Deportiva Manga Corta':'',
  'Polera Deportiva Manga Larga':'',
  'Micropolar Grueso':'',
  'Suéter Escolar':''
};

"""
rep('// [nombre, descripción, opciones, recargo personalización, texto personalización]',
    mapa + '// [nombre, descripción, opciones, recargo personalización, texto personalización]')

# La tarjeta acepta una foto opcional
rep("customLabel='Agregar personalización'){", "customLabel='Agregar personalización',foto=null){")
foto = '  const photo=foto===null?\'\':foto?`<figure class="ph"><img class="pimg" src="${FOTOS}${esc(foto)}" alt="${esc(name)}" width="800" height="600" loading="lazy" decoding="async"></figure>`:`<figure class="ph"><div class="ph-empty" role="img" aria-label="${esc(name)}: todavía no hay foto disponible"><span>Foto próximamente</span><small>${esc(name)}</small></div></figure>`;\n'
rep('  const opts=options.map(([label],i)=>', foto + '  const opts=options.map(([label],i)=>')
rep('data-custom="${cust}"><h3>', 'data-custom="${cust}">${photo}<h3>')
rep("x[3]||0,x[4]).replace('<article class=\"card\"'", "x[3]||0,x[4],FOTO[x[0]]||'').replace('<article class=\"card\"'")

# Foco atrapado con teclado en el modal de tallas
trap = """// Recorrido con teclado: el foco queda atrapado dentro del modal de tallas mientras está abierto
modal.addEventListener('keydown',e=>{
  if(e.key!=='Tab')return;
  const f=[...modal.querySelectorAll('button,select,input,a[href]')].filter(el=>!el.disabled&&el.offsetParent!==null);
  if(!f.length)return;
  const first=f[0],last=f[f.length-1];
  if(e.shiftKey&&document.activeElement===first){e.preventDefault();last.focus()}
  else if(!e.shiftKey&&document.activeElement===last){e.preventDefault();first.focus()}
});
"""
rep("modal.addEventListener('click',e=>{if(e.target===modal)closeCalc()});",
    "modal.addEventListener('click',e=>{if(e.target===modal)closeCalc()});\n" + trap)

open(p, 'w', encoding='utf-8').write(s)
print('sha256 resultante:', hashlib.sha256(s.encode()).hexdigest())
PY

# 3) Guardián de sintaxis antes de publicar
bash scripts/check-syntax.sh

# 4) Publicar y limpiar los temporales
git rm -q .github/workflows/mejoras-sitio.yml scripts/apply-mejoras.sh
git add -A
git config user.name "ynluxx"
git config user.email "naranjobrehinnne@gmail.com"
git diff --cached --stat
git commit -m "Móvil, velocidad, espacios de foto, WhatsApp y accesibilidad"
git push origin HEAD:main
