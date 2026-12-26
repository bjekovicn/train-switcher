"""Adds the letters of Central European languages and Turkish (č, ć, đ, ą, ř, ğ ...) to assets/fonts/Fredoka.ttf, which
has the marks and the plain letters but not these pairs. Without them the phone draws such a letter in its own font.

Usage: pip install fonttools; python3 tool/font/add_latin_letters.py <original Fredoka.ttf> assets/fonts/Fredoka.ttf
The original is https://github.com/google/fonts/tree/main/ofl/fredoka (SIL Open Font License, see assets/fonts/OFL.txt).

Each letter is a composite of glyphs that are already in the font, placed at every weight and width like a mark the font
places itself (č like š), so the font stays variable.
"""
import sys

from fontTools.pens.boundsPen import BoundsPen
from fontTools.ttLib import TTFont
from fontTools.ttLib.tables._g_l_y_f import Glyph, GlyphComponent
from fontTools.ttLib.tables.TupleVariation import TupleVariation
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.varLib.models import VariationModel

# letters whose mark is placed like the mark of a letter the font has: (that letter, its base, the letters)
LIKE = [
    ("š", "s", {"č": "c", "ě": "e", "ř": "r", "ň": "n"}),
    ("Š", "S", {"Č": "C", "Ě": "E", "Ř": "R", "Ň": "N", "Ď": "D", "Ť": "T"}),
    ("é", "e", {"ć": "c", "ń": "n", "ś": "s", "ź": "z"}),
    ("É", "E", {"Ć": "C", "Ń": "N", "Ś": "S", "Ź": "Z"}),
    ("å", "a", {"ů": "u"}),
    ("Å", "A", {"Ů": "U"}),
    ("ç", "c", {"ş": "s"}),
    ("Ç", "C", {"Ş": "S"}),
]
# letters with one of the free-standing marks: over the middle, under the right end, after the letter, or through it
OVER = {"ż": ("z", "˙"), "Ż": ("Z", "˙"), "İ": ("I", "˙"), "ğ": ("g", "˘"), "Ğ": ("G", "˘")}
UNDER = {"ą": ("a", "˛"), "ę": ("e", "˛"), "Ą": ("A", "˛"), "Ę": ("E", "˛")}
AFTER = {"ď": ("d", "’"), "ť": ("t", "’")}
THROUGH = {"đ": ("d", "-")}
SAME = {"Đ": "Ð"}


