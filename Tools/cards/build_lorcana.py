#!/usr/bin/env python3
"""Build Sbu Binder's Lorcana catalog: one read-only SQLite file for the app bundle.

Usage: python3 Tools/cards/build_lorcana.py [--side 300] [--quality 0.35] [--test-images 40] [--size-only]

Source: LorcanaJSON (https://lorcanajson.org), the bulk allCards.json of every language it publishes.
Card images come from the official Ravensburger image host the JSON points to.

Writes Apps/SbuBinder/SbuBinder/Packs/Lorcana/lorcana.sqlite (git-ignored: it holds card images,
and the repo is public). Downloads are cached in Tools/cards/.cache, so rerunning after a new set
only fetches what changed. Rerun it when LorcanaJSON publishes a new set.

Tables:
  card(id, set_code, number, rarity, color, type, cost, artists, base_id, enchanted_id, thumb, print)
  card_text(card_id, lang, line_key, name, version, full_name, full_text, flavor, full_identifier, raw_json)
           raw_json is LorcanaJSON's whole record for the card in that language, raw-DEFLATE compressed
  print is the Vision revision 2 feature print as little-endian float16
  card_search  FTS5 over every language's names, for the manual search
  card_set(code, lang, name, number, base_count)
  card_sale(card_id, name, finishes, cardmarket_id, cardmarket_url, expansion, version, is_repeated, has_lookalike)
            is_repeated: another card of the expansion has the same name
            has_lookalike: the browser extension, which matches names word by word, can take it for a card with
            another name ("Lantern" for "Rose Lantern")
  meta(key, value)

line_key is the printed bottom line without the language ("1/204 • EN • 1" -> "1/204|1"), the same key the
app's parser builds from OCR. It belongs to the printing, not the card: some promos carry a different set number
in each language (11/P3 • EN • 9, 11/P3 • FR • 1). It is not unique either: a few promos share one line
(Moana and Vaiana, 26/P2 set 7).
"""
from __future__ import annotations

import argparse
import concurrent.futures
import hashlib
import io
import json
import re
import shutil
import struct
import sqlite3
import subprocess
import sys
import urllib.request
import zipfile
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CACHE = Path(__file__).resolve().parent / ".cache"
OUT = ROOT / "Apps/SbuBinder/SbuBinder/Packs/Lorcana/lorcana.sqlite"
TEST_PHOTOS = ROOT / "Apps/SbuBinder/SbuBinderTests/Photos/official"
FEATURE_PRINTS = Path(__file__).resolve().parent / "featureprints.swift"
SITE = "https://lorcanajson.org"
USER_AGENT = "SbuBinderCatalogBuilder/1.0"
# The art window on a straightened card, in top-left normalized coordinates. Same values as LorcanaPack.artRegion.
ART_REGION = (0.04, 0.04, 0.92, 0.48)
LINE = re.compile(r"^(?P<left>.*?)\s*[•·]\s*(?P<lang>[A-Z]{2})\s*[•·]\s*(?P<right>\S+)\s*$")
CARDMARKET = re.compile(r"^https://www\.cardmarket\.com/en/Lorcana/Products/Singles/([^/]+)/[^/]+?(?:-V(\d+))?$")
# (name, version) the extension still takes for their V.1: their own names hold a 2, so "(V.2)" adds nothing.
LOOKALIKE_VERSIONS = {("Stitch - Experiment 626", 2), ("I2I", 2), ("Angel - Experiment 624", 2)}


def line_key(full_identifier: str) -> str | None:
    """'1/204 • EN • 1' -> '1/204|1', '1 TFC • EN • 4/P1' -> '1TFC|4/P1', 'EN • Q3' -> None."""
    match = LINE.match(full_identifier)
    if not match or not match["left"].strip():
        return None
    left = re.sub(r"\s+", "", match["left"]).upper()
    return f"{left}|{match['right'].upper()}"


