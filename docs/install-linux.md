# Linux by hand

[All pages](index.md)

Most people want the [finished packages](install-computer.md) instead of this page.

The server is one program without other parts to install. Together with the web app it makes a complete server.

Files are sent as they are where the player knows them. Otherwise the [converter](converter.md) converts them while you watch: the sound only where that is enough, so that browsers can play Dolby and DTS films, or the picture too, to 720p or smaller. Converting a picture is heavy work for the processor. The packages bring the converter (FFmpeg 8.1.4 with x264, under the GPL, version 2 or later, about 3 MB of the download), and nothing needs to be installed. From 0.5.4 to 0.6.2 an administrator adds it in Settings, and there it converts only the sound. See [Formats and conversion](formats.md).

The program is in the `.tar.gz` file on the [releases page](https://github.com/bee-zed/crabaret/releases/latest).

## Try it from the source code

If you have the source code and [Rust](https://rustup.rs), one script builds the server, asks for a username and a password, and starts it:

```
cd crabaret-server
scripts/run-on-computer.sh ~/Videos
```

Then open `http://localhost:8090`. Stop it with Ctrl+C. The web app must have been built once, see [Building from source](building.md).

## Install the program

You need two things: the program `media-server`, and a folder with the web app. Build them ([Building from source](building.md)), or take both out of the [container image](install-docker.md), where the program needs no other files:

```
podman create --name copy ghcr.io/bee-zed/crabaret:0.7.1
podman cp copy:/usr/local/bin/media-server .
podman cp copy:/usr/share/crabaret/web .
podman rm copy
```

Put them here:

```
sudo install -Dm755 media-server /usr/local/bin/media-server
sudo mkdir -p /usr/local/share/crabaret
sudo cp -r web /usr/local/share/crabaret/web
```

Create the first user. Type the password and press Enter. It is not hidden while you type.

```
mkdir -p ~/.local/share/crabaret
media-server --data ~/.local/share/crabaret --add-user anna
```

Start the server and open `http://localhost:16192`:

```
media-server --data ~/.local/share/crabaret --web /usr/local/share/crabaret/web
```

Sign in, open Settings, then Libraries, and add your folders.

## Start it with the computer

With systemd, save this as `~/.config/systemd/user/crabaret.service`:

```
# For one person's own systemd: ~/.config/systemd/user/crabaret.service
[Unit]
Description=Crabaret media server

[Service]
ExecStart=/usr/local/bin/media-server --data %h/.local/share/crabaret --web /usr/local/share/crabaret/web
Restart=on-failure
RestartSec=5
NoNewPrivileges=yes

[Install]
WantedBy=default.target
```

Then:

```
systemctl --user daemon-reload
systemctl --user enable --now crabaret
loginctl enable-linger
```

The last line lets it run when you are not signed in. Look at its messages with `journalctl --user -u crabaret`.

A new port in Settings needs a restart: `systemctl --user restart crabaret`.

This was tested on Fedora 44: the service starts, answers, stops cleanly, and starts again after a crash. Starting with the computer was not tested, and neither were other systems.

## All options

| Option | Meaning |
| --- | --- |
| `--data <folder>` | Where users, progress and settings are kept. Required |
| `--web <folder>` | The web app. Without it only other apps can connect |
| `--port <number>` | Used instead of the port in Settings |
| `--config <file>` | Another settings file. Normally `config.json` in the data folder |
| `--add-user <username>` | Adds a user, reads the password from standard input, and ends |
| `--allow-set-up` | Lets the first user be created in the web app, while there is no administrator |
| `--version` | Prints the version |

To let people choose folders only inside certain places, set `MODULE_ROOTS` to those places, one per line. Without it an administrator can choose any folder that the program can read.

## Your data and backups

Everything is in the data folder: `server.db` with users and progress, `config.json` with the settings, `pictures` with downloaded posters, and `addons` with a converter if you downloaded one. There is no backup button yet. Stop the server and copy the folder.
