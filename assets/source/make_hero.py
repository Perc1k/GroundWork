"""Generates GroundWork's README hero (light + dark SVG): ask, approve, grab the stack.
All text is converted to outlines so it renders identically everywhere.
Fonts come from the fontsource npm packages listed in README.md (this folder)."""
import io, sys
import uharfbuzz as hb
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen

F = "/tmp/fonts/fontsource-{}/package/files/{}-latin-{}-normal.woff"
FONTS = {
    "cond800": F.format("barlow-condensed-5.3.1", "barlow-condensed", 800),
    "cond700": F.format("barlow-condensed-5.3.1", "barlow-condensed", 700),
    "sans400": F.format("barlow-5.3.1", "barlow", 400),
    "mono500": F.format("ibm-plex-mono-5.3.2", "ibm-plex-mono", 500),
    "mono600": F.format("ibm-plex-mono-5.3.2", "ibm-plex-mono", 600),
}
_cache = {}

def font(key):
    if key not in _cache:
        tt = TTFont(FONTS[key])
        buf = io.BytesIO(); tt.flavor = None; tt.save(buf)
        face = hb.Face(buf.getvalue()); hbf = hb.Font(face)
        _cache[key] = (tt, hbf, tt["head"].unitsPerEm)
    return _cache[key]

def text(s, x, y, size, key, fill, anchor="start"):
    """Shaped text as one <path>; returns (svg, width)."""
    tt, hbf, upem = font(key)
    buf = hb.Buffer(); buf.add_str(s); buf.guess_segment_properties()
    hb.shape(hbf, buf, {"kern": True, "liga": True})
    scale = size / upem
    order = tt.getGlyphOrder(); gs = tt.getGlyphSet()
    width = sum(p.x_advance for p in buf.glyph_positions) * scale
    ox = x - (width if anchor == "end" else width / 2 if anchor == "middle" else 0)
    pen = SVGPathPen(gs); cx = 0.0
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        tp = TransformPen(pen, (scale, 0, 0, -scale, ox + cx + pos.x_offset * scale, y - pos.y_offset * scale))
        gs[order[info.codepoint]].draw(tp)
        cx += pos.x_advance * scale
    return f'<path fill="{fill}" d="{pen.getCommands()}"/>', width

def wrap(s, width, size, key):
    """Greedy word wrap to a pixel width."""
    lines, cur = [], ""
    for word in s.split():
        trial = (cur + " " + word).strip()
        if cur and text(trial, 0, 0, size, key, "#000")[1] > width:
            lines.append(cur); cur = word
        else:
            cur = trial
    return lines + [cur]

THEMES = {
    "light": dict(paper="#E9EEF0", grid="#D5DDE2", ink="#1B2530", mute="#4A5763", card="#FFFFFF", rule="#B7C1C9",
                  pink="#E8337F", deep="#C21D5E", tint="#FCE4EE", tinttext="#8F1545", chip2="#9AA6B0", onink="#FFFFFF"),
    "dark":  dict(paper="#17212B", grid="#22303C", ink="#D5DEE4", mute="#9AA8B4", card="#22303C", rule="#4A5B69",
                  pink="#FF4C93", deep="#D42A70", tint="#3A1E2C", tinttext="#FF8DB9", chip2="#6B7B88", onink="#17212B"),
}

def bubble(t, ox, oy):
    """It asks: a speech bubble with a question mark and two answer chips."""
    g = [f'<g transform="translate({ox} {oy})">',
         f'<path d="M34 10 H206 Q230 10 230 34 V136 Q230 160 206 160 H105 L52 204 L62 160 H34 Q10 160 10 136 V34 Q10 10 34 10 Z" '
         f'fill="{t["card"]}" stroke="{t["ink"]}" stroke-width="4" stroke-linejoin="round"/>',
         text("?", 120, 130, 118, "cond800", t["pink"], anchor="middle")[0],
         f'<rect x="116" y="174" width="128" height="26" rx="13" fill="{t["tint"]}" stroke="{t["pink"]}" stroke-width="2.5"/>',
         f'<rect x="132" y="185" width="72" height="5" rx="2.5" fill="{t["pink"]}"/>',
         f'<rect x="116" y="208" width="104" height="26" rx="13" fill="{t["card"]}" stroke="{t["chip2"]}" stroke-width="2.5"/>',
         f'<rect x="132" y="219" width="56" height="5" rx="2.5" fill="{t["chip2"]}"/>',
         '</g>']
    return "".join(g)

def brief(t, ox, oy):
    """You approve the brief: a document with a check-mark stamp."""
    g = [f'<g transform="translate({ox} {oy})">',
         f'<path d="M58 12 H168 L202 46 V228 H58 Z" fill="{t["card"]}" stroke="{t["ink"]}" stroke-width="4" stroke-linejoin="round"/>',
         f'<path d="M168 12 V46 H202" fill="{t["paper"]}" stroke="{t["ink"]}" stroke-width="4" stroke-linejoin="round"/>']
    for y, w in ((66, 100), (88, 80), (110, 100), (132, 64), (154, 88)):
        g.append(f'<rect x="78" y="{y}" width="{w}" height="8" rx="4" fill="{t["rule"]}"/>')
    g += [f'<g transform="translate(184 184) rotate(-12)">',
          f'<circle r="47" fill="none" stroke="{t["pink"]}" stroke-width="3"/>',
          f'<circle r="40" fill="{t["pink"]}"/>',
          '<path d="M-17 1 L-5 14 L19 -13" fill="none" stroke="#FFFFFF" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>',
          '</g></g>']
    return "".join(g)

