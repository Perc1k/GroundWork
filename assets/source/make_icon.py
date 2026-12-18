import cairosvg
S = 1024
paper, ink, hatch, pink = "#17212B", "#D5DEE4", "#2F404E", "#FF4C93"
G = 620  # ground
svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{S}" height="{S}" viewBox="0 0 {S} {S}">
<defs><pattern id="h" width="40" height="40" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">
<line x1="0" y1="0" x2="0" y2="40" stroke="{hatch}" stroke-width="10"/></pattern></defs>
<rect width="{S}" height="{S}" fill="{paper}"/>
<rect x="0" y="{G}" width="{S}" height="{S-G}" fill="url(#h)"/>
<line x1="0" y1="{G+130}" x2="{S}" y2="{G+130}" stroke="{hatch}" stroke-width="8" stroke-dasharray="10 22"/>
<line x1="0" y1="{G}" x2="{S}" y2="{G}" stroke="{ink}" stroke-width="22"/>
<line x1="400" y1="{G+40}" x2="400" y2="236" stroke="{ink}" stroke-width="30" stroke-linecap="square"/>
<path d="M415 236 h250 l-62 70 l62 70 h-250 z" fill="{pink}"/>
</svg>'''
open("out/icon.svg","w").write(svg)
cairosvg.svg2png(bytestring=svg.encode(), write_to="out/icon.png", output_width=S)
cairosvg.svg2png(url="out/hero-light.svg", write_to="out/social-preview.png", output_width=1280)
print("ok")
