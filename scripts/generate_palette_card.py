#!/usr/bin/env python3
"""Generate an SVG swatch card of all built-in ByteOn Stats color palettes."""

from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "palettes.svg"

PALETTES = [
    ("traffic", ["#30D158", "#FFD60A", "#FF9F0A", "#FF453A", "#38BDF8"]),
    ("cyber", ["#00F5D4", "#00BBF9", "#9B5DE5", "#F15BB5", "#00F5D4"]),
    ("ocean", ["#2EC4B6", "#3A86FF", "#8338EC", "#FF006E", "#38BDF8"]),
    ("pastel", ["#80ED99", "#FFE66D", "#FFAD60", "#FF6B6B", "#72EFDD"]),
    ("sunset", ["#FFD166", "#F78C6B", "#EF476F", "#D90429", "#4CC9F0"]),
    ("nord", ["#A3BE8C", "#EBCB8B", "#D08770", "#BF616A", "#88C0D0"]),
    ("dracula", ["#50FA7B", "#F1FA8C", "#FFB86C", "#FF5555", "#8BE9FD"]),
    ("catppuccin", ["#A6E3A1", "#F9E2AF", "#FAB387", "#F38BA8", "#89DCEB"]),
    ("solarized", ["#859900", "#B58900", "#CB4B16", "#DC322F", "#268BD2"]),
    ("high_contrast", ["#00FF66", "#FFFF00", "#FF8800", "#FF2222", "#00E5FF"]),
    ("heat", ["#3B82F6", "#14B8A6", "#FACC15", "#EF4444", "#38BDF8"]),
    ("colorblind", ["#0072B2", "#56B4E9", "#E69F00", "#D55E00", "#009E73"]),
    ("emerald", ["#10B981", "#34D399", "#FBBF24", "#EF4444", "#2DD4BF"]),
    ("crimson", ["#F4A261", "#E76F51", "#E63946", "#9D0208", "#2A9D8F"]),
    ("gruvbox", ["#B8BB26", "#FABD2F", "#FE8019", "#FB4934", "#83A598"]),
    ("tokyo_night", ["#9ECE6A", "#E0AF68", "#FF9E64", "#F7768E", "#7DCFFF"]),
    ("rose_pine", ["#9CCFD8", "#F6C177", "#EA9A97", "#EB6F92", "#C4A7E7"]),
    ("monokai", ["#A6E22E", "#E6DB74", "#FD971F", "#F92672", "#66D9EF"]),
    ("one_dark", ["#98C379", "#E5C07B", "#D19A66", "#E06C75", "#61AFEF"]),
    ("everforest", ["#A7C080", "#DBBC7F", "#E69875", "#E67E80", "#7FBBB3"]),
    ("aura", ["#61FFCA", "#FFCA85", "#FF8F40", "#FF6767", "#A277FF"]),
    ("synthwave", ["#36F9F6", "#FEDE5D", "#FF8B39", "#FE4450", "#FF7EDB"]),
    ("kanagawa", ["#76946A", "#DCA561", "#FFA066", "#C34043", "#7E9CD8"]),
    ("nightfox", ["#81B29A", "#DBC074", "#F4A261", "#C94F6D", "#719CD6"]),
    ("ayu", ["#7FD962", "#FFB454", "#F29668", "#F07178", "#59C2FF"]),
    ("horizon", ["#27D797", "#FAC29A", "#F09383", "#E95678", "#25B0BC"]),
    ("material", ["#C3E88D", "#FFCB6B", "#F78C6C", "#F07178", "#89DDFF"]),
]


def main() -> int:
    cols = 3
    cw, ch = 220, 34
    pad = 16
    rows = (len(PALETTES) + cols - 1) // cols
    w = pad * 2 + cols * cw
    h = pad * 2 + 28 + rows * ch
    lines = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}">',
        f'<rect width="{w}" height="{h}" rx="12" fill="#18181B"/>',
        f'<text x="{pad}" y="{pad + 16}" fill="#F4F4F5" font-family="Segoe UI, sans-serif" font-size="14" font-weight="600">ByteOn Stats — Built-in Color Palettes ({len(PALETTES)} + mono + custom)</text>',
    ]
    for idx, (name, colors) in enumerate(PALETTES):
        r, c = divmod(idx, cols)
        x = pad + c * cw
        y = pad + 32 + r * ch
        lines.append(f'<text x="{x}" y="{y + 15}" fill="#D4D4D8" font-family="Segoe UI, sans-serif" font-size="12">{name}</text>')
        for j, hx in enumerate(colors):
            cx = x + 98 + j * 22
            lines.append(f'<rect x="{cx}" y="{y + 3}" width="16" height="16" rx="4" fill="{hx}"/>')
    lines.append("</svg>")
    content = "\n".join(lines) + "\n"
    import sys
    if "--check" in sys.argv:
        if not OUT.is_file() or OUT.read_text(encoding="utf-8") != content:
            print(f"OUT OF DATE: {OUT.relative_to(ROOT)} (run python scripts/generate_palette_card.py)")
            return 1
        print(f"OK: {OUT.relative_to(ROOT)} is up to date ({len(PALETTES)} palettes)")
        return 0
    OUT.write_text(content, encoding="utf-8", newline="\n")
    print(f"Wrote {OUT.relative_to(ROOT)} ({len(PALETTES)} palettes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