def claw(t, ox, oy):
    """It grabs a vetted stack: a claw lifting four skills."""
    g = [f'<g transform="translate({ox} {oy})">',
         f'<line x1="130" y1="0" x2="130" y2="40" stroke="{t["ink"]}" stroke-width="4"/>',
         f'<rect x="100" y="38" width="60" height="22" rx="6" fill="{t["ink"]}"/>',
         f'<path d="M108 60 L82 88 V214 L100 226" fill="none" stroke="{t["ink"]}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>',
         f'<path d="M152 60 L178 88 V214 L160 226" fill="none" stroke="{t["ink"]}" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>']
    slabs = [("tdd", t["deep"], None, "#FFFFFF"),
             ("design", t["card"], t["ink"], t["ink"]),
             ("debug", t["ink"], None, t["onink"]),
             ("verify", t["tint"], t["deep"], t["tinttext"])]
    for i, (label, fill, stroke, tc) in enumerate(slabs):
        y = 96 + i * 30
        s = f' stroke="{stroke}" stroke-width="2.5"' if stroke else ""
        g.append(f'<rect x="90" y="{y}" width="80" height="26" rx="5" fill="{fill}"{s}/>')
        g.append(text(label, 130, y + 18, 13, "mono600", tc, anchor="middle")[0])
    for x in (46, 238):
        g.append(f'<path d="M{x} 150 l-12 -12 l-12 12 M{x} 180 l-12 -12 l-12 12" fill="none" stroke="{t["pink"]}" '
                 f'stroke-width="3.5" stroke-linecap="round" stroke-linejoin="round"/>')
    g.append('</g>')
    return "".join(g)

def arrow(t, x, y):
    return (f'<path d="M{x+2} {y} h66 M{x+58} {y-9} l10 9 l-10 9" fill="none" stroke="{t["mute"]}" '
            f'stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/>')

def build(t):
    W, H = 1280, 640
    o = []; add = o.append
    add(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" role="img" aria-labelledby="t d">')
    add('<title id="t">GroundWork: ask, approve, grab the stack</title>')
    add('<desc id="d">Three steps. It asks: a speech bubble with a question mark and a suggested answer. '
        'You approve the brief: a document with a check-mark stamp; nothing gets built until you say yes. '
        'It grabs a vetted stack: a claw lifts four skills, tdd, design, debug and verify, checked first and pinned to that version. '
        'Install with /plugin marketplace add Perc1k/GroundWork.</desc>')
    add(f'<rect width="{W}" height="{H}" fill="{t["paper"]}"/>')
    for gx in range(40, W, 40):
        add(f'<line x1="{gx}" y1="0" x2="{gx}" y2="{H}" stroke="{t["grid"]}" stroke-width="1"/>')
    for gy in range(40, H, 40):
        add(f'<line x1="0" y1="{gy}" x2="{W}" y2="{gy}" stroke="{t["grid"]}" stroke-width="1"/>')

    add('<g transform="translate(0 30)">')  # centers the content vertically
    # Header
    add(text("Ask. Approve. Grab the stack.", 56, 112, 56, "cond800", t["ink"])[0])
    add(text("GroundWork", 1224, 76, 26, "cond700", t["ink"], anchor="end")[0])
    cmd = "/plugin marketplace add Perc1k/GroundWork"
    cw = text(cmd, 0, 0, 13, "mono500", t["paper"])[1]
    add(f'<rect x="{1224 - cw - 24}" y="88" width="{cw + 24}" height="32" rx="4" fill="{t["ink"]}"/>')
    add(text(cmd, 1224 - 12, 109, 13, "mono500", t["paper"], anchor="end")[0])

    # Three steps
    top = 176
    cols = [(78, bubble, "It asks", "One question at a time, each with a suggested answer"),
            (490, brief, "You approve the brief", "Nothing gets built until you say yes"),
            (902, claw, "It grabs a vetted stack", "Skills that were checked first, pinned to that version")]
    for x, draw, title, sub in cols:
        cx = x + 150
        add(draw(t, x + 20, top))
        add(text(title, cx, top + 240 + 40, 30, "cond700", t["ink"], anchor="middle")[0])
        for i, line in enumerate(wrap(sub, 280, 17, "sans400")):
            add(text(line, cx, top + 240 + 72 + i * 24, 17, "sans400", t["mute"], anchor="middle")[0])
    add(arrow(t, 398, top + 120))
    add(arrow(t, 810, top + 120))
    add('</g>')

    add('</svg>')
    return "\n".join(o)

if __name__ == "__main__":
    out = sys.argv[1]
    for name, t in THEMES.items():
        open(f"{out}/hero-{name}.svg", "w").write(build(t))
    print("written")
