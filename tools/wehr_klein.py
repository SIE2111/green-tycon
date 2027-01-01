# Kleines Wehr am Ausgang der Schlucht: schneidet das gemalte Wehr aus schlucht.png (samt Wassermaske aus schlucht_fluss.png)
# -> assets/landschaft/wehr_klein.png und wehr_klein_fluss.png. Nach einem neuen Schlucht-Bild die Punkte neu ablesen.
import os
from PIL import Image, ImageDraw, ImageFilter, ImageChops

os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
KASTEN = (530, 545, 728, 662)
UMRISS = [(537, 556), (560, 550), (577, 557), (592, 556), (598, 566), (604, 568), (622, 578), (634, 576), (650, 580), (654, 585), (670, 590), (680, 586), (698, 587), (712, 592), (726, 592),
          (722, 606), (716, 622), (706, 636), (692, 648), (676, 652), (664, 646), (650, 656), (620, 658), (590, 652), (566, 642), (548, 628), (538, 612), (532, 585)]
F = 4
m = Image.new('L', ((KASTEN[2] - KASTEN[0]) * F, (KASTEN[3] - KASTEN[1]) * F), 0)
ImageDraw.Draw(m).polygon([((x - KASTEN[0]) * F, (y - KASTEN[1]) * F) for x, y in UMRISS], fill=255)
m = m.resize((m.width // F, m.height // F), Image.LANCZOS)
weich = m.filter(ImageFilter.GaussianBlur(4)).point(lambda v: max(0, min(255, (v - 110) * 2)))
unten = Image.new('L', m.size, 0)     # nur unten, wo der Schaum in den Bach geht, ist der Rand weich
ImageDraw.Draw(unten).polygon([(0, 70), (22, 62), (60, 84), (118, 96), (130, 90), (150, 200), (0, 200)], fill=255)
m = Image.composite(weich, m, unten.filter(ImageFilter.GaussianBlur(3)))
for n in ['schlucht', 'schlucht_fluss']:
    b = Image.open('assets/landschaft/%s.png' % n).convert('RGBA').crop(KASTEN)
    b.putalpha(ImageChops.multiply(b.getchannel('A'), m))
    b.save('assets/landschaft/wehr_klein%s.png' % n.removeprefix('schlucht'))
