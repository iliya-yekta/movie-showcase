"""Generate the bundled dummy data and palette-only poster/backdrop/logo artwork.

Run from the project root:
    python tools/generate_assets.py

All artwork uses only the four brand colors (plus white/near-white and opacity
variants): #157A7A, #0B4352, #0F1C38, #FA932C.
"""

from __future__ import annotations

import json
import math
import random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
POSTERS = ASSETS / "posters"
BACKDROPS = ASSETS / "backdrops"
IMAGES = ASSETS / "images"
DATA = ASSETS / "data"

TEAL = (21, 122, 122)       # #157A7A
DEEP_TEAL = (11, 67, 82)    # #0B4352
NAVY = (15, 28, 56)         # #0F1C38
ORANGE = (250, 147, 44)     # #FA932C
WHITE = (250, 252, 252)
PALETTE = [NAVY, DEEP_TEAL, TEAL]

TITLES = [
    dict(uid="t01", title="The Last Horizon", type="movie", year=2025, releaseDate="2025-03-14", rating=8.7, voteCount=1240, runtime=132, seasons=None, genres=["Sci-Fi", "Adventure"], tagline="Beyond the edge, everything begins again.", overview="When a deep-space relay picks up a signal from a world that should not exist, a retired navigator assembles a crew to cross the last known horizon before the constellation disappears forever.", cast=["Mara Vance", "Idris Sol", "Elena Kade"], creator="Ari Ellison", maturity="PG-13", isPopular=True, isRecommended=True),
    dict(uid="t02", title="Neon Harbor", type="series", year=2024, releaseDate="2024-09-06", rating=8.4, voteCount=980, runtime=None, seasons=2, genres=["Thriller", "Drama"], tagline="Every tide brings a secret ashore.", overview="A dockside investigator returns to her hometown after a decade away and uncovers a network of disappearing cargo ships tied to the people she once trusted.", cast=["Nadia Cross", "Tomas Rye", "Jules Park"], creator="Hana Lind", maturity="TV-14", isPopular=True, isRecommended=True),
    dict(uid="t03", title="Echoes of Titan", type="movie", year=2023, releaseDate="2023-11-10", rating=8.1, voteCount=860, runtime=118, seasons=None, genres=["Sci-Fi", "Mystery"], tagline="The moon remembers what we forgot.", overview="An archivist stationed on a silent lunar outpost starts receiving recordings of conversations she has never had, leading to a race against a fading oxygen clock.", cast=["Soren Vale", "Priya Nair", "Cole Abbott"], creator="Lena Moris", maturity="PG-13", isPopular=False, isRecommended=True),
    dict(uid="t04", title="Amber Dusk", type="movie", year=2025, releaseDate="2025-01-24", rating=7.9, voteCount=640, runtime=106, seasons=None, genres=["Drama", "Romance"], tagline="One last summer, one last chance.", overview="Two estranged siblings spend a single week restoring their late grandmother's coastal observatory, rediscovering old letters and the warmth they had misplaced.", cast=["Clara Wynn", "Theo Marsh", "Rosa Delgado"], creator="Milo Grant", maturity="PG-13", isPopular=True, isRecommended=False),
    dict(uid="t05", title="The Teal Compass", type="series", year=2024, releaseDate="2024-04-18", rating=8.9, voteCount=1520, runtime=None, seasons=3, genres=["Adventure", "Fantasy"], tagline="Follow the light that has no north.", overview="A young mapmaker inherits a compass that points toward lost places, pulling her and a skeptical scholar into a journey across floating archipelagos and forgotten kingdoms.", cast=["Ayla Finch", "Oren Bell", "Sable Quinn"], creator="Rowan Hale", maturity="TV-PG", isPopular=True, isRecommended=True),
    dict(uid="t06", title="Static Bloom", type="movie", year=2022, releaseDate="2022-08-19", rating=7.6, voteCount=510, runtime=101, seasons=None, genres=["Thriller", "Sci-Fi"], tagline="Some signals are meant to stay buried.", overview="A sound engineer restoring an abandoned radio tower discovers a broadcast that predicts events hours before they happen — and the station seems to be listening back.", cast=["Jude Mercer", "Anika Rao", "Dane Holt"], creator="Vic Soren", maturity="R", isPopular=False, isRecommended=False),
    dict(uid="t07", title="Glass Meridian", type="series", year=2025, releaseDate="2025-05-02", rating=8.6, voteCount=1120, runtime=None, seasons=1, genres=["Mystery", "Drama"], tagline="The city keeps its secrets in plain sight.", overview="When a glassblower vanishes from a locked studio, an architectural photographer traces a pattern of mirrored rooms that connects the city's oldest families.", cast=["Iris Kwon", "Felix Arden", "Mona Vale"], creator="Noor Haddad", maturity="TV-14", isPopular=True, isRecommended=True),
    dict(uid="t08", title="Sons of the Current", type="movie", year=2024, releaseDate="2024-06-21", rating=7.8, voteCount=730, runtime=124, seasons=None, genres=["Action", "Adventure"], tagline="Ride the river that splits a continent.", overview="A pair of rival river pilots must share a single boat to deliver a vital cargo through rapids, bandit outposts, and a storm that changes the channel overnight.", cast=["Kai Darrow", "Rafael Cruz", "Tandi Osei"], creator="Bram Cole", maturity="PG-13", isPopular=False, isRecommended=False),
    dict(uid="t09", title="Paper Lanterns", type="movie", year=2023, releaseDate="2023-12-01", rating=8.5, voteCount=910, runtime=94, seasons=None, genres=["Animation", "Family"], tagline="Small lights can guide the longest night.", overview="A shy lantern-maker's apprentice folds a paper crane that comes alive and leads her through a winter festival to return a lost star to the sky.", cast=["Mina Sato", "Leo Fenn", "Yara Bloom"], creator="Studio Kestrel", maturity="G", isPopular=False, isRecommended=True),
    dict(uid="t10", title="Cobalt Silence", type="series", year=2022, releaseDate="2022-02-11", rating=8.2, voteCount=1050, runtime=None, seasons=2, genres=["Thriller", "Crime"], tagline="In a quiet town, every witness has a reason.", overview="A detective with a photographic memory investigates a string of midnight robberies in a mining town where everyone agrees to remember nothing.", cast=["Hollis Reed", "Greta Voss", "Samir Haddad"], creator="Doyle Finch", maturity="TV-MA", isPopular=True, isRecommended=False),
    dict(uid="t11", title="The Quiet Orbit", type="movie", year=2025, releaseDate="2025-07-09", rating=8.3, voteCount=680, runtime=112, seasons=None, genres=["Sci-Fi", "Drama"], tagline="Distance is a kind of silence.", overview="The sole caretaker of an orbital greenhouse must choose between keeping a fragile ecosystem alive and answering a distress call from a ship three days behind her.", cast=["Elin Voss", "Mateo Ruiz", "Ada Chen"], creator="Sasha Lindqvist", maturity="PG-13", isPopular=False, isRecommended=True),
    dict(uid="t12", title="Salt & Cinder", type="series", year=2023, releaseDate="2023-03-30", rating=7.7, voteCount=590, runtime=None, seasons=2, genres=["Drama", "Mystery"], tagline="What the sea takes, the shore returns.", overview="A marine biologist and a lighthouse keeper piece together a century-old shipwreck after strange artifacts begin washing up after every storm.", cast=["Freya Nolan", "Owen Pike", "Imani Brooks"], creator="Tess Marlow", maturity="TV-14", isPopular=False, isRecommended=False),
    dict(uid="t13", title="Midnight Cartographer", type="movie", year=2024, releaseDate="2024-10-04", rating=8.0, voteCount=720, runtime=116, seasons=None, genres=["Mystery", "Adventure"], tagline="Some streets only appear after dark.", overview="A night-shift cab driver who sketches unseen alleys stumbles onto a secret society mapping the city's forgotten entrances before dawn erases them.", cast=["Darius Cole", "Lila Moreau", "Bea Kim"], creator="Owen Ash", maturity="PG-13", isPopular=False, isRecommended=False),
    dict(uid="t14", title="After the Tide", type="movie", year=2021, releaseDate="2021-05-14", rating=7.5, voteCount=470, runtime=99, seasons=None, genres=["Drama"], tagline="Rebuilding starts with letting go.", overview="A fisherman's family reunites on a storm-battered island to decide whether to rebuild their home or finally leave the water behind.", cast=["Gwen Ives", "Petr Ander", "Nia Cole"], creator="Maren Sol", maturity="PG-13", isPopular=False, isRecommended=False),
    dict(uid="t15", title="Orchard of Echoes", type="series", year=2025, releaseDate="2025-02-20", rating=8.8, voteCount=1340, runtime=None, seasons=2, genres=["Fantasy", "Drama"], tagline="Every tree holds a voice waiting to be heard.", overview="In a valley where memory grows on branches, a young herbalist discovers that picking a fruit lets her relive — and perhaps mend — someone else's past.", cast=["Elara Moss", "Rowan Vale", "Cyrus Vane"], creator="Ivy Thorne", maturity="TV-PG", isPopular=True, isRecommended=True),
    dict(uid="t16", title="Vector Nine", type="movie", year=2024, releaseDate="2024-08-08", rating=7.9, voteCount=810, runtime=109, seasons=None, genres=["Action", "Sci-Fi"], tagline="Nine routes. One chance.", overview="A courier carrying an experimental navigation core has eight hours to cross a fortified megacity while nine rival teams predict every turn she takes.", cast=["Zara Knox", "Dex Hall", "Rin Okafor"], creator="Kade Mercer", maturity="PG-13", isPopular=False, isRecommended=True),
    dict(uid="t17", title="The Copper Door", type="series", year=2022, releaseDate="2022-11-17", rating=8.1, voteCount=690, runtime=None, seasons=3, genres=["Mystery", "Thriller"], tagline="Behind every locked room is a choice.", overview="An antique restorer finds a tiny copper door hidden inside a desk and follows its trail of owners through decades of unsolved disappearances.", cast=["Vera Shade", "Hugo Lane", "Talia Bram"], creator="Luckson Pike", maturity="TV-14", isPopular=False, isRecommended=False),
    dict(uid="t18", title="Blue Hour Express", type="movie", year=2023, releaseDate="2023-07-28", rating=7.4, voteCount=430, runtime=97, seasons=None, genres=["Comedy", "Adventure"], tagline="Wrong train. Right company.", overview="Two strangers board the same night train by mistake and spend a chaotic, funny journey across three borders trying to return a misplaced suitcase.", cast=["Pip Alvarez", "Jonas Berg", "Celia mode"], creator="Bella Franz", maturity="PG", isPopular=False, isRecommended=False),
    dict(uid="t19", title="North of Nowhere", type="movie", year=2025, releaseDate="2025-09-12", rating=8.0, voteCount=760, runtime=115, seasons=None, genres=["Thriller", "Action"], tagline="The road ends where the truth begins.", overview="A search-and-rescue pilot crashes in a frozen wilderness and realizes the stranded passenger she came to save has been waiting for her for years.", cast=["Rory Vance", "Sibyl Krause", "Emett Shaw"], creator="Axel Renn", maturity="PG-13", isPopular=True, isRecommended=False),
    dict(uid="t20", title="Small Wonders", type="series", year=2024, releaseDate="2024-01-19", rating=8.6, voteCount=880, runtime=None, seasons=2, genres=["Animation", "Comedy"], tagline="Big adventures in very small places.", overview="A curious field mouse and a forgetful clockwork beetle turn an ordinary garden shed into a bustling kingdom of tiny inventions and generous mischief.", cast=["Tessa Pip", "Barnaby Wren", "Dot Mole"], creator="Nibble & Co.", maturity="TV-Y", isPopular=False, isRecommended=True),
]