def sale_row(card: dict) -> tuple:
    """(finishes, Cardmarket id, url, expansion, version) from a LorcanaJSON record."""
    links = card.get("externalLinks") or {}
    url = (links.get("cardmarketUrl") or "").split("?")[0] or None
    match = CARDMARKET.match(url or "")
    types = card.get("foilTypes") or []
    finishes = [name for name, held in (
        ("normal", not types or "None" in types),
        ("foil", not types or any(kind != "None" for kind in types)),
    ) if held]
    return (",".join(finishes), links.get("cardmarketId"), url,
            match[1] if match else None, int(match[2]) if match and match[2] else None)


def name_words(name: str) -> list[str]:
    return [re.sub(r"'s$|'$", "", word) for word in re.findall(r"[^\W_]+(?:'[^\W_]+)*", name.lower().replace("\u2019", "'"))]


def has_lookalike(name: str, others: list[str]) -> bool:
    """Whether every word of `name` is inside a word of another name: the extension's fuzzy search can pick that one.

    On the catalog of November 2026 this gives exactly the names its matcher got wrong in 2.2 million searches.
    """
    words = name_words(name)
    return any(all(any(word in part for part in name_words(other)) for word in words) for other in others if other != name)


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=60) as response:
        return response.read()


def languages() -> list[str]:
    page = fetch(f"{SITE}/").decode()
    found = sorted(set(re.findall(r"files/current/(\w+)/allCards\.json\.zip\"", page)))
    if "en" not in found:
        sys.exit("LorcanaJSON home page lists no English file: the layout changed, check the site")
    return found


def load_language(lang: str) -> dict:
    """The bulk file for one language, downloaded only when its MD5 changed."""
    folder = CACHE / "json" / lang
    folder.mkdir(parents=True, exist_ok=True)
    expected = fetch(f"{SITE}/files/current/{lang}/allCards.json.zip.md5").decode().split()[0]
    archive = folder / "allCards.json.zip"
    if not archive.exists() or hashlib.md5(archive.read_bytes()).hexdigest() != expected:
        archive.write_bytes(fetch(f"{SITE}/files/current/{lang}/allCards.json.zip"))
        if hashlib.md5(archive.read_bytes()).hexdigest() != expected:
            sys.exit(f"{lang}: MD5 mismatch after download")
    with zipfile.ZipFile(archive) as zipped:
        return json.loads(zipped.read("allCards.json"))


def download_images(urls: dict[int, str], folder: Path) -> None:
    folder.mkdir(parents=True, exist_ok=True)
    missing = {card_id: url for card_id, url in urls.items() if not (folder / f"{card_id}.jpg").exists()}

    def one(item: tuple[int, str]) -> None:
        card_id, url = item
        (folder / f"{card_id}.jpg").write_bytes(fetch(url))

    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as pool:
        for done, _ in enumerate(pool.map(one, missing.items()), 1):
            if done % 250 == 0:
                print(f"  images {done}/{len(missing)}")


def make_thumbnails(source: Path, target: Path, side: int, quality: float) -> None:
    """JPEG thumbnails -> HEIC, short side `side` px. Redone when the settings change."""
    stamp = target / f".settings-{side}-{quality}"
    if not stamp.exists():
        shutil.rmtree(target, ignore_errors=True)
    target.mkdir(parents=True, exist_ok=True)
    todo = [p for p in source.glob("*.jpg") if not (target / f"{p.stem}.heic").exists()]
    for done, jpg in enumerate(todo, 1):
        subprocess.run(
            ["sips", "--resampleWidth", str(side), "-s", "format", "heic", "-s", "formatOptions", str(int(quality * 100)),
             str(jpg), "--out", str(target / f"{jpg.stem}.heic")],
            check=True, capture_output=True,
        )
        if done % 500 == 0:
            print(f"  thumbnails {done}/{len(todo)}")
    stamp.touch()


def make_feature_prints(source: Path, target: Path) -> None:
    """Vision feature prints of each thumbnail's art window, revision 2, as raw float32 files."""
    target.mkdir(parents=True, exist_ok=True)
    x, y, w, h = ART_REGION
    subprocess.run(["swift", str(FEATURE_PRINTS), str(source), str(target), str(x), str(y), str(w), str(h)], check=True)


