"""Puts the store texts and pictures from store/ on Google Play and, when asked, releases a version code that is
already on Play on open testing or production. Everything goes into one Play edit, so either all of it arrives or nothing does.

Usage: python3 tool/play_listing.py --package com.nb.trainswitcher [--open-testing 54] [--production 54] [--publish]
       python3 tool/play_listing.py --package com.nb.trainswitcher --status
--status only prints which build is on which track.
Without --publish Google only validates the edit, then it is deleted: nothing changes on Play.
--publish commits it, and Google takes the changes into review on its own.
The service account key (JSON) is read from the file in PLAY_SERVICE_ACCOUNT_JSON. It needs the Play Console
permission "Manage store presence", "Release apps to testing tracks" for --open-testing and "Release to production" for --production.

store/listing/<locale>.txt     TITLE, SHORT and LONG, each on its own line above its text
store/video.txt                the default language's YouTube link (public or unlisted, no ads)
store/screenshots/*.png        the default language's phone and tablet screenshots, in file name order
store/feature-graphic.png      1024 x 500, store/icon-512.png 512 x 512
store/release-notes.txt        <locale>text</locale>, only for --open-testing and --production
"""
import argparse
import glob
import json
import os
import re
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "guidelines", "tool"))
from play_upload import API, UPLOAD, access_token, call  # noqa: E402

DEFAULT_LANGUAGE = "en-US"
SCREENSHOT_TYPES = ["phoneScreenshots", "sevenInchScreenshots", "tenInchScreenshots"]
LIMITS = {"title": 30, "shortDescription": 80, "fullDescription": 4000}


def read_listings(directory):
    listings = {}
    for path in sorted(glob.glob(os.path.join(directory, "*.txt"))):
        with open(path, encoding="utf-8") as file:
            match = re.fullmatch(r"TITLE\n(.+?)\nSHORT\n(.+?)\nLONG\n(.+)", file.read().strip(), re.S)
        if not match:
            sys.exit(f"::error::{path}: expected TITLE, SHORT and LONG")
        listing = dict(zip(LIMITS, (text.strip() for text in match.groups())))
        for field, limit in LIMITS.items():
            if len(listing[field]) > limit:
                sys.exit(f"::error::{path}: {field} has {len(listing[field])} characters, the limit is {limit}")
        listings[os.path.basename(path)[: -len(".txt")]] = listing
    if DEFAULT_LANGUAGE not in listings:
        sys.exit(f"::error::{directory} has no {DEFAULT_LANGUAGE}.txt")
    return listings


def read_video(path):
    with open(path, encoding="utf-8") as file:
        video = file.read().strip()
    if not re.fullmatch(r"https://www\.youtube\.com/watch\?v=[\w-]{11}", video):
        sys.exit(f"::error::{path}: expected https://www.youtube.com/watch?v=<id>, got '{video}'")
    return video


def read_release_notes(path):
    with open(path, encoding="utf-8") as file:
        notes = [
            {"language": language, "text": text.strip()}
            for language, text in re.findall(r"<([\w-]+)>\n(.*?)\n</\1>", file.read(), re.S)
        ]
    for note in notes:
        if len(note["text"]) > 500:
            sys.exit(f"::error::{path}: {note['language']} is longer than 500 characters")
    return notes


