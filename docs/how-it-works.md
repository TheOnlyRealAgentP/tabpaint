# How it works

Krita is a C++ program made with Qt. This repository takes its source at one commit, puts the tablet changes on it, and
builds it the way KDE's own servers build the Android version.

```
 krita source ──► patches/krita ──► scripts/build.sh ──► libkrita and its libraries ──► the app
 KDE's prebuilt Qt and libraries ──► patches/qt ───────────┘
```

| Patch | What |
|---|---|
| `0001` tablet build | The bar on the canvas, own name and icons, Android start screen, pen and finger fixes |
| `0002` sharing, speed | Pictures from and to other apps, less pen delay, 120 Hz, DeX |
| `0003` crashes | Three crashes, and files that other apps open by path |
| `0004` fingers | Sizes of menus, check boxes, scroll bars and the toolbox |
| `qt` | The title bar of dialogs, and keeping them on the screen |

## 1. The first stroke of a pen

Every pen, eraser and mouse has its own active tool in Krita. The change of tool happened with the first movement, which
ended the stroke that had just begun. A pen that hovers first hides this; a quick tap doesn't. Now the change comes first:

```cpp
// libs/ui/input/kis_input_manager.cpp
KoToolManager::instance()->switchInputDeviceRequested(
    KoInputDevice(KoInputDevice::convertDeviceType(tabletEvent),
                  KoInputDevice::convertPointerType(tabletEvent),
                  tabletEvent->uniqueId()));
```

## 2. Less delay

Android collects pen points and hands them over once per frame. Asking for them as they come saves up to a frame:

```java
// packaging/android/apk/src/org/krita/android/MainActivity.java
getWindow().getDecorView().requestUnbufferedDispatch(event);
```

The app also asks for the fastest mode the screen has at its resolution, which is 120 Hz on most drawing tablets.

## 3. Sizes for fingers

`KisTouchStyle` sits between the program and Qt's drawing style and only makes things larger:

```cpp
// libs/widgetutils/KisTouchStyle.cpp
case PM_ScrollBarExtent:
    return qMax(normal, 20);
```

## 4. Dialogs

Qt for Android gave dialogs a border without a close button, and part of a large dialog could end up off the screen.
The patched plug-in draws a title bar in the program's colors and moves or shrinks a dialog that doesn't fit:

```cpp
// src/plugins/platforms/android/qandroidplatformwindowmanager.cpp
geom.setSize(geom.size().boundedTo(room.size()).expandedTo(minimum));
```

## 5. Tests

`tests/torture.sh PACKAGE ACTIVITY` does to the app what a tablet does: turning, other window sizes, fonts and languages,
little memory, screen off, and thousands of random touches. It reports every crash and freeze.

```bash
SERIAL=emulator-5554 tests/torture.sh io.github.theonlyrealagentp.tabpaint org.krita.android.MainActivity
```