def main(source, target):
    font = TTFont(source)
    cmap = font.getBestCmap()
    axes = {a.axisTag: (a.minValue, a.defaultValue, a.maxValue) for a in font["fvar"].axes}
    scaron = cmap[ord("š")]
    # the places where the font's own composites are drawn: the default and the peaks of their variations
    peaks = [{}]
    for variation in font["gvar"].variations[scaron]:
        peak = {tag: value[1] for tag, value in variation.axes.items()}
        if peak not in peaks:
            peaks.append(peak)

    def place(tag, value):
        low, default, high = axes[tag]
        return default + value * (high - default if value > 0 else default - low)

    masters = [
        instantiateVariableFont(TTFont(source), {tag: place(tag, peak.get(tag, 0)) for tag in axes}) for peak in peaks
    ]

    def box(master, char):
        pen = BoundsPen(master.getGlyphSet())
        master.getGlyphSet()[cmap[ord(char)]].draw(pen)
        return pen.bounds

    def advance(master, char):
        return master["hmtx"][cmap[ord(char)]][0]

    def middle(bounds):
        return (bounds[0] + bounds[2]) / 2

    letters = {}
    for like, like_base, pairs in LIKE:
        mark = font["glyf"][cmap[ord(like)]].components[1].glyphName
        for char, base in pairs.items():
            places = []
            for master in masters:
                component = master["glyf"][cmap[ord(like)]].components[1]
                ours, theirs = box(master, base), box(master, like_base)
                rise = 0 if char in "şŞ" else ours[3] - theirs[3]
                places.append((component.x + middle(ours) - middle(theirs), component.y + rise, advance(master, base)))
            letters[char] = (base, mark, places)
    for char, (base, mark) in OVER.items():
        places = []
        for master in masters:
            ours, theirs = box(master, base), box(master, mark)
            # as far over the letter as the acute is over e or E
            accent = "É" if char.isupper() else "é"
            gap = box(master, accent)[3] - box(master, "E" if char.isupper() else "e")[3]
            top = ours[3] if char.isupper() else box(master, "e")[3]
            height = theirs[3] - theirs[1]
            places.append((middle(ours) - middle(theirs), top + (gap - height) * 0.62 - theirs[1], advance(master, base)))
        letters[char] = (base, cmap[ord(mark)], places)
    for char, (base, mark) in UNDER.items():
        places = []
        for master in masters:
            ours, theirs = box(master, base), box(master, mark)
            inside = 0.62 if char in "ęĘ" else 0.86
            x = ours[0] + (ours[2] - ours[0]) * inside - middle(theirs)
            places.append((x, 0, advance(master, base)))
        letters[char] = (base, cmap[ord(mark)], places)
    for char, (base, mark) in AFTER.items():
        places = []
        for master in masters:
            ours, theirs = box(master, base), box(master, mark)
            x = ours[2] + 18 - theirs[0]
            y = box(master, "d")[3] - theirs[3]
            places.append((x, y, max(advance(master, base), round(x + theirs[2] + 10))))
        letters[char] = (base, cmap[ord(mark)], places)
    for char, (base, mark) in THROUGH.items():
        places = []
        for master in masters:
            ours, theirs = box(master, base), box(master, mark)
            x = ours[2] + 34 - theirs[2]
            y = (ours[3] + box(master, "e")[3]) / 2 - (theirs[1] + theirs[3]) / 2 + 12
            places.append((x, y, advance(master, base)))
        letters[char] = (base, cmap[ord(mark)], places)

    model = VariationModel(peaks, axisOrder=list(axes))
    new = {}
    for char, (base, mark, places) in letters.items():
        name = f"uni{ord(char):04X}"
        parts = []
        for index, part in enumerate((cmap[ord(base)], mark)):
            component = GlyphComponent()
            component.glyphName = part
            component.x, component.y = (0, 0) if index == 0 else (round(places[0][0]), round(places[0][1]))
            component.flags = 0x0400 if index == 0 else 0  # OVERLAP_COMPOUND
            parts.append(component)
        glyph = Glyph()
        glyph.numberOfContours = -1
        glyph.components = parts
        variations = []
        deltas = [
            tuple(d) for d in zip(*(model.getDeltas([p[i] for p in places]) for i in range(3)))
        ]
        supports = model.supports
        for support, delta in list(zip(supports, deltas))[1:]:
            x, y, wide = (round(d) for d in delta)
            # the two parts, then the four phantom points: left edge, right edge (the advance), top, bottom
            points = [(0, 0), (x, y), (0, 0), (wide, 0), (0, 0), (0, 0)]
            if any(p != (0, 0) for p in points):
                variations.append(TupleVariation(support, points))
        new[name] = (ord(char), glyph, places[0][2], variations)

    order = font.getGlyphOrder()
    font.setGlyphOrder(order + list(new))
    for name, (code, glyph, wide, variations) in new.items():
        font["glyf"].glyphs[name] = glyph
        font["glyf"].glyphOrder = font.getGlyphOrder()
        glyph.recalcBounds(font["glyf"])
        font["hmtx"][name] = (wide, glyph.xMin)
        font["gvar"].variations[name] = variations
        for table in font["cmap"].tables:
            if table.isUnicode():
                table.cmap[code] = name
    for char, twin in SAME.items():
        for table in font["cmap"].tables:
            if table.isUnicode():
                table.cmap[ord(char)] = cmap[ord(twin)]
    # it holds the widths of the old glyphs only; without it they are read from gvar
    del font["HVAR"]
    font.save(target)


if __name__ == "__main__":
    main(*sys.argv[1:])
