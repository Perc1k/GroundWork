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

Design notes: three steps on a drafting grid. A speech bubble with a pink question mark and a highlighted answer chip (it asks); a brief with a check-mark stamp (you approve); an arcade claw lifting a stack of four skills (it grabs a vetted stack). Palette: whiteprint #E9EEF0 and ink #1B2530 (light), slate #17212B and chalk #D5DEE4 (dark), pink #E8337F / #FF4C93. The plugin icon keeps the earlier flag-on-a-stake mark.
