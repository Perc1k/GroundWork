# Graphic sources

`make_hero.py` writes `assets/hero-light.svg` and `assets/hero-dark.svg`; `make_icon.py` writes the plugin icon and `assets/social-preview.png`. All text is converted to outlines, so the SVGs need no fonts to display.

To regenerate, install the tools and fonts, then run from this folder:

```bash
pip install fonttools uharfbuzz cairosvg
mkdir -p /tmp/fonts && cd /tmp/fonts
for p in @fontsource/barlow-condensed @fontsource/barlow @fontsource/ibm-plex-mono; do npm pack "$p"; done
for f in *.tgz; do tar xzf "$f" --one-top-level="${f%.tgz}"; done
cd - && mkdir -p out && python3 make_hero.py out && python3 make_icon.py
```

Fonts: Barlow and Barlow Condensed by Jeremy Tribby, IBM Plex Mono by IBM, all under the SIL Open Font License.

Design notes: a construction section drawing. Survey stakes with pink flagging tape mark the stages on a ground line; soil strata below are the foundation layers (brief, CLAUDE.md, pinned skills); a borehole is `/retrofit`; a drafting title block carries the install command. Palette: whiteprint #E9EEF0 and ink #1B2530 (light), slate #17212B and chalk #D5DEE4 (dark), flagging pink #E8337F / #FF4C93.
