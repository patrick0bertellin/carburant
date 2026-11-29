"""Construit docs/marques.json : numéro de station prix-carburants -> enseigne.

Sources :
1. liste des stations du module Home Assistant « prix_carburant » (Aohzan/hass-prixcarburant),
   tirée du site officiel prix-carburants.gouv.fr ;
2. OpenStreetMap (stations amenity=fuel portant ref:FR:prix-carburants), pour compléter.
"""
import json, sys, time, urllib.parse, urllib.request

OUT = sys.argv[1] if len(sys.argv) > 1 else 'docs/marques.json'
HASS = 'https://raw.githubusercontent.com/Aohzan/hass-prixcarburant/master/custom_components/prix_carburant/stations_name.json'
OVERPASS = ['https://overpass-api.de/api/interpreter', 'https://overpass.kumi.systems/api/interpreter', 'https://maps.mail.ru/osm/tools/overpass/api/interpreter']
QUERY = '[out:json][timeout:300];area["ISO3166-1"="FR"][admin_level=2]->.fr;nwr["amenity"="fuel"]["ref:FR:prix-carburants"](area.fr);out tags;'
UA = {'User-Agent': 'carburant-webapp/1.0 (github.com/patrick0bertellin/carburant)'}

NORMAL = {'total': 'TotalEnergies', 'totalenergies': 'TotalEnergies', 'total access': 'TotalEnergies Access',
          'totalenergies access': 'TotalEnergies Access', 'e.leclerc': 'Leclerc', 'leclerc': 'Leclerc',
          'intermarché': 'Intermarché', 'intermarche': 'Intermarché', 'super u': 'Système U', 'u': 'Système U',
          'hyper u': 'Système U', 'système u': 'Système U', 'carrefour market': 'Carrefour Market',
          'auchan': 'Auchan', 'esso': 'Esso', 'esso express': 'Esso Express', 'bp': 'BP', 'avia': 'Avia',
          'shell': 'Shell', 'eni': 'Eni', 'agip': 'Eni', 'casino': 'Casino', 'netto': 'Netto', 'dyneff': 'Dyneff'}

def norm(b):
    b = (b or '').strip()
    if not b or b.lower() in ('sans enseigne', 'indépendant sans enseigne', 'indépendant', 'independant', 'autre'):
        return ''
    return NORMAL.get(b.lower(), b)

def get(url, data=None, timeout=120):
    req = urllib.request.Request(url, data=data, headers=UA)
    with urllib.request.urlopen(req, timeout=timeout) as r:
        return json.load(r)

out = {}
try:
    for k, v in get(HASS).items():
        b = norm(v.get('brand'))
        if b: out[k] = b
    print('hass:', len(out))
except Exception as e:
    print('hass indisponible:', e)

for url in OVERPASS:
    try:
        j = get(url, urllib.parse.urlencode({'data': QUERY}).encode(), timeout=360)
        n = 0
        for el in j.get('elements', []):
            t = el.get('tags', {})
            b = norm(t.get('brand') or t.get('operator'))
            for ref in str(t.get('ref:FR:prix-carburants', '')).split(';'):
                ref = ref.strip()
                if ref.isdigit() and b and ref not in out:
                    out[ref] = b; n += 1
        print('osm:', n, 'ajouts via', url)
        break
    except Exception as e:
        print('overpass', url, 'indisponible:', e)
        time.sleep(10)

if len(out) < 3000:
    sys.exit('trop peu de stations (%d), fichier conservé' % len(out))
with open(OUT, 'w', encoding='utf-8') as f:
    json.dump(dict(sorted(out.items())), f, ensure_ascii=False, separators=(',', ':'))
print('total:', len(out))
