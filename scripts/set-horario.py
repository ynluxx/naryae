p = 'index.html'
s = open(p, encoding='utf-8').read()

PAIRS = [
    ('"dayOfWeek":["Monday","Tuesday","Wednesday","Thursday","Friday"],"opens":"16:00","closes":"22:00"',
     '"dayOfWeek":["Monday","Tuesday","Wednesday","Thursday","Friday"],"opens":"16:00","closes":"20:00"'),
    ('{"@type":"OpeningHoursSpecification","dayOfWeek":"Saturday","opens":"10:00","closes":"18:00"}',
     '{"@type":"OpeningHoursSpecification","dayOfWeek":"Saturday","opens":"10:00","closes":"20:00"},{"@type":"OpeningHoursSpecification","dayOfWeek":"Sunday","opens":"10:00","closes":"20:00"}'),
    ('Lunes a viernes: 4:00 PM–10:00 PM<br>Sábado: 10:00 AM–6:00 PM',
     'Lunes a viernes: 4:00 PM–8:00 PM<br>Sábado y domingo: 10:00 AM–8:00 PM'),
    ('Lunes a viernes de 4:00 PM a 10:00 PM y sábados de 10:00 AM a 6:00 PM',
     'Lunes a viernes de 4:00 PM a 8:00 PM y sábados y domingos de 10:00 AM a 8:00 PM'),
]

for old, new in PAIRS:
    assert s.count(old) == 1, (old[:50], s.count(old))
    s = s.replace(old, new)

for bad in ('10:00 PM', '6:00 PM', '"closes":"22:00"', '"closes":"18:00"'):
    assert bad not in s, bad

open(p, 'w', encoding='utf-8').write(s)
print('horario actualizado')
