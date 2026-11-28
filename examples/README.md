# Examples

One folder per TV model, each with a `debloat.txt` listing the packages that are safe to disable
on that firmware, grouped and commented. These are starting points: comment out anything you use.

| Folder | TV | OS | Notes |
|---|---|---|---|
| `hisense-fire-tv-AFTOLCBC82/` | Hisense Fire TV Edition (AFTOLCBC82, ginza) | Fire OS 8 / Android 11 | Closest match for a Fire TV smart TV: ads, ad ID, telemetry |
| `amazon-fire-tv-stick-4k-2ndgen-AFTKM/` | Amazon Fire TV Stick 4K 2nd gen (AFTKM, karat) | Fire OS 8 / Android 11 | Ad ID, sponsored screensaver, shopping, miniTV, telemetry |

To add your TV, see [CONTRIBUTING.md](../CONTRIBUTING.md). The quickest way to get a list is to
run the prompt in [PROMPT.md](../PROMPT.md) and copy the packages your assistant disabled.
