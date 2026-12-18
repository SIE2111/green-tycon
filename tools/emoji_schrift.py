"""Schneidet die Emoji-Schrift auf die Zeichen zu, die im Spiel vorkommen.

Im Browser gibt es keine System-Emojis, deshalb liefert das Spiel eine eigene Schrift mit
(scripts/Schriften.gd). Aufruf, wenn neue Emojis im Spiel dazukommen:

    pip install fonttools lxml brotli
    python tools/emoji_schrift.py <Pfad zu NotoColorEmoji-Regular.ttf>

Die ganze Schrift (ca. 25 MB, SIL Open Font License) liegt bei Google Fonts:
https://github.com/google/fonts/tree/main/ofl/notocoloremoji
"""
import glob
import io
import subprocess
import sys

AUSGABE = "assets/fonts/NotoColorEmoji-Auswahl.ttf"


def emoji_im_spiel() -> list[int]:
    gefunden = set()
    dateien = glob.glob("scripts/**/*.gd", recursive=True) + glob.glob("scenes/*.tscn")
    for datei in dateien:
        for zeichen in io.open(datei, encoding="utf-8").read():
            o = ord(zeichen)
            if o in (0x200D, 0xFE0F) or (o >= 0x2190 and not 0x2500 <= o < 0x25A0
                                         and o not in (0x2190, 0x2192, 0x2248, 0x2264, 0x2265, 0x2212, 0xD7)
                                         and not 0x2010 <= o <= 0x2027 and o != 0x20AC):
                gefunden.add(o)
    return sorted(gefunden)


def main() -> None:
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    zeichen = emoji_im_spiel()
    print(len(zeichen), "Zeichen")
    subprocess.run([
        sys.executable, "-m", "fontTools.subset", sys.argv[1],
        "--unicodes=" + ",".join("U+%X" % o for o in zeichen),
        "--layout-features=*", "--glyph-names", "--output-file=" + AUSGABE,
    ], check=True)


if __name__ == "__main__":
    main()