SEED_ACCOUNTS = [
    dict(id="acc-1", name="Demo Viewer", email="demo@movies.com", password="demo1234", favoriteIds=["t01", "t05", "t09"], watchlistIds=["t03", "t07", "t15"]),
]


def font(size: int, bold: bool = False):
    candidates = [
        r"C:\Windows\Fonts\bahnschrift.ttf" if bold else r"C:\Windows\Fonts\bahnschrift.ttf",
        r"C:\Windows\Fonts\segoeuib.ttf" if bold else r"C:\Windows\Fonts\segoeui.ttf",
        r"C:\Windows\Fonts\arialbd.ttf" if bold else r"C:\Windows\Fonts\arial.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ]
    for path in candidates:
        if Path(path).exists():
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def vertical_gradient(size, top, bottom):
    w, h = size
    img = Image.new("RGB", (w, h))
    draw = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        draw.line([(0, y), (w, y)], fill=c)
    return img


def add_motif(img: Image.Image, index: int, rng: random.Random):
    """Draw distinct abstract, palette-only geometric art."""
    w, h = img.size
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)
    motif = index % 6
    accent = ORANGE + (rng.randint(140, 220),)
    teal = TEAL + (rng.randint(90, 170),)
    deep = DEEP_TEAL + (rng.randint(110, 190),)
    navy = NAVY + (rng.randint(130, 210),)

    if motif == 0:  # giant rising sun / horizon
        r = int(w * 0.52)
        cx, cy = int(w * 0.5), int(h * (0.38 if h > w else 0.42))
        d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=accent, width=max(3, w // 130))
        for k in range(5):
            rr = r - k * int(w * 0.07)
            d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=teal, width=2)
        d.rectangle([0, int(h * 0.62), w, h], fill=navy)
    elif motif == 1:  # diagonal light bands
        for k in range(-4, 9):
            x = k * int(w * 0.19)
            d.polygon([(x, 0), (x + int(w * 0.08), 0), (x - int(h * 0.35), h), (x - int(h * 0.35) - int(w * 0.08), h)], fill=teal if k % 2 else deep)
        d.ellipse([w * 0.56, h * 0.18, w * 0.92, h * 0.18 + w * 0.36], outline=accent, width=max(4, w // 110))
    elif motif == 2:  # concentric portals
        cx, cy = int(w * 0.5), int(h * 0.4)
        for k in range(9):
            rr = int(min(w, h) * (0.08 + k * 0.055))
            color = accent if k == 4 else (teal if k % 2 == 0 else deep)
            d.ellipse([cx - rr, cy - rr, cx + rr, cy + rr], outline=color, width=max(2, w // 200))
    elif motif == 3:  # arch & reflection
        ax, ay = int(w * 0.18), int(h * 0.2)
        aw, ah = int(w * 0.64), int(h * 0.46)
        d.rounded_rectangle([ax, ay, ax + aw, ay + ah * 2], radius=aw // 2, outline=accent, width=max(4, w // 120))
        for k in range(6):
            yy = int(ay + ah * 0.9 + k * h * 0.045)
            d.line([(ax + k * 14, yy), (ax + aw - k * 14, yy)], fill=teal, width=3)
    elif motif == 4:  # orbital arcs & dots
        cx, cy = int(w * 0.62), int(h * 0.36)
        for k in range(6):
            rr = int(min(w, h) * (0.12 + k * 0.08))
            d.arc([cx - rr, cy - rr, cx + rr, cy + rr], start=200 + k * 12, end=350 + k * 8, fill=accent if k == 2 else teal, width=max(3, w // 150))
        for _ in range(14):
            px = rng.randint(int(w * 0.08), int(w * 0.92))
            py = rng.randint(int(h * 0.06), int(h * 0.6))
            r = rng.randint(2, max(3, w // 110))
            d.ellipse([px - r, py - r, px + r, py + r], fill=accent)
    else:  # stacked terrain waves
        for k in range(7):
            base = int(h * (0.32 + k * 0.075))
            points = [(0, h)]
            for x in range(0, w + 20, 20):
                y = base + int(math.sin(x / (w * 0.22) + k * 0.9) * h * 0.035)
                points.append((x, y))
            points.append((w, h))
            fill_color = accent if k == 2 else (deep if k % 2 else navy)
            d.polygon(points, fill=fill_color)
        d.ellipse([w * 0.62, h * 0.1, w * 0.62 + w * 0.24, h * 0.1 + w * 0.24], fill=accent)

    # Soft noise/grain for a printed-poster feel
    overlay = overlay.filter(ImageFilter.GaussianBlur(radius=0.4))
    return Image.alpha_composite(img.convert("RGBA"), overlay).convert("RGB")


def wrap(draw, text, fnt, max_width):
    words = text.split()
    lines, current = [], ""
    for word in words:
        trial = f"{current} {word}".strip()
        if draw.textbbox((0, 0), trial, font=fnt)[2] <= max_width:
            current = trial
        else:
            if current:
                lines.append(current)
            current = word
    if current:
        lines.append(current)
    return lines


def make_poster(item, index):
    w, h = 600, 900
    rng = random.Random(index + 17)
    top = PALETTE[index % 3]
    bottom = PALETTE[(index + 1) % 3]
    img = vertical_gradient((w, h), bottom, NAVY if index % 2 == 0 else DEEP_TEAL)
    img = add_motif(img, index, rng)

    # Bottom scrim for readable typography
    scrim = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(scrim)
    for y in range(int(h * 0.48), h):
        alpha = int(((y - h * 0.48) / (h * 0.52)) * 232)
        sd.line([(0, y), (w, y)], fill=NAVY + (alpha,))
    img = Image.alpha_composite(img.convert("RGBA"), scrim).convert("RGB")
    d = ImageDraw.Draw(img)

    # Top type badge
    badge = "SERIES" if item["type"] == "series" else "FILM"
    bf = font(22, bold=True)
    bw = d.textbbox((0, 0), badge, font=bf)[2]
    d.rounded_rectangle([36, 36, 36 + bw + 34, 82], radius=12, fill=ORANGE)
    d.text((53, 46), badge, font=bf, fill=NAVY)

    # Rating pill (top right)
    rf = font(22, bold=True)
    rtext = f"★ {item['rating']:.1f}"
    rw = d.textbbox((0, 0), rtext, font=rf)[2]
    d.rounded_rectangle([w - 36 - rw - 30, 36, w - 36, 82], radius=12, fill=NAVY)
    d.text((w - 36 - rw - 15, 46), rtext, font=rf, fill=WHITE)

    # Title
    tf = font(58, bold=True)
    lines = wrap(d, item["title"].upper(), tf, w - 80)
    y = h - 72 - len(lines) * 68 - 46
    d.rectangle([36, y - 22, 96, y - 16], fill=ORANGE)
    for line in lines:
        d.text((36, y), line, font=tf, fill=WHITE)
        y += 68

    # Genre + year footer
    gf = font(24)
    footer = f"{item['year']}  •  {'  /  '.join(item['genres'][:2])}"
    d.text((36, h - 72), footer, font=gf, fill=TEAL if bottom == NAVY else ORANGE)

    img.save(POSTERS / f"{item['uid']}.png", optimize=True)


def make_backdrop(item, index):
    w, h = 1200, 675
    rng = random.Random(index + 41)
    img = vertical_gradient((w, h), PALETTE[(index + 2) % 3], NAVY, )
    img = add_motif(img, index + 3, rng)

    # Left-to-right navy scrim so details text stays legible
    scrim = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(scrim)
    for x in range(w):
        alpha = int(max(0.0, 1.0 - x / (w * 0.78)) * 205)
        sd.line([(x, 0), (x, h)], fill=NAVY + (alpha,))
    img = Image.alpha_composite(img.convert("RGBA"), scrim).convert("RGB")
    d = ImageDraw.Draw(img)

    # Subtle watermark title on the right side
    tf = font(38, bold=True)
    lines = wrap(d, item["title"].upper(), tf, w * 0.42)
    y = h - 70 - len(lines) * 48
    for line in lines:
        d.text((int(w * 0.55), y), line, font=tf, fill=(160, 190, 195))
        y += 48

    img.save(BACKDROPS / f"{item['uid']}.png", optimize=True)


def make_logo():
    size = 256
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([6, 6, size - 6, size - 6], radius=58, fill=NAVY)
    d.rounded_rectangle([18, 18, size - 18, size - 18], radius=48, outline=TEAL, width=10)
    # Orange play triangle
    d.polygon([(104, 78), (104, 178), (186, 128)], fill=ORANGE)
    # Teal accent arc
    d.arc([42, 42, size - 42, size - 42], start=200, end=290, fill=TEAL, width=8)
    img.save(IMAGES / "logo.png", optimize=True)


def main():
    for folder in (POSTERS, BACKDROPS, IMAGES, DATA):
        folder.mkdir(parents=True, exist_ok=True)

    for item in TITLES:
        item["poster"] = f"assets/posters/{item['uid']}.png"
        item["backdrop"] = f"assets/backdrops/{item['uid']}.png"

    (DATA / "dummy_data.json").write_text(
        json.dumps({"titles": TITLES, "accounts": SEED_ACCOUNTS}, indent=2) + "\n",
        encoding="utf-8",
    )

    for index, item in enumerate(TITLES):
        make_poster(item, index)
        make_backdrop(item, index)
    make_logo()
    print(f"Generated {len(TITLES)} posters, {len(TITLES)} backdrops, logo and dummy_data.json")


if __name__ == "__main__":
    main()