def half_floats(raw: bytes) -> bytes:
    """float32 -> float16: half the size, and distances between prints barely move."""
    count = len(raw) // 4
    return struct.pack(f"<{count}e", *struct.unpack(f"<{count}f", raw))


def deflate(text: str) -> bytes:
    """Raw DEFLATE (RFC 1951), what Foundation's `decompressed(using: .zlib)` reads."""
    packer = zlib.compressobj(9, zlib.DEFLATED, -15)
    return packer.compress(text.encode()) + packer.flush()


def mark_lookalikes(db: sqlite3.Connection) -> None:
    sale = db.execute("SELECT card_id, name, expansion, version, is_repeated FROM card_sale WHERE expansion IS NOT NULL").fetchall()
    names: dict[str, list[str]] = {}
    for _, name, expansion, _, _ in sale:
        names.setdefault(expansion, []).append(name)
    found = [card_id for card_id, name, expansion, version, is_repeated in sale
             if (name, version) in LOOKALIKE_VERSIONS or not is_repeated and has_lookalike(name, names[expansion])]
    db.executemany("UPDATE card_sale SET has_lookalike = 1 WHERE card_id = ?", [(card_id,) for card_id in found])
    print(f"cards with a lookalike: {len(found)}")


def build(args: argparse.Namespace) -> None:
    langs = languages()
    print("languages:", ", ".join(langs))
    data = {lang: load_language(lang) for lang in langs}
    generated = {lang: d["metadata"]["generatedOn"] for lang, d in data.items()}

    cards: dict[int, dict[str, dict]] = {}
    for lang, d in data.items():
        for card in d["cards"]:
            cards.setdefault(card["id"], {})[lang] = card

    # One image per card: the art is the same in every language, English first.
    preference = ["en"] + [lang for lang in langs if lang != "en"]
    thumbs = {card_id: next(by[lang] for lang in preference if lang in by)["images"]["thumbnail"] for card_id, by in cards.items()}
    print(f"cards: {len(cards)}, downloading missing thumbnails")
    download_images(thumbs, CACHE / "thumbs-jpg")
    print("encoding HEIC")
    make_thumbnails(CACHE / "thumbs-jpg", CACHE / "thumbs-heic", args.side, args.quality)
    print("feature prints")
    make_feature_prints(CACHE / "thumbs-jpg", CACHE / "prints")

    OUT.parent.mkdir(parents=True, exist_ok=True)
    tmp = OUT.with_suffix(".tmp")
    tmp.unlink(missing_ok=True)
    db = sqlite3.connect(tmp)
    db.executescript(
        """
        PRAGMA page_size = 4096;
        CREATE TABLE meta(key TEXT PRIMARY KEY, value TEXT NOT NULL);
        CREATE TABLE card(
            id INTEGER PRIMARY KEY, set_code TEXT NOT NULL, number INTEGER,
            rarity TEXT NOT NULL, color TEXT NOT NULL, type TEXT NOT NULL, cost INTEGER,
            artists TEXT NOT NULL, base_id INTEGER, enchanted_id INTEGER, thumb BLOB NOT NULL, print BLOB NOT NULL);
        CREATE INDEX card_set_number ON card(set_code, number);
        CREATE TABLE card_text(
            card_id INTEGER NOT NULL REFERENCES card(id), lang TEXT NOT NULL, line_key TEXT,
            name TEXT NOT NULL, version TEXT, full_name TEXT NOT NULL, full_text TEXT NOT NULL, flavor TEXT,
            full_identifier TEXT NOT NULL, raw_json BLOB NOT NULL, UNIQUE(card_id, lang));
        CREATE INDEX card_text_line ON card_text(line_key);
        CREATE VIRTUAL TABLE card_search USING fts5(
            card_id UNINDEXED, lang UNINDEXED, full_name, tokenize = 'unicode61 remove_diacritics 2');
        CREATE TABLE card_set(
            code TEXT NOT NULL, lang TEXT NOT NULL, name TEXT NOT NULL, number INTEGER,
            base_count INTEGER, PRIMARY KEY(code, lang)) WITHOUT ROWID;
        CREATE TABLE card_sale(
            card_id INTEGER PRIMARY KEY REFERENCES card(id), name TEXT NOT NULL, finishes TEXT NOT NULL,
            cardmarket_id INTEGER, cardmarket_url TEXT, expansion TEXT, version INTEGER,
            is_repeated INTEGER NOT NULL DEFAULT 0, has_lookalike INTEGER NOT NULL DEFAULT 0);
        """
    )
    meta = {
        "source": "LorcanaJSON (https://lorcanajson.org); images from Ravensburger's card image host",
        "languages": ",".join(langs),
        "generated_on": json.dumps(generated),
        "format_version": data["en"]["metadata"]["formatVersion"],
        "print_revision": "2",
        "art_region": ",".join(map(str, ART_REGION)),
    }
    db.executemany("INSERT INTO meta VALUES (?, ?)", meta.items())

    for lang, d in data.items():
        for code, info in d["sets"].items():
            db.execute("INSERT INTO card_set VALUES (?, ?, ?, ?, ?)",
                       (code, lang, info["name"], info.get("number"), info.get("cardCounts", {}).get("base")))

    keys: dict[str, set[int]] = {}
    missing_prints = []
    for card_id, by in sorted(cards.items()):
        base = next(by[lang] for lang in preference if lang in by)
        print_file = CACHE / "prints" / f"{card_id}.bin"
        if not print_file.exists():
            missing_prints.append(card_id)
            continue
        db.execute(
            "INSERT INTO card VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            (card_id, base["setCode"], base["number"], base["rarity"], base.get("color", ""), base["type"],
             base.get("cost"), base.get("artistsText", ""), base.get("baseId"), base.get("enchantedId"),
             (CACHE / "thumbs-heic" / f"{card_id}.heic").read_bytes(), half_floats(print_file.read_bytes())),
        )
        finishes, cardmarket_id, url, expansion, version = sale_row(base)
        db.execute("INSERT INTO card_sale VALUES (?, ?, ?, ?, ?, ?, ?, 0, 0)",
                   (card_id, base["fullName"], finishes, cardmarket_id, url, expansion, version))
        for lang, card in by.items():
            key = line_key(card["fullIdentifier"])
            if key:
                keys.setdefault(key, set()).add(card_id)
            db.execute(
                "INSERT INTO card_text VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                (card_id, lang, key, card["name"], card.get("version"), card["fullName"], card.get("fullText", ""),
                 card.get("flavorText"), card["fullIdentifier"], deflate(json.dumps(card, ensure_ascii=False, separators=(",", ":")))),
            )
            db.execute("INSERT INTO card_search VALUES (?, ?, ?)", (card_id, lang, card["fullName"]))

    if missing_prints:
        sys.exit(f"no feature print for {len(missing_prints)} cards, first {missing_prints[:5]}")
    # Shops find a card by name inside an expansion: these names alone are not enough.
    db.execute("""
        UPDATE card_sale SET is_repeated = 1 WHERE expansion IS NOT NULL AND (version IS NOT NULL OR (expansion, name) IN
            (SELECT expansion, name FROM card_sale GROUP BY expansion, name HAVING count(*) > 1))""")
    mark_lookalikes(db)
    db.commit()
    db.execute("INSERT INTO card_search(card_search) VALUES ('optimize')")
    db.commit()
    db.execute("VACUUM")
    db.close()
    tmp.replace(OUT)

    shared = {k: sorted(v) for k, v in keys.items() if len(v) > 1}
    print(f"line keys: {len(keys)} ({len(shared)} shared by more than one card: {shared})")
    report_size()
    if args.test_images:
        export_test_images(cards, preference, args.test_images)


