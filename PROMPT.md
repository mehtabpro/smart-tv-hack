# The prompt

Paste this into Claude Code (or another coding assistant with shell access) on a computer that is
on the same Wi-Fi as the Fire TV, from inside a clone of this repo so it can reuse `tools/` and
`launcher/`.

Before you start, on the TV: Settings → Device & Software → About → select the device name 7 times,
then go back → Developer Options → turn on ADB debugging. Keep the TV on.

---

I want to debloat my Fire TV smart TV and install the launcher in this repo. My TV model is:
<MODEL NAME HERE>. Work on the real device, step by step, and verify everything you do with
screenshots pulled from the TV. Ask me before anything that depends on my preferences.

Connect
- Find the TV on my network (hostname, ARP table, or ask me for the IP) and connect over ADB on port 5555
  with `tools/tv.py`. Run `tools/tv.py --probe` and confirm the manufacturer is Amazon.
- Tell me when the "Allow USB debugging?" prompt will appear on the TV so I can accept it.

Back up first
- Save the full package list, disabled-package list, getprop output and all settings to `backup/`
  before changing anything.

Debloat
- List installed packages and sort them into: Amazon ads and sponsored content, Amazon telemetry,
  shopping and promo apps, background services I probably don't need, preloaded apps, and streaming apps.
  Start from `examples/hisense-fire-tv-AFTOLCBC82/debloat.txt` and check each entry exists on my TV.
- Never disable Amazon's launcher (`com.amazon.tv.launcher`) or its settings app: Fire OS needs them.
- Disable with `tools/disable.sh`, never uninstall. Some packages are protected and refuse; skip those.
- Before touching Alexa, screen mirroring, the update service or any streaming app, ask me with a
  checklist question and disable only what I don't tick. Keep Netflix, YouTube, Prime Video, Spotify,
  TiviMate and Downloader (com.esaba.downloader). TiviMate is sideloaded from `apks/tivimate.apk` by
  the install script. If Downloader isn't installed, tell me to install it from the Amazon Appstore.
- Save the final list as `examples/<brand>-<model>/debloat.txt`.

Launcher
- Check the package names in `launcher/app/src/main/res/values/config.xml` against the TV and fix any
  that differ. Check that `dumpsys tv_input` shows an HDMI 1 port; if its label isn't "HDMI 1", set
  `hdmi_tile_input_id`.
- Draw the dock icons with `tools/make_dock_icons.py`, then run `launcher/build-and-install.sh`.
- Press Home, take a screenshot and check the seven tiles, then open each one (including PlayStation,
  which should switch to HDMI 1) and press Home again to come back.

---

Expect a checklist question or two. Everything is reversible with `tools/restore.sh`.
