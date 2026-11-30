"""Exécute une commande et enregistre sa sortie réelle sous forme d'image de terminal.

Usage : python scripts/capture_terminal.py <dossier_de_travail> <image.png> <commande> [filtre_regex]
"""
import re
import subprocess
import sys
import textwrap

from PIL import Image, ImageDraw, ImageFont

FONT = "C:/Windows/Fonts/consola.ttf"
FONT_BOLD = "C:/Windows/Fonts/consolab.ttf"
SIZE, WIDTH_CHARS = 18, 120
BG, FG = (30, 30, 30), (212, 212, 212)
GREEN, YELLOW, RED, CYAN = (78, 201, 120), (229, 192, 123), (240, 100, 100), (97, 175, 239)


def color_for(line: str):
    if re.search(r"Success|Apply complete|Destroy complete|Plan:|No changes|HTTP 200|successfully", line):
        return GREEN
    if re.search(r"Error|error|denied|Denied", line):
        return RED
    if "will be created" in line or line.lstrip().startswith("#"):
        return CYAN
    return FG


def main():
    cwd, out, cmd = sys.argv[1], sys.argv[2], sys.argv[3]
    pattern = sys.argv[4] if len(sys.argv) > 4 else None
    res = subprocess.run(cmd, cwd=cwd, shell=True, capture_output=True, text=True, encoding="utf-8", errors="replace")
    text = re.sub(r"\x1b\[[0-9;]*m", "", res.stdout + res.stderr)
    lines = [l.rstrip() for l in text.splitlines()]
    if pattern:
        lines = [l for l in lines if re.search(pattern, l)]
    while lines and not lines[0]:
        lines.pop(0)

    prompt = f"PS {cwd.replace('/', chr(92))}> "
    rows = [(prompt, YELLOW, cmd)]
    for l in lines:
        for part in textwrap.wrap(l, WIDTH_CHARS, drop_whitespace=False) or [""]:
            rows.append(("", color_for(l), part))

    font, bold = ImageFont.truetype(FONT, SIZE), ImageFont.truetype(FONT_BOLD, SIZE)
    cw = font.getbbox("M")[2]
    lh = int(SIZE * 1.4)
    img = Image.new("RGB", (cw * (WIDTH_CHARS + len(prompt) // 3) + 40, lh * len(rows) + 40), BG)
    d = ImageDraw.Draw(img)
    y = 20
    for pre, col, body in rows:
        x = 20
        if pre:
            d.text((x, y), pre, font=font, fill=FG)
            x += cw * len(pre)
            d.text((x, y), body, font=bold, fill=col)
        else:
            d.text((x, y), body, font=font, fill=col)
        y += lh
    img.save(out)
    print(f"{out} ({len(rows)} lignes, code retour {res.returncode})")


if __name__ == "__main__":
    main()
