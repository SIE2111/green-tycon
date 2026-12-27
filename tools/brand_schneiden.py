# Schneidet Bogen B1 (docs/brand_bogen.md) nach assets/brand/: Flammen, Feuerwehrleute, verkohlter und junger Baum
import numpy as np
from PIL import Image

import weide_schneiden as w

ZIEL = w.ROOT / "assets" / "brand"
ZIEL.mkdir(parents=True, exist_ok=True)
w.schneide(next((w.ROOT / "assets" / "bogen_roh").glob("bogen_B1.*")), 4, 2,
           ["flamme_1", "flamme_2", "flamme_3", "flamme_4", "feuerwehrmann_spritze", "feuerwehrfrau_funk", "baum_verkohlt", "baum_jung"], ZIEL)

# Flammen unten weich ausblenden, sonst sieht man die gerade Kante
for i in range(1, 5):
    p = ZIEL / f"flamme_{i}.png"
    b = Image.open(p).convert("RGBA")
    a = np.asarray(b).copy()
    zeile = np.arange(a.shape[0])[:, None]
    a[..., 3] = (a[..., 3] * np.clip((a.shape[0] - 1 - zeile) / (a.shape[0] * 0.22), 0, 1)).astype(np.uint8)
    Image.fromarray(a).save(p)