def report_size() -> None:
    db = sqlite3.connect(f"file:{OUT}?mode=ro", uri=True)
    total = OUT.stat().st_size
    count, thumbs, prints = db.execute("SELECT count(*), sum(length(thumb)), sum(length(print)) FROM card").fetchone()
    text = db.execute("SELECT sum(length(raw_json)) + sum(length(full_text)) + sum(length(full_name)) FROM card_text").fetchone()[0]
    mb = lambda n: f"{n / 1_000_000:.1f} MB"
    print(f"{OUT.relative_to(ROOT)}: {mb(total)} — {count} cards, thumbnails {mb(thumbs)}, "
          f"feature prints {mb(prints)}, text {mb(text)}, rest {mb(total - thumbs - prints - text)}")


def export_test_images(cards: dict[int, dict[str, dict]], preference: list[str], count: int) -> None:
    """Official full-size renders (with the printed line) for the OCR tests. Git-ignored like the photos."""
    TEST_PHOTOS.mkdir(parents=True, exist_ok=True)
    # A spread of sets, languages, promos and locations, so the parser meets every form.
    picks: dict[int, str] = {}
    by_form: dict[str, tuple[int, str]] = {}
    for card_id, by in sorted(cards.items()):
        for lang in ("it", "en", "fr", "de"):
            if lang in by:
                form = re.sub(r"\d", "9", by[lang]["fullIdentifier"]) + by[lang]["type"]
                by_form.setdefault(form, (card_id, lang))
    for card_id, lang in list(by_form.values())[:count]:
        picks[card_id] = lang
    expected = {}
    for card_id, lang in picks.items():
        card = cards[card_id][lang]
        name = f"{card_id}-{lang}.jpg"
        if not (TEST_PHOTOS / name).exists():
            (TEST_PHOTOS / name).write_bytes(fetch(card["images"]["full"]))
        expected[name] = {"id": card_id, "lang": lang.upper(), "line": card["fullIdentifier"]}
    (TEST_PHOTOS / "expected.json").write_text(json.dumps(expected, indent=1, ensure_ascii=False))
    print(f"test images: {len(expected)} in {TEST_PHOTOS.relative_to(ROOT)}")


