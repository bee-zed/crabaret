# Building from source

[All pages](index.md)

| Repository | What | Licence |
| --- | --- | --- |
| [crabaret](https://github.com/bee-zed/crabaret) | The releases, the documentation and links to the parts. Report faults here | GNU GPL, version 2 or later |
| [crabaret-server](https://github.com/bee-zed/crabaret-server) | The server and Crabaret Server, the phone app | GNU GPL, version 2 or later |
| [crabaret-web](https://github.com/bee-zed/crabaret-web) | The web app, a changed version of Jellyfin Web | GNU GPL, version 2 or later |
| [crabaret-android](https://github.com/bee-zed/crabaret-android) | Crabaret for Android, the app for watching | GNU GPL, version 2 or later |

Put the repositories beside each other in one folder.

## The server, for your computer

Needs [Rust](https://rustup.rs) and a C compiler.

```
cd crabaret-server
cargo test
cargo build --release
```

The program is `target/release/media-server`.

## The web app

Needs Node.js. The version is in `package.json`.

```
cd crabaret-web
npm ci
npm run build:production
```

The result is in `dist`. Use the branch `feat/modern-ui-rebuild`.

## The converter's FFmpeg

The small FFmpeg of the [converter](converter.md) is built by scripts in this repository. See [The small FFmpeg](../scripts/ffmpeg/README.md). You do not need it to build the server.

## The container image

See [Install with Docker](install-docker.md).

## Crabaret Server, the phone app

Needs Rust with the targets `aarch64-linux-android` and `armv7-linux-androideabi`, the Android SDK (platform 36), NDK 28, JDK 21 and Gradle 8.14.

```
cd crabaret-server
scripts/build-android-server.sh
scripts/pack-web.sh ../crabaret-web/dist
scripts/build-apk.sh
```

The files are in `android/app/build/outputs/apk/release`. Without a signing key of your own the app is not signed, and Android does not install it. Your own build cannot update one that was signed with another key.

## Crabaret for Android, the app for watching

Needs JDK 21, the Android SDK (platform 36) and Gradle 8.14.

```
cd crabaret-android
ONLINE=1 ./build.sh
```
