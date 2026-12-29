"""Macht alle Stuecke in assets/musik gleich laut (-15 LUFS, 29.12.2026 lauter als vorher) und fuer die Web-Version als MP3 nach web/musik.

    python tools/musik_laut.py [Ordner mit den Originalen]

Braucht das Python-Paket imageio-ffmpeg. Im Browser spielt die Musik der Browser selbst (scripts/Musik.gd), deshalb liegt sie dort nicht im Spiel.
"""
import glob
import json
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor

import imageio_ffmpeg

F = imageio_ffmpeg.get_ffmpeg_exe()
VON = sys.argv[1] if len(sys.argv) > 1 else "assets/musik"
LAUT = -15.0


def miss(datei):
    aus = subprocess.run([F, "-hide_banner", "-i", datei, "-af", "loudnorm=print_format=json", "-f", "null", "-"], capture_output=True).stderr.decode("utf-8", "replace")
    return float(json.loads(aus[aus.rindex("{"):aus.rindex("}") + 1])["input_i"])


def mache(datei):
    name = os.path.splitext(os.path.basename(datei))[0]
    mehr = LAUT - miss(datei)
    if abs(mehr) < 0.7:
        print(name, "passt schon")
        ton = "anull"
    else:
        # lauter, Spitzen fangen
        ton = "volume=%.2fdB,alimiter=limit=0.84:attack=5:release=80:level=false" % mehr
        subprocess.run([F, "-y", "-v", "error", "-i", datei, "-af", ton, "-ar", "44100", "-c:a", "libvorbis", "-q:a", "4", "neu_%s.ogg" % name], check=True)
        os.replace("neu_%s.ogg" % name, "assets/musik/%s.ogg" % name)
    subprocess.run([F, "-y", "-v", "error", "-i", datei, "-af", ton, "-ar", "44100", "-map_metadata", "-1", "-c:a", "libmp3lame", "-b:a", "112k", "web/musik/%s.mp3" % name], check=True)
    print(name, round(mehr, 1), "dB, jetzt", miss("web/musik/%s.mp3" % name))


os.makedirs("web/musik", exist_ok=True)
with ThreadPoolExecutor(3) as p:
    list(p.map(mache, sorted(glob.glob(VON + "/*.ogg"))))