def self_check() -> None:
    assert line_key("1/204 • EN • 1") == "1/204|1"
    assert line_key("205/204 · IT · 5") == "205/204|5"
    assert line_key("1 TFC • EN • 4/P1") == "1TFC|4/P1"
    assert line_key("4a/204 • EN • 3") == "4A/204|3"
    assert line_key("12/31 • DE • Q1") == "12/31|Q1"
    assert line_key("EN • Q3") is None
    link = "https://www.cardmarket.com/en/Lorcana/Products/Singles/The-First-Chapter/"
    assert sale_row({"foilTypes": ["Magma"], "externalLinks": {"cardmarketId": 9, "cardmarketUrl": link + "Hades-V2?language=1"}}) \
        == ("foil", 9, link + "Hades-V2", "The-First-Chapter", 2)
    assert sale_row({"foilTypes": ["None", "Silver"]}) == ("normal,foil", None, None, None, None)
    assert sale_row({"foilTypes": ["None"]})[0] == "normal"
    assert has_lookalike("Lantern", ["Lantern", "Rose Lantern"]) and not has_lookalike("Rose Lantern", ["Lantern", "Rose Lantern"])
    donald, daisy = "Donald Duck - Daisy's Date", "Daisy Duck - Donald\u2019s Date"
    assert has_lookalike(donald, [daisy]) and has_lookalike(daisy, [donald])
    assert not has_lookalike("Ariel - On Human Legs", ["Ariel - On Human Legs", "Ariel - Spectacular Singer"])


if __name__ == "__main__":
    self_check()
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--side", type=int, default=300, help="thumbnail width in px (default 300)")
    parser.add_argument("--quality", type=float, default=0.35, help="HEIC quality 0-1 (default 0.35)")
    parser.add_argument("--test-images", type=int, default=0, help="also save N official full renders for the OCR tests")
    parser.add_argument("--size-only", action="store_true", help="only report the size of the existing catalog")
    args = parser.parse_args()
    if args.size_only:
        report_size()
    else:
        build(args)
