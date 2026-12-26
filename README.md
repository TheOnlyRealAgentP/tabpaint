# TabPaint: Krita on Android tablets (unofficial build)

The desktop painting program Krita as an Android app, with controls placed for a hand and a pen.
Not made, endorsed or supported by the Krita Foundation or KDE. Krita itself: https://krita.org

Krita already has an Android version of its own. This one is built from the same source (5.3.5.1) and changes how it
works on a tablet. Krita's source is not copied into this repository: `scripts/fetch.sh` downloads it at the exact commit
in [versions.env](versions.env), and everything changed is in [patches/](patches).

![A painting with seven layers](docs/images/painting.jpg)

*On a Galaxy Tab S11 Ultra. All pictures are real screenshots.*

## What is different from Krita

| | |
|---|---|
| A bar at the edge of the picture | Brush size and opacity as tall sliders, eraser, undo, redo, hide the panels. It moves to either side |
| Fingers | Bigger menus, check boxes, scroll bars, splitters and tool buttons. Dialogs have a title bar and a close button |
| S Pen and other pens | The first stroke is no longer cut off when the pen lands without hovering first; less delay |
| Share | Pictures come in from a gallery and go out to any app |
| 120 Hz screens, Samsung DeX, resizable windows | Built in. Used on a Galaxy Tab S11 Ultra at 120 Hz; resizing is tested on an emulator; DeX is not tested yet |
| Crashes | Three fixed that random touches found |
| Left out | Krita's donation and shop pages, which belong to Krita |

Like Krita's own Android version, it has no Python scripts, G'MIC filters, or import of PDF and camera raw files yet.

![A tap with one finger opens brushes and colors](docs/images/palette.jpg)

## Install it

Download the APK from the Releases page on the tablet and tap it. It needs a 64-bit ARM tablet with Android 7 or later.

## Build it

```bash
scripts/fetch.sh             # Krita's source and KDE's prebuilt Android libraries, about 3 GB
scripts/build.sh configure
scripts/build.sh build
scripts/build.sh app         # APK, and the bundle for Google Play
```

`build.sh` says at its top which tools it needs. [How it works](docs/how-it-works.md) explains the parts with their code.

## Credits and license

Krita is made by the [Krita community](https://krita.org) and KDE, who also made the Android port, its Qt and its
libraries. The changes for tablets are by Harrison Stewart.

GPL-3.0-or-later, as Krita is as a whole. "Krita" is a trademark of the Krita Foundation.
