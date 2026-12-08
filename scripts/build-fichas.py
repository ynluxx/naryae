import json
import re
from urllib.parse import quote

p = 'index.html'
s = open(p, encoding='utf-8').read()

# Cláusula 15: la negativa se avisa por WhatsApp (sin repetir "al momento de encargar")
OLD_CLAUSE = 'marcando la casilla correspondiente en el formulario de pedido'
if OLD_CLAUSE in s:
    assert s.count(OLD_CLAUSE) == 1
    s = s.replace(OLD_CLAUSE, 'manifestándolo por WhatsApp')
DOBLADA = 'manifestándolo por WhatsApp al momento de encargar'
if DOBLADA in s:
    assert s.count(DOBLADA) == 1
    s = s.replace(DOBLADA, 'manifestándolo por WhatsApp')
assert 'casilla correspondiente' not in s
assert s.count('manifestándolo por WhatsApp') == 1


def rep(old, new):
    global s
    c = s.count(old)
    assert c == 1, ('ancla no unica: %r (%d)' % (old[:70], c))
    s = s.replace(old, new)


SCHOOLS = [
    'Liceo Las Quemas', 'Escuela 10 Angelmó', 'Colegio Darío Salas', 'Escuela Licarayén',
    'Escuela Básica Melipulli', 'Colegio Domingo Santa María', 'Liceo Politécnico Mirasol',
    'Escuela Mirasol', 'Colegio Creación', 'Escuela Rotario Bravo', 'Escuela Pillalinkan',
    'Escuela Lagunitas', 'Colegio María Auxiliadora',
]

SET = [('Tallas 4 – 6', 46000), ('Tallas 8 – 10 – 12', 49000),
       ('Tallas 14 – 16 – S', 53000), ('Tallas M – L – XL', 57000)]


def slug(n):
    n = n.lower()
    for a, b in (('á', 'a'), ('é', 'e'), ('í', 'i'), ('ó', 'o'), ('ú', 'u'), ('ü', 'u'), ('ñ', 'n')):
        n = n.replace(a, b)
    return re.sub(r'[^a-z0-9]+', '-', n).strip('-')


def money(v):
    return '$' + format(v, ',').replace(',', '.') + ' CLP'


filas = '\n'.join(
    '          <tr><th scope="row">%s</th><td>%s</td></tr>' % (g, money(v)) for g, v in SET)

fichas = []
for n in SCHOOLS:
    msg = quote('Hola, quiero cotizar el uniforme del %s' % n, safe='')
    fichas.append(
        '      <article class="ficha" id="%s">\n'
        '        <h3>%s</h3>\n'
        '        <p class="ficha-set">Set 2027: buso poliéster + polera piqué.</p>\n'
        '        <table class="ficha-tabla">\n'
        '          <caption>Precio del set por grupo de tallas</caption>\n'
        '          <tbody>\n%s\n          </tbody>\n'
        '        </table>\n'
        '        <p class="ficha-nota">Bordado institucional o nombre: +$3.000 por prenda.</p>\n'
        '        <a class="btn green" href="https://wa.me/56934486112?text=%s" target="_blank" rel="noopener noreferrer">Cotizar el uniforme del %s por WhatsApp</a>\n'
        '      </article>' % (slug(n), n, filas, msg, n))

seccion = (
    '<section id="fichas-colegios"><div class="wrap"><h2>Uniformes por colegio, uno por uno</h2>\n'
    '<p class="lead">Cada ficha tiene su propia dirección: guárdala o compártela y abre directo el colegio que buscas. El set 2027 (buso poliéster + polera piqué) va por grupo de tallas; las demás prendas se suman según lo que lleve cada establecimiento. El valor final se confirma por WhatsApp.</p>\n'
    '<div class="fichas">\n' + '\n'.join(fichas) + '\n</div></div></section>\n')

rep('<section id="prendas-sueltas">', seccion + '<section id="prendas-sueltas">')

