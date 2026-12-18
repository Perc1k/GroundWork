"""Generates GroundWork's README hero (light + dark SVG) and a PNG social preview.
All text is converted to outlines so it renders identically everywhere."""
import io, sys
import uharfbuzz as hb
from fontTools.ttLib import TTFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen

F = "/tmp/fonts/fontsource-{}/package/files/{}-latin-{}-normal.woff"
FONTS = {
    "cond600": F.format("barlow-condensed-5.3.1", "barlow-condensed", 600),
    "cond500": F.format("barlow-condensed-5.3.1", "barlow-condensed", 500),
    "sans400": F.format("barlow-5.3.1", "barlow", 400),
    "sans500": F.format("barlow-5.3.1", "barlow", 500),
    "sans600": F.format("barlow-5.3.1", "barlow", 600),
    "mono500": F.format("ibm-plex-mono-5.3.2", "ibm-plex-mono", 500),
}
_cache = {}

def font(key):
    if key not in _cache:
        tt = TTFont(FONTS[key])
        buf = io.BytesIO(); tt.flavor = None; tt.save(buf)
        face = hb.Face(buf.getvalue()); hbf = hb.Font(face)
        _cache[key] = (tt, hbf, tt["head"].unitsPerEm)
    return _cache[key]

def text(s, x, y, size, key, fill, anchor="start", track=0.0):
    """Shaped text as one <path>. track = extra letter-spacing in em."""
    tt, hbf, upem = font(key)
    buf = hb.Buffer(); buf.add_str(s); buf.guess_segment_properties()
    hb.shape(hbf, buf, {"kern": True, "liga": True})
    scale = size / upem
    order = tt.getGlyphOrder(); gs = tt.getGlyphSet()
    width = sum(p.x_advance for p in buf.glyph_positions) * scale + track * size * max(len(s) - 1, 0)
    ox = x - (width if anchor == "end" else width / 2 if anchor == "middle" else 0)
    pen = SVGPathPen(gs); cx = 0.0
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        tp = TransformPen(pen, (scale, 0, 0, -scale, ox + cx + pos.x_offset * scale, y - pos.y_offset * scale))
        gs[order[info.codepoint]].draw(tp)
        cx += pos.x_advance * scale + track * size
    return f'<path fill="{fill}" d="{pen.getCommands()}"/>', width

THEMES = {
    "light": dict(paper="#E9EEF0", ink="#1B2530", mute="#566472", faint="#B7C3CB", hatch="#C9D3D9",
                  pink="#E8337F", pinktext="#B8125F", card="#F5F8F9"),
    "dark":  dict(paper="#17212B", ink="#D5DEE4", mute="#8E9CA8", faint="#344553", hatch="#2F404E",
                  pink="#FF4C93", pinktext="#FF6FA8", card="#1C2833"),
}

