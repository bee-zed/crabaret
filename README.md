<p align="center"><img src="images/logo.svg" width="96" alt=""></p>
<h1 align="center">Crabaret</h1>
<p align="center">A modern media server for your films and series, based on Jellyfin.<br>For Windows, Linux, Docker and Android, where it is an app like any other.</p>
<p align="center"><a href="https://github.com/bee-zed/crabaret/releases/latest"><b>Download</b></a> · <a href="#quick-start">Quick start</a> · <a href="docs/index.md">Documentation</a> · <a href="docs/compare.md">Crabaret and Jellyfin</a></p>

![The home screen of the web app, with a large picture of a film and a row of favourites](images/home-desktop.webp)

Crabaret runs on a Windows or Linux computer, in a container, or as an app on an Android phone, also one you no longer use. The server is small (a download of 15 to 16 MB) and has a new interface. You watch in a browser, in the Crabaret app for Android, or in many apps made for [Jellyfin](https://jellyfin.org). There is no account with a company, and no tracking.

> **This is an early version.** It works, but few people have used it. Keep a copy of anything you would miss, and use it at home only: there is no HTTPS yet.

## Quick start

All files are on the [releases page](https://github.com/bee-zed/crabaret/releases/latest).

### 1. Install the server

**On an Android phone** (Android 8 or newer). It converts films with the phone's video chip.
1. Open `crabaret-server-<version>-arm64.apk` on the phone. Older 32-bit phones need `arm32`. Android asks whether this source may install apps.
2. Press **Start**, let the app read your files, create your user, and choose the folder with your films.

[Full guide for phones](docs/install-phone.md)

If the phone should run other services too: [run Crabaret inside HomeDroid](docs/install-homedroid.md).

**On Windows 10 or 11.** Open the file that ends in `windows-x64-setup.exe`, or unpack the `windows-x64.zip` and start **Crabaret Server**. Your browser opens; create your user there. Windows warns about an unknown publisher, because the files are not signed: choose "More info", then "Run anyway".

[Full guide for computers](docs/install-computer.md)

**On Linux** (Intel, AMD or 64-bit ARM). Take the AppImage, make it executable and start it. There are also `.deb`, `.rpm` and `.tar.gz` files, and a service for computers without a screen.

[Full guide for computers](docs/install-computer.md)

**With Docker or Podman.**

There is a ready image for 64-bit Intel, AMD and ARM, `ghcr.io/bee-zed/crabaret:0.7.1`:

```
docker volume create crabaret-data
docker run --rm -i -v crabaret-data:/data ghcr.io/bee-zed/crabaret:0.7.1 --add-user anna
docker run -d --name crabaret --network host -v crabaret-data:/data -v /path/to/your/films:/media:ro --restart unless-stopped ghcr.io/bee-zed/crabaret:0.7.1
```

The second line makes your user: type a password and press Enter. It is not hidden while you type.

[Full guide for containers](docs/install-docker.md)

### 2. Add your films

Open **Settings, Libraries, Add a folder**. One folder for each film or series works best:

```
Films/Big Buck Bunny (2008)/Big Buck Bunny (2008).mkv
Series/Example Show (2019)/Season 01/Example Show S01E01.mkv
```

For posters and descriptions, enter your own free key from [The Movie Database](https://www.themoviedb.org/settings/api) on the same page. [More about folders](docs/folders.md)

### 3. Watch

- **In a browser:** open the address that the server shows, such as `http://192.168.1.20:16192`, on any device in the same network.
- **On an Android phone:** install `crabaret-<version>.apk`. It finds the server by itself.
- **In another app:** [apps that work](docs/apps.md)

If something does not work, start with [Troubleshooting](docs/troubleshooting.md).

## What it looks like

| | |
| --- | --- |
| ![The page of a film](images/film-page.webp) | ![A library with posters](images/library.webp) |
| ![The player](images/player.webp) | ![Settings, with folders and the key for posters](images/settings.webp) |

<p><img src="images/server-app.webp" width="260" alt="The server app on a phone: running, with its address, battery and heat"> <img src="images/phone-home.webp" width="260" alt="The web app on a phone"></p>

The films are open films by the Blender Foundation. [Credits](docs/credits.md)

## What it can do

- Films and series with posters, search, favourites, resume and next episode
- From 0.6.0, libraries of home videos and music videos, and of films and series mixed. [Kinds of library](docs/kinds.md)
- MP4, MKV and other files as they are, and films in pieces (DASH and HLS)
- Subtitles in files of their own and inside MKV and MP4
- Converting while you watch, up to 720p for one viewer, with the video chip of the phone that runs the server
- On a computer or in a container, [converting with FFmpeg](docs/converter.md): Dolby and DTS sound, and H.264 and HEVC pictures to 720p or smaller. The processor does the work, so converting pictures is heavy
- Users, folders for each person, and sign-up with approval
- A phone that pauses when it gets too hot or its battery is nearly empty

**Not there yet:** music, live TV, collections, playlists, casting, HTTPS, converting with the video chip of a computer, apps for TVs and iPhones. If you need those, [Jellyfin](https://jellyfin.org) is the better choice. [The full comparison](docs/compare.md) has every number we measured.

## The parts

This repository has the releases, the documentation and the reports of faults. The code is in three others, linked here as submodules:

| Folder | Repository | What |
| --- | --- | --- |
| `server` | [crabaret-server](https://github.com/bee-zed/crabaret-server) | The server (Rust), the Crabaret Server app, and the packages for computers |
| `android` | [crabaret-android](https://github.com/bee-zed/crabaret-android) | The app for watching (Kotlin) |
| `web` | [crabaret-web](https://github.com/bee-zed/crabaret-web) | The web app, a changed version of Jellyfin Web |

```
git clone --recurse-submodules --shallow-submodules https://github.com/bee-zed/crabaret.git
```

[Building from source](docs/building.md) · [How to help](CONTRIBUTING.md) · [Report a fault](https://github.com/bee-zed/crabaret/issues)

## Licence

GNU General Public License, version 2 or (at your option) any later version. The finished programs contain parts under the Apache License 2.0 and are shared under version 3. Each app lists its parts and their licences under About.

Crabaret builds on the work of the Jellyfin contributors: the web app is a changed version of theirs, and the server follows Jellyfin's API. It is a separate project, not made or endorsed by the Jellyfin team. It uses the TMDB API but is not endorsed or certified by TMDB.
