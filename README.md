# smart-tv-hack

**A Fire TV smart TV, minus the ads.** Debloat a Fire TV over ADB and give it a clean launcher with
seven tiles in a macOS-style dock: **PlayStation** (switches to HDMI 1), Netflix, YouTube, Prime Video,
Spotify, TiviMate and Downloader. Apps you install later get a tile in a grid below the dock; the
apps that came with the TV stay hidden.

Based on [itsmeterrylin/fire-tv-cleanup](https://github.com/itsmeterrylin/fire-tv-cleanup) (itself a
fork of [Gathin23/tv-vibehack](https://github.com/Gathin23/tv-vibehack)). This repo drops the Android
TV / Google TV support and keeps only the Fire TV path.

![Fire TV home screen with ads (top) and the launcher (bottom)](docs/firetv-home-before-after.jpg)

Everything is reversible: packages are disabled, never uninstalled, Amazon's own home screen is never
touched, and a restore script re-enables everything.

## Quick start

1. On the TV, open **Settings → Device & Software → About**, select the device name seven times,
   then go back to **Developer Options** and turn on **ADB debugging**. Keep the TV on and on the
   same Wi-Fi as your computer.
2. Set up the ADB client:
   `python3 -m venv tools/venv && tools/venv/bin/pip install -r tools/requirements.txt`
3. Put the TiviMate APK at `apks/tivimate.apk`. Install Downloader (by AFTVnews) from the Amazon
   Appstore on the TV.
4. Draw the dock icons (see [The launcher](#the-launcher)), then build and install:
   `TV_HOST=<tv ip> launcher/build-and-install.sh`. Accept the "Allow USB debugging?" prompt on the TV.
   The script sideloads every APK in `apks/` (TiviMate) and then installs the launcher.
5. Optional: disable Amazon's ad and telemetry packages with
   `TV_HOST=<tv ip> tools/disable.sh examples/hisense-fire-tv-AFTOLCBC82/debloat.txt`. That list is from
   another Fire TV smart TV, so read it first and comment out anything you want to keep.

Prefer to let an assistant do it? Paste [`PROMPT.md`](PROMPT.md) into Claude Code.

## What's in the repo

| Path | What it is |
|---|---|
| [`PROMPT.md`](PROMPT.md) | A prompt for a coding assistant that debloats the TV and installs the launcher. |
| [`launcher/`](launcher/) | The launcher. Edit `app/src/main/res/values/config.xml` for the tiles, then run `build-and-install.sh`. |
| [`tools/tv.py`](tools/tv.py) | Pure-Python ADB client (shell, batch, push, pull). Works where the stock `adb` is blocked. |
| [`tools/b64push.py`](tools/b64push.py) | Uploads larger files (APKs) as base64 chunks with an md5 check. |
| [`tools/disable.sh`](tools/disable.sh), [`tools/restore.sh`](tools/restore.sh) | Apply or undo a debloat list. |
| [`tools/make_dock_icons.py`](tools/make_dock_icons.py) | Draws the square dock icons locally. |
| [`examples/`](examples/) | Fire TV debloat lists. |
| `apks/` | APKs to sideload, such as `tivimate.apk`. Not in git: copy your own in. |

## The launcher

A small native home screen (`com.gathin.tvhome`):

- A full-screen photo that changes with the time of day: morning, afternoon, evening and night.
  The greeting changes with it ("Good evening, Alex").
- A dock of seven square icons. The focused icon grows and lifts, its neighbours grow a little, and a
  capsule label shows its name.
- **PlayStation** switches the TV to HDMI 1. If the TV labels its ports differently, set
  `hdmi_tile_input_id` in `config.xml` (list the inputs with `tools/tv.py 'dumpsys tv_input'`).
- Only the apps in `allowed_apps` get dock tiles. Apps that aren't installed are skipped. TiviMate comes
  from `apks/tivimate.apk`, which the install script sideloads; Downloader comes from the Appstore.
- Any app you install yourself (from the Appstore, an APK through Downloader, or `apks/`) gets a tile
  in the grid below the dock automatically: press Down to reach it. No need to edit `config.xml` or
  rebuild. To hide one, add its package to `hidden_apps`; to turn this off, set `show_installed_apps`
  to `false`. To move one into the dock, unpin a dock app first (hold OK), then pin the new one.
- Round buttons top right: **Inputs** (all HDMI ports and Live TV), **Wi-Fi** (signal bars, plus a
  warning when there is no internet) and **Settings**. Greeting, clock and date top left, set in
  [Open Sans](https://fonts.google.com/specimen/Open+Sans).
- Reorder dock tiles on the TV: hold OK or press Menu on a tile.
- A screensaver of the same photos with a slow zoom, a crossfade every 20 seconds and a clock.

Configure it in [`launcher/app/src/main/res/values/config.xml`](launcher/app/src/main/res/values/config.xml).
To put your name in the greeting, add `tvhome.userName=Alex` to `launcher/local.properties`.

The dock icons are trademarked logos, so they are not in the repo. Draw them locally before building:

```bash
python3 -m venv tools/iconvenv && tools/iconvenv/bin/pip install pillow cairosvg
tools/iconvenv/bin/python -I tools/make_dock_icons.py \
  launcher/app/src/main/res/drawable-nodpi launcher/app/src/main/res/font/open_sans.ttf
```

cairosvg needs the cairo library. Tiles without an icon (TiviMate, Downloader) show the app's own icon.

Building needs JDK 17 and the Android SDK (platform 34, build-tools 34.0.0). The build script
defaults to Homebrew paths on macOS; elsewhere set `JAVA_HOME` and `ANDROID_HOME` first. On Windows,
run the scripts from Git Bash.

## How it works on Fire TV

Fire OS is Android underneath, but it guards its home screen. The launcher was first tested on a
Hisense Fire TV Edition (Fire OS 8, Android 11, model AFTOLCBC82).

![Amazon screensaver (top) and the launcher's screensaver (bottom)](docs/firetv-screensaver-before-after.jpg)

- **Amazon's launcher stays.** Fire OS ignores the default-home setting, and Amazon's launcher also
  hosts Settings. Disabling it locks you out of Settings. The launcher's `HomeRedirectService`
  opens the launcher whenever Amazon's home screen comes up, so Amazon's screen shows for a moment
  before yours.
- **Settings keeps working.** Amazon's home screen also flashes up on the way into Settings, right
  after a window from Amazon's settings app. The redirect leaves that flash alone.
- **To turn the redirect off on the TV,** press Menu on the launcher's Settings button and choose
  **Use Amazon Home Screen**.
- **ADB turns off when the TV restarts.** Turn **ADB debugging** back on in Developer Options
  before you connect again.
- **Some packages are protected.** Fire OS refuses to disable the four packages listed in the
  example debloat list. Undo the rest with `tools/restore.sh` and the same list.

## Talking to the TV by hand

```bash
export TV_HOST=192.168.1.50                                   # your TV's IP
tools/venv/bin/python -I tools/tv.py --probe                 # model, Android version, firmware
tools/venv/bin/python -I tools/tv.py 'pm list packages'      # one command
printf 'cmd1\ncmd2\n' | tools/venv/bin/python -I tools/tv.py --batch
tools/disable.sh examples/hisense-fire-tv-AFTOLCBC82/debloat.txt   # apply a list
tools/restore.sh examples/hisense-fire-tv-AFTOLCBC82/debloat.txt   # undo it
```

### Gotchas

- **macOS: `adb connect` says "No route to host"** while the port is clearly open. Recent macOS
  treats the `adb` binary as its own app under Local Network privacy and silently blocks it.
  `tools/tv.py` avoids the binary entirely.
- **Chained `pm` commands** (`pm disable a; pm disable b`) may silently stop after the first. Run
  one per shell call; `--batch` does this.
- **Large pushes hang** through the Python client. Use `tools/b64push.py` for APKs.

## Licence

MIT, see [`LICENSE`](LICENSE). The Outfit and Open Sans typefaces are under the SIL Open Font
License, see `launcher/FONT-LICENSE-OFL.txt`. Photo credits are in [`CREDITS.md`](CREDITS.md).
