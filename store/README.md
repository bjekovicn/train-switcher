# Store graphics

- `icon-512.png`: Google Play app icon (512x512, no transparency; Play rounds the corners).
- `feature-graphic.png`: Google Play feature graphic (1024x500).

Both, and the Android launcher icons in `android/app/src/main/res/mipmap-*` (without the title, which is unreadable at
that size), are cut from the same picture.

## Store listing

The texts (`listing/`, 22 languages; the game itself has 13, and a listing in another language says so), screenshots (`screenshots/`), YouTube video link (`video.txt`) and first release notes (`release-notes.txt`) are
sent to Play by the workflow **Play Store Listing** (`tool/play_listing.py`). `check` only lets Google validate them;
`publish` sends them for review and, with a version code, releases that build on open testing. The service account needs
the Play Console permission "Manage store presence".