items = []
for i, n in enumerate(SCHOOLS, 1):
    items.append({
        '@type': 'ListItem',
        'position': i,
        'item': {
            '@type': 'Product',
            'name': 'Uniforme escolar 2027 del %s (set: buso poliéster + polera piqué)' % n,
            'url': 'https://naryae.com/#%s' % slug(n),
            'brand': {'@type': 'Brand', 'name': 'Confecciones Naryae'},
            'offers': {
                '@type': 'AggregateOffer',
                'priceCurrency': 'CLP',
                'lowPrice': 46000,
                'highPrice': 57000,
                'offerCount': 4,
                'url': 'https://naryae.com/#%s' % slug(n),
            },
        },
    })

lista = {'@context': 'https://schema.org', '@type': 'ItemList',
         'name': 'Uniformes escolares 2027 por colegio en Puerto Montt',
         'numberOfItems': len(SCHOOLS), 'itemListElement': items}
bloque = '  <script type="application/ld+json">' + json.dumps(lista, ensure_ascii=False) + '</script>\n'
rep('  <title>Confecciones Naryae®', bloque + '  <title>Confecciones Naryae®')

css = """    /* ===== Fichas por colegio (ancla propia por establecimiento) ===== */
    .fichas{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:16px}
    .ficha{background:white;border:2px dashed var(--line);border-radius:16px;padding:18px;scroll-margin-top:90px}
    .ficha:target{border-color:var(--green);box-shadow:0 0 0 4px rgba(92,203,71,.35)}
    .ficha h3{font-size:20px;margin-bottom:6px}
    .ficha-set{color:var(--muted);font-size:14px;margin:0 0 10px}
    .ficha-tabla{width:100%;border-collapse:collapse;font-size:14px;margin:0 0 8px}
    .ficha-tabla caption{text-align:left;font-size:12px;color:var(--muted);padding-bottom:4px}
    .ficha-tabla th,.ficha-tabla td{text-align:left;padding:5px 0;border-bottom:1px solid var(--line);font-weight:400}
    .ficha-tabla td{text-align:right;font-weight:700;color:var(--green);white-space:nowrap}
    .ficha-nota{font-size:12px;color:var(--muted);margin:0 0 12px}
    .ficha .btn{width:100%;font-size:15px;padding:10px 14px}
    .ficha-link{font-size:14px;color:var(--green);font-weight:600;text-decoration:underline;min-height:44px;display:inline-flex;align-items:center}"""
rep('    .chip{min-height:44px;display:inline-flex;align-items:center}',
    '    .chip{min-height:44px;display:inline-flex;align-items:center}\n' + css)

rep("  $('schools-grid').innerHTML=schools.map(s=>card(s,'Set institucional 2027: buso poliéster + polera piqué.',schoolSizes,'Uniforme ',3000,'Agregar bordado institucional o nombre')).join('');",
    "  const slug=s=>s.toLowerCase().normalize('NFD').replace(/[\\u0300-\\u036f]/g,'').replace(/[^a-z0-9]+/g,'-').replace(/^-|-$/g,'');\n"
    "  $('schools-grid').innerHTML=schools.map(s=>card(s,'Set institucional 2027: buso poliéster + polera piqué.',schoolSizes,'Uniforme ',3000,'Agregar bordado institucional o nombre').replace('<div class=\"buy\">','<a class=\"ficha-link\" href=\"#'+slug(s)+'\">Ver ficha del colegio →</a><div class=\"buy\">')).join('');")

# Enlace directo: las grillas se dibujan al final, así que se recoloca la ficha pedida
rep("$('yr').textContent=new Date().getFullYear();",
    "$('yr').textContent=new Date().getFullYear();\n"
    "// Enlace directo a una ficha: la grilla se dibuja al final, así que se corrige la posición\n"
    "if(location.hash){const t=document.querySelector(location.hash);if(t&&t.classList.contains('ficha'))requestAnimationFrame(()=>t.scrollIntoView({block:'start'}))}")

open(p, 'w', encoding='utf-8').write(s)
print('fichas:', len(SCHOOLS), '| bytes:', len(s.encode()))