def build(t):
    W, H = 1280, 640
    o = []
    add = o.append
    add(f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}" role="img" '
        f'aria-labelledby="t d">')
    add('<title id="t">GroundWork: lay the groundwork, then build</title>')
    add('<desc id="d">A construction section drawing. Survey stakes along a ground line mark the stages: /kickoff interview, '
        'brief, you approve, setup, /shop vetted skills, then the first working version rises as a structure, built and tested. '
        'A dimension line notes no code until you approve the brief. Below ground, layers show the brief, CLAUDE.md with '
        'verification commands, and skills pinned to reviewed commits. A borehole marks /retrofit for existing repos. '
        'A title block gives the install command: /plugin marketplace add Perc1k/GroundWork.</desc>')
    add('<defs>'
        f'<pattern id="h1" width="10" height="10" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">'
        f'<line x1="0" y1="0" x2="0" y2="10" stroke="{t["hatch"]}" stroke-width="2"/></pattern>'
        f'<pattern id="h2" width="9" height="9" patternUnits="userSpaceOnUse">'
        f'<circle cx="4.5" cy="4.5" r="1.4" fill="{t["hatch"]}"/></pattern>'
        f'<pattern id="h3" width="12" height="12" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">'
        f'<path d="M0 0V12M0 0H12" stroke="{t["hatch"]}" stroke-width="1.6"/></pattern>'
        '</defs>')
    add(f'<rect width="{W}" height="{H}" fill="{t["paper"]}"/>')
    # Faint drafting grid
    for gx in range(40, W, 40):
        add(f'<line x1="{gx}" y1="0" x2="{gx}" y2="{H}" stroke="{t["faint"]}" stroke-opacity="0.35" stroke-width="1"/>')
    for gy in range(40, H, 40):
        add(f'<line x1="0" y1="{gy}" x2="{W}" y2="{gy}" stroke="{t["faint"]}" stroke-opacity="0.35" stroke-width="1"/>')

    # Headline and pitch
    add(text("Lay the groundwork.", 62, 124, 96, "cond600", t["ink"])[0])
    add(text("Then build.", 62, 216, 96, "cond600", t["ink"])[0])
    add(text("Claude interviews you, writes the brief, picks vetted skills for your stack,", 66, 266, 22, "sans400", t["mute"])[0])
    add(text("and proves the work runs before it calls anything done.", 66, 294, 22, "sans400", t["mute"])[0])

    G = 470  # ground line
    stakes = [
        (150, "/kickoff", "Interview"),
        (330, "Brief", "Scope and stack"),
        (510, "You approve", None),
        (680, "Setup", "CLAUDE.md, checks"),
        (850, "/shop", "Vetted skills"),
    ]
    # Dimension line: the pitch
    dy = 330
    x1, x2 = 150, 510
    add(f'<g stroke="{t["pinktext"]}" stroke-width="1.6" fill="none">'
        f'<line x1="{x1}" y1="{dy}" x2="{x2}" y2="{dy}"/>'
        f'<line x1="{x1}" y1="{dy-8}" x2="{x1}" y2="{dy+8}"/><line x1="{x2}" y1="{dy-8}" x2="{x2}" y2="{dy+8}"/>'
        f'<line x1="{x1-5}" y1="{dy+5}" x2="{x1+5}" y2="{dy-5}"/><line x1="{x2-5}" y1="{dy+5}" x2="{x2+5}" y2="{dy-5}"/>'
        f'</g>')
    p, w = text("No code until you approve the brief", 0, 0, 19, "sans600", t["pinktext"])
    add(f'<rect x="{(x1+x2)/2 - w/2 - 8}" y="{dy-14}" width="{w+16}" height="26" fill="{t["paper"]}"/>')
    add(text("No code until you approve the brief", (x1 + x2) / 2, dy + 6, 19, "sans600", t["pinktext"], anchor="middle")[0])

    # Ground line and strata
    add(f'<line x1="32" y1="{G}" x2="{W-32}" y2="{G}" stroke="{t["ink"]}" stroke-width="3"/>')
    layers = [
        (G, G + 46, "h1", "PROJECT_BRIEF.md", "what you're building, and what you're not"),
        (G + 46, G + 92, "h2", "CLAUDE.md", "commands and verification depth"),
        (G + 92, G + 138, "h3", "Skills", "pinned to the commit that was reviewed"),
    ]
    for (ya, yb, pat, name, note) in layers:
        add(f'<rect x="32" y="{ya}" width="{826-32}" height="{yb-ya}" fill="url(#{pat})"/>')
        add(f'<line x1="32" y1="{yb}" x2="826" y2="{yb}" stroke="{t["faint"]}" stroke-width="1.5" stroke-dasharray="2 5"/>')
        pn, wn = text(name, 0, 0, 19, "sans600", t["ink"])
        pnote, wnote = text(note, 0, 0, 17, "sans400", t["mute"])
        add(f'<rect x="56" y="{ya+11}" width="{wn + wnote + 34}" height="26" rx="2" fill="{t["paper"]}"/>')
        add(text(name, 66, ya + 30, 19, "sans600", t["ink"])[0])
        add(text(note, 66 + wn + 12, ya + 30, 17, "sans400", t["mute"])[0])

    # Borehole for /retrofit
    bx = 716
    add(f'<rect x="{bx-11}" y="{G}" width="22" height="{138}" fill="{t["paper"]}" stroke="{t["ink"]}" stroke-width="1.6" stroke-dasharray="5 4"/>')
    for k, yy in enumerate(range(G + 10, G + 130, 20)):
        add(f'<rect x="{bx-6}" y="{yy}" width="12" height="12" fill="{t["mute"] if k % 2 else t["faint"]}"/>')
    add(text("/retrofit", bx + 24, G + 58, 19, "sans600", t["ink"])[0])
    add(text("existing repos", bx + 24, G + 80, 16, "sans400", t["mute"])[0])
    # Bore joins setup
    add(f'<path d="M{bx} {G} C {bx} {G-18}, 690 {G-14}, 683 {G-4}" fill="none" stroke="{t["ink"]}" stroke-width="1.6" stroke-dasharray="4 4"/>')

    # Stakes
    for (sx, name, sub) in stakes:
        if name == "You approve":
            # Survey benchmark: a control point on the ground
            cy = G - 30
            add(f'<line x1="{sx}" y1="{G}" x2="{sx}" y2="{cy+16}" stroke="{t["ink"]}" stroke-width="2"/>')
            add(f'<circle cx="{sx}" cy="{cy}" r="16" fill="{t["paper"]}" stroke="{t["pink"]}" stroke-width="3"/>')
            add(f'<path d="M{sx} {cy} L{sx} {cy-16} A16 16 0 0 1 {sx+16} {cy} Z" fill="{t["pink"]}"/>')
            add(f'<path d="M{sx} {cy} L{sx} {cy+16} A16 16 0 0 1 {sx-16} {cy} Z" fill="{t["pink"]}"/>')
            add(text(name, sx, cy - 30, 21, "sans600", t["ink"], anchor="middle")[0])
            continue
        top = G - 74
        add(f'<line x1="{sx}" y1="{G+6}" x2="{sx}" y2="{top}" stroke="{t["ink"]}" stroke-width="3" stroke-linecap="square"/>')
        add(f'<path d="M{sx+1.5} {top} h34 l-8 8 l8 8 h-34 z" fill="{t["pink"]}"/>')
        add(text(name, sx - 2, top - 30, 21, "sans600", t["ink"])[0])
        add(text(sub, sx - 2, top - 10, 16, "sans400", t["mute"])[0])

    # First slice: a structure rising from the ground, upper floors still planned (dashed)
    bx0, bx1, gy = 980, 1180, G
    floors = [gy, gy - 46, gy - 92, gy - 138]
    add(f'<g stroke="{t["ink"]}" stroke-width="2.4" fill="none">')
    add(f'<rect x="{bx0}" y="{floors[1]}" width="{bx1-bx0}" height="{gy-floors[1]}" fill="{t["card"]}"/>')
    for cx in (bx0, (bx0 + bx1) / 2, bx1):
        add(f'<line x1="{cx}" y1="{gy}" x2="{cx}" y2="{floors[1]}"/>')
    add(f'<line x1="{bx0}" y1="{floors[1]}" x2="{(bx0+bx1)/2}" y2="{gy}" stroke-width="1.4"/>')
    add('</g>')
    add(f'<g stroke="{t["mute"]}" stroke-width="1.6" stroke-dasharray="6 5" fill="none">')
    for fy in floors[2:]:
        add(f'<line x1="{bx0}" y1="{fy}" x2="{bx1}" y2="{fy}"/>')
    for cx in (bx0, (bx0 + bx1) / 2, bx1):
        add(f'<line x1="{cx}" y1="{floors[1]}" x2="{cx}" y2="{floors[3]}"/>')
    add('</g>')
    add(f'<path d="M{bx1-26} {floors[1]-6} l9 9 l17 -19" fill="none" stroke="{t["pink"]}" stroke-width="4" stroke-linecap="round" stroke-linejoin="round"/>')
    add(text("First working version", bx0, floors[3] - 30, 21, "sans600", t["ink"])[0])
    add(text("built and tested", bx0, floors[3] - 10, 16, "sans400", t["mute"])[0])

    # Title block
    tx, ty, tw, th = 872, 512, 376, 100
    add(f'<rect x="{tx}" y="{ty}" width="{tw}" height="{th}" fill="{t["card"]}" stroke="{t["ink"]}" stroke-width="2"/>')
    add(f'<line x1="{tx}" y1="{ty+52}" x2="{tx+tw}" y2="{ty+52}" stroke="{t["ink"]}" stroke-width="1.2"/>')
    add(f'<line x1="{tx+212}" y1="{ty}" x2="{tx+212}" y2="{ty+52}" stroke="{t["ink"]}" stroke-width="1.2"/>')
    add(text("GroundWork", tx + 14, ty + 38, 32, "cond600", t["ink"])[0])
    add(text("Claude Code plugin", tx + 226, ty + 23, 15, "sans500", t["mute"])[0])
    add(text("MIT licensed", tx + 226, ty + 42, 15, "sans400", t["mute"])[0])
    add(text("/plugin marketplace add Perc1k/GroundWork", tx + 16, ty + 81, 14, "mono500", t["ink"])[0])

    add('</svg>')
    return "\n".join(o)

if __name__ == "__main__":
    out = sys.argv[1]
    for name, t in THEMES.items():
        svg = build(t)
        open(f"{out}/hero-{name}.svg", "w").write(svg)
    print("written")
