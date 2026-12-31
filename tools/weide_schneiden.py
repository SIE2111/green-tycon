"""Schneidet die Weide-Boegen (pinker Hintergrund) in einzelne Bilder nach assets/weide/.

assets/bogen_roh/bogen_W1.*  (20 Dinge, 5x4) und bogen_W2.* (12 Tiere, 4x3), siehe docs/weide_bogen.md.
Aufruf im Projektordner:  python tools/weide_schneiden.py
"""
from collections import deque
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

ROOT = Path(__file__).resolve().parent.parent
ZIEL = ROOT / "assets" / "weide"
MAX_SEITE = 256
BOEGEN = {
    "bogen_W1": (5, 4, ["kuh_schwarz", "kuh_schwarz_grast", "kuh_braun", "kalb", "pferd",
                        "schaf", "schaf_grast", "schwein", "ferkel", "pferd_grast",
                        "ziege", "huhn", "hahn", "zaun_schraeg", "zaun_gerade",
                        "zaun_tief", "pfosten", "traenke", "futtertrog", "steine"]),
    # vom zweiten Bogen nur, was es im ersten nicht gibt ("" = auslassen)
    "bogen_W2": (4, 3, ["", "", "lamm", "", "schwein_wuehlt", "", "", "ziege_grast", "", "", "", ""]),
    # Karten-Spiele, siehe docs/spiele_bogen.md (Ziel assets/spiele)
    "bogen_S1": (5, 4, ["kroete", "eimer", "stall", "stall_hinten", "unterstand",
                        "unterstand_hinten", "sandbad", "napf", "fuchs", "bienenstock",
                        "jakobskreuzkraut", "herbstzeitlose", "loewenzahn", "salweide", "apfelbaum",
                        "klee", "lavendel", "fetthenne", "efeu", "geranie"]),
    "bogen_S7": (3, 3, ["bagger_kette", "bagger_haus_hinten", "bagger_haus_vorn", "bagger_arm", "bagger_stiel",
                        "bagger_schaufel", "schrott", "betonbruch", "taucher"]),
    "bogen_S2": (2, 1, ["bank_hinten", "gartentisch_hinten"]),
    # Blumen fuer die Bienenweide, siehe docs/blumen_bogen.md (ersetzt die Blumen aus bogen_S1)
    "bogen_S3": (4, 3, ["krokus", "salweide", "loewenzahn", "apfelbaum", "klee", "lavendel",
                        "sonnenblume", "fetthenne", "efeu", "geranie", "rose", "bienenstock"]),
    # Fische und Angler am Fluss, siehe docs/fische_bogen.md (Ziel assets/fluss)
    "bogen_F1": (4, 2, ["forelle", "aesche", "barbe", "lachs", "hecht", "barsch", "rotauge", "aal"]),
    "bogen_F2": (4, 2, ["angler_steht", "angler_wurf", "angler_drill", "angler_freut",
                        "anglerin_sitzt", "anglerin_kescher", "anglerin_misst", "anglerin_frei"]),
    # Riesenrad und Achterbahn im Vergnuegungspark, siehe docs/kirmes_bogen.md (Ziel assets/kirmes)
    "bogen_K2": (3, 2, ["gondel_rot", "gondel_orange", "gondel_gelb", "bahn_vorn", "bahn_mitte", ""]),
    "bogen_S4": (2, 1, ["truhe", "loch"]),   # Schatzsuche
    # was in den Spielen noch gezeichnete Formen sind (27.12.2026), ersetzt S1, S2 und S4
    "bogen_S5": (3, 3, ["stall", "stall_hinten", "sandbad", "napf", "unterstand", "unterstand_hinten",
                        "kroete", "eimer", "truhe"]),
    "bogen_S6": (3, 3, ["loch", "bank_hinten", "gartentisch_hinten", "jakobskreuzkraut", "herbstzeitlose",
                        "gaensebluemchen", "wiesenklee", "schilf", "kies"]),
    # Weingarten und Hopfenfeld, siehe docs/reben_bogen.md (Ziel assets/felder)
    "bogen_L1": (4, 3, ["rebe_1", "rebe_2", "rebe_3", "rebe_4", "hopfen_1", "hopfen_2", "hopfen_3", "hopfen_4",
                        "winzer_1", "winzer_2", "hopfenbauer_1", "hopfenbauer_2"]),
}


def teile(maske: np.ndarray):
    """Zusammenhaengende Flecken der (halb verkleinerten) Maske als Punktlisten."""
    h, w = maske.shape
    frei = maske.copy()
    for sy, sx in zip(*np.nonzero(maske)):
        if not frei[sy, sx]:
            continue
        frei[sy, sx] = False
        q, punkte = deque([(sy, sx)]), []
        while q:
            y, x = q.popleft()
            punkte.append((y, x))
            for ny, nx in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
                if 0 <= ny < h and 0 <= nx < w and frei[ny, nx]:
                    frei[ny, nx] = False
                    q.append((ny, nx))
        yield np.array(punkte)


def schneide(pfad: Path, spalten: int, reihen: int, namen: list, ziel: Path = ZIEL) -> None:
    rgb = np.asarray(Image.open(pfad).convert("RGB")).astype(np.int16)
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    pink = np.minimum(r, b) - g          # wie stark das Pixel nach Hintergrund aussieht
    motiv = pink < 90
    h, w = motiv.shape
    zelle = np.full((h, w), -1, dtype=np.int16)
    for p in teile(motiv[::2, ::2]):
        if len(p) < 30:
            continue
        y, x = p.mean(axis=0) * 2
        nr = int(y / (h / reihen)) * spalten + int(x / (w / spalten))
        zelle[p[:, 0] * 2, p[:, 1] * 2] = nr
    # auf volle Groesse ausdehnen
    for dy, dx in ((0, 1), (1, 0), (1, 1)):
        zelle[dy::2, dx::2] = zelle[0::2, 0::2][:zelle[dy::2, dx::2].shape[0], :zelle[dy::2, dx::2].shape[1]]
    # pinken Saum entfaerben
    rand = np.asarray(Image.fromarray(((~motiv) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(7))) > 0
    saum = rand & motiv & (pink > 25)
    out = rgb.copy()
    for k in (0, 2):
        out[:, :, k][saum] = np.minimum(out[:, :, k][saum], g[saum] + 25)
    for nr, name in enumerate(namen):
        if name == "":
            continue
        drin = motiv & (zelle == nr)
        alpha = Image.fromarray((drin * 255).astype(np.uint8)).filter(ImageFilter.MinFilter(3))
        bild = Image.fromarray(out.astype(np.uint8), "RGB").convert("RGBA")
        bild.putalpha(alpha)
        kasten = alpha.getbbox()
        if kasten is None:
            print("LEER:", name)
            continue
        bild = bild.crop(kasten)
        bild.thumbnail((MAX_SEITE, MAX_SEITE), Image.LANCZOS)
        bild.save(ziel / (name + ".png"))
        print(name, bild.size)


def main() -> None:
    ZIEL.mkdir(parents=True, exist_ok=True)
    for stamm, (spalten, reihen, namen) in BOEGEN.items():
        for p in ROOT.glob("assets/bogen_roh/%s.*" % stamm):
            if p.suffix.lower() in (".png", ".jpg", ".jpeg", ".webp"):
                ziel = ROOT / "assets" / {"S": "spiele", "F": "fluss", "K": "kirmes", "L": "felder"}.get(stamm[6], "weide")
                ziel.mkdir(parents=True, exist_ok=True)
                schneide(p, spalten, reihen, namen, ziel)


if __name__ == "__main__":
    main()
