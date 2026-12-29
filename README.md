<div align="center">

<img src="docs/icono.png" width="128" alt="Baltra Notch icon">

# Baltra Notch

**Your notch, now an island.**

A free, open-source Dynamic Island for your MacBook notch: music, calendar, timer and files, one mouse move away.

**English** · [Español](README.es.md)

![Baltra Notch in action](docs/imagenes/en/demo.gif)

</div>

## Features

- **Music from any app or web page**, including YouTube Music in your browser: artwork, seek bar and playback controls.
- **Calendar** with a heads-up 10 minutes before each event and when it starts.
- **Timer** with pause and sound.
- **File tray:** drop files on the notch and drag them into another app later. It never moves or deletes them.
- **Time, date and battery** at a glance.
- **Private:** no internet connection, no accounts, no tracking.

| Music | Calendar |
|---|---|
| ![Music](docs/imagenes/en/musica.png) | ![Calendar](docs/imagenes/en/calendario.png) |

Images use sample data. The app speaks English and Spanish, following your Mac's language.

## Requirements

A MacBook with a notch and an Apple chip (MacBook Pro 14"/16" 2021 or later, MacBook Air M2 or later), running **macOS 15 or later**. Tested so far on a MacBook Pro with macOS 27.

Not compatible with Macs without a notch, Intel Macs, Windows or Linux.

## Install

1. Download the `.dmg` from [Releases](../../releases/latest).
2. Open it and drag **Baltra Notch** into **Applications**.
3. Open the app. The first time, macOS will block it because it is not notarized by Apple. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.

Move your mouse to the notch, or press `⌃⌥I`. Options and Quit are under the three dots. macOS asks for calendar access only if you want to see your events.

## Build from source

You only need Apple's Command Line Tools (`xcode-select --install`), not Xcode.

```bash
./scripts/compilar.sh --instalar   # test, build and install
./scripts/probar.sh                # tests only
./scripts/empaquetar.sh            # create the .dmg
```

Code, comments and commits are in Spanish. Layout: `Fuentes/App` (startup and control), `Fuentes/Modelos` (data), `Fuentes/Servicios` (macOS integration), `Fuentes/Vistas` (one screen per file), `Pruebas` (tests).

### Good to know

- Music uses **MediaRemote**, a private macOS interface reached through `osascript`. A future macOS update could break it; the rest of the app would keep working. It also rules out the Mac App Store.
- The app is ad-hoc signed, so macOS may ask for calendar access again after an update.

## License

[GPL-3.0](LICENSE) © 2026 ReynaldoBP

Baltra Notch is an independent project, not affiliated with Apple. *Dynamic Island* and *MacBook* are trademarks of Apple Inc.
