# Macht ein gemaltes Tunnelportal breiter (Wunsch des Nutzers 1.1.2027: zwei Gleise und die Autobahn passen durch).
# Gestreckt wird entlang der Mauer, senkrechte Kanten bleiben senkrecht. cx, cy = Mitte der Oeffnung am Boden,
# steig = Gefaelle der Mauer im Bild, breit und hoch = Streckung, schieb = nach rechts entlang der Mauer.
import numpy as np
from PIL import Image, ImageDraw, ImageFilter


def strecke(bild, cx, cy, steig, breit, hoch, schieb=0.0):
    a = 1.0 / breit
    c = cx - (cx + schieb) * a
    e = 1.0 / hoch
    d = steig * (a - e)
    f = cy + steig * (c - cx) - cy * e + steig * cx * e
    return bild.convert('RGBa').transform(bild.size, Image.AFFINE, (a, 0, c, d, e, f), Image.BICUBIC).convert('RGBA')


def setze(bild, ecken, **maße):
    """Ersetzt im grossen Bild den Bereich rund um das Portal (ecken) durch den gestreckten"""
    m = Image.new('L', bild.size, 0)
    ImageDraw.Draw(m).polygon(ecken, fill=255)
    m = m.filter(ImageFilter.GaussianBlur(7))
    gross = strecke(Image.merge('RGBA', (m, m, m, Image.new('L', bild.size, 255))), **maße).getchannel('R')
    w = (np.maximum(np.asarray(m), np.asarray(gross)).astype(float) / 255)[..., None]   # auch dort, wo das alte Portal war

    def vor(x):   # Farben mal Deckkraft, sonst bekommen durchsichtige Stellen Saeume
        p = np.asarray(x).astype(float)
        p[..., :3] *= p[..., 3:] / 255
        return p

    p = vor(bild) * (1 - w) + vor(strecke(bild, **maße)) * w
    p[..., :3] = np.where(p[..., 3:] > 0.5, p[..., :3] * 255 / np.maximum(p[..., 3:], 0.5), 0)
    return Image.fromarray(np.clip(p + 0.5, 0, 255).astype('uint8'), 'RGBA')