def print_tracks(app, token):
    """Only reads. The edit it needs for that is deleted, never committed."""
    edit = call("POST", app, b"{}", token=token)["id"]
    try:
        for track in call("GET", f"{app}/{edit}/tracks", token=token).get("tracks", []):
            print(f"Track {track['track']}:")
            for release in track.get("releases", []):
                share = f", share {release['userFraction']}" if "userFraction" in release else ""
                codes = ", ".join(release.get("versionCodes", [])) or "none"
                print(f"  {release.get('name')}: version codes {codes}, {release.get('status')}{share}")
        for track in ("beta", "production"):
            available = call("GET", f"{app}/{edit}/countryAvailability/{track}", token=token)
            rest = ", and the rest of the world" if available.get("restOfWorld") else ""
            print(f"Countries on {track}: {len(available.get('countries', []))}{rest}")
    finally:
        call("DELETE", f"{app}/{edit}", token=token)
    print("Status only: nothing changed on Play")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--package", required=True)
    parser.add_argument("--store", default="store")
    parser.add_argument("--open-testing", default="", help="version code to release on open testing")
    parser.add_argument("--production", default="", help="version code to release on production, to everyone")
    parser.add_argument("--publish", action="store_true")
    parser.add_argument("--status", action="store_true", help="only print the tracks")
    args = parser.parse_args()

    app = f"{API}/{args.package}/edits"
    if args.status:
        with open(os.environ["PLAY_SERVICE_ACCOUNT_JSON"], encoding="utf-8") as file:
            print_tracks(app, access_token(json.load(file)))
        return

    listings = read_listings(os.path.join(args.store, "listing"))
    # Without its own video a language shows the default language's one.
    listings[DEFAULT_LANGUAGE]["video"] = read_video(os.path.join(args.store, "video.txt"))
    screenshots = sorted(glob.glob(os.path.join(args.store, "screenshots", "*.png")))
    if not 2 <= len(screenshots) <= 8:
        sys.exit(f"::error::Play takes 2 to 8 screenshots, found {len(screenshots)}")
    notes = read_release_notes(os.path.join(args.store, "release-notes.txt")) if args.open_testing or args.production else []

    with open(os.environ["PLAY_SERVICE_ACCOUNT_JSON"], encoding="utf-8") as file:
        token = access_token(json.load(file))
    edit = call("POST", app, b"{}", token=token)["id"]

    language = call("GET", f"{app}/{edit}/details", token=token).get("defaultLanguage")
    if language != DEFAULT_LANGUAGE:
        sys.exit(f"::error::The default language on Play is {language}, not {DEFAULT_LANGUAGE}")
    live = {item["language"]: item for item in call("GET", f"{app}/{edit}/listings", token=token).get("listings", [])}
    print(f"Languages on Play: {', '.join(sorted(live))}")
    for extra in sorted(set(live) - set(listings)):
        print(f"::warning::{extra} is on Play but not in {args.store}/listing; it stays as it is")

    for language, listing in listings.items():
        changed = [field for field in listing if live.get(language, {}).get(field, "").strip() != listing[field]]
        print(f"{language}: {'changes ' + ', '.join(changed) if changed else 'same as on Play'}")
        if changed:
            # PATCH keeps what is not named here; a new language has nothing to patch.
            method = "PATCH" if language in live else "PUT"
            body = json.dumps({"language": language, **listing}).encode()
            call(method, f"{app}/{edit}/listings/{language}", body, token=token)

    def replace_images(language, image_type, paths):
        call("DELETE", f"{app}/{edit}/listings/{language}/{image_type}", token=token)
        for path in paths:
            with open(path, "rb") as file:
                url = f"{UPLOAD}/{args.package}/edits/{edit}/listings/{language}/{image_type}?uploadType=media"
                call("POST", url, file.read(), "image/png", token, timeout=300)
        print(f"{language} {image_type}: {len(paths)}")

    for image_type in SCREENSHOT_TYPES:
        replace_images(DEFAULT_LANGUAGE, image_type, screenshots)
        # Without its own pictures a language shows the default language's ones.
        for language in listings:
            if language != DEFAULT_LANGUAGE and language in live:
                replace_images(language, image_type, [])
    replace_images(DEFAULT_LANGUAGE, "featureGraphic", [os.path.join(args.store, "feature-graphic.png")])
    replace_images(DEFAULT_LANGUAGE, "icon", [os.path.join(args.store, "icon-512.png")])

    for track, name, code in (("beta", "Open testing", args.open_testing), ("production", "Production", args.production)):
        if code:
            release = {"versionCodes": [code], "status": "completed", "releaseNotes": notes}
            body = json.dumps({"track": track, "releases": [release]}).encode()
            call("PUT", f"{app}/{edit}/tracks/{track}", body, token=token)
            print(f"{name}: version code {code}")

    call("POST", f"{app}/{edit}:validate", b"", token=token)
    print("Google accepts the edit")
    if args.publish:
        call("POST", f"{app}/{edit}:commit", b"", token=token)
        print("Committed: Google reviews the changes now")
    else:
        call("DELETE", f"{app}/{edit}", token=token)
        print("Check only: nothing changed on Play")


if __name__ == "__main__":
    main()
