# Install with Docker or Podman

[All pages](index.md)

The image is at `ghcr.io/bee-zed/crabaret:0.7.0`. It is for 64-bit computers, Intel and AMD (amd64) and ARM (arm64). The name ending in `:latest` gives the newest version.

## What a container can and cannot do

| | |
| --- | --- |
| Play files as they are | Yes |
| Play DASH and HLS films | Yes |
| Subtitles from files and from inside MKV and MP4 | Yes |
| Posters and descriptions, with your own key | Yes |
| Convert the sound of films | Yes: the image brings FFmpeg, see [the converter](converter.md). From 0.5.4 to 0.6.2 an administrator adds it |
| Convert the picture of films | Yes, on the processor, to 720p or smaller, from H.264 and HEVC. It is heavy work. Giving the container a graphics card changes nothing. Older images do not do it |
| Be found by apps on their own | Only with the host's network, see below |

If a player cannot play a film, it says which kind of video or sound is the problem.

The image brings the converter (FFmpeg 8.1.4 with x264, under the GPL, version 2 or later, about 3 MB of the download): nothing needs to be installed, and a newer FFmpeg comes with a new image. [What it converts](converter.md).

## Create the first user

Do this once, before the first start. Type a password and press Enter. It is not hidden while you type.

```
docker volume create crabaret-data
docker run --rm -i -v crabaret-data:/data ghcr.io/bee-zed/crabaret:0.7.0 --add-user anna
```

With Podman, write `podman` in place of `docker` in every command on this page.

## Start it

```
docker run -d --name crabaret \
  --network host \
  -v crabaret-data:/data \
  -v /path/to/your/films:/media:ro \
  --restart unless-stopped \
  ghcr.io/bee-zed/crabaret:0.7.0
```

Open `http://localhost:16192`, sign in, and add your folders in Settings, under Libraries. You find them inside `/media`.

### With compose

Save as `compose.yaml`. Change the line `image:` to `image: ghcr.io/bee-zed/crabaret:0.7.0`, change the path of your films, and run `docker compose up -d`.

```
# The Crabaret server. Create the first user once, before the first start:
#   docker compose run --rm -T crabaret --add-user anna
# (type a password and press Enter). Then: docker compose up -d
services:
  crabaret:
    image: crabaret-server:local
    container_name: crabaret
    # Needed for apps to find the server by themselves. Without it, take this line away and add
    #   ports: ["16192:16192"]
    network_mode: host
    volumes:
      - crabaret-data:/data
      # Your films and series, read only
      - /path/to/your/films:/media:ro
    # Fedora and other systems with SELinux: take the # away from the next two lines
    # security_opt:
    #   - label=disable
    read_only: true
    cap_drop: [ALL]
    restart: unless-stopped
volumes:
  crabaret-data:
    name: crabaret-data
```

## Build the image yourself

This is not needed, since there is a ready image. If you want to build it, you need the source code of the server, and a finished build of the web app (see [Building from source](building.md)).

```
cd crabaret-server
scripts/build-image.sh ../crabaret-web/dist
```

This makes `crabaret-server:local`. It uses Podman if you have it, otherwise Docker. For Docker, put `ENGINE=docker` in front. For 64-bit ARM, such as a Raspberry Pi 4 or 5 with a 64-bit system (tried on an ARM computer of GitHub, not yet on a Raspberry Pi):

```
scripts/build-image.sh ../crabaret-web/dist linux/arm64 crabaret-server:arm64
```

Write the name of your own image, such as `crabaret-server:local`, in place of `ghcr.io/bee-zed/crabaret:0.7.0` in the commands of this page.

## Folders in the container

| Folder | What it is |
| --- | --- |
| `/data` | Users, progress, settings, downloaded posters and, if you added one, a downloaded converter. Keep it in a volume. Never mount only `config.json`: the server replaces that file when it saves, and that fails on a single mounted file |
| `/media` | Your films and series. Read only (`:ro`) is enough, the server never changes them. For more than one place, mount them as `/media/films`, `/media/series` and so on |

The server runs as user 1000, not as root. That user must be able to read your films. If it cannot, Libraries shows the folder as a problem.

To use a folder of your own for `/data`, make it first and give it to user 1000: `sudo chown 1000:1000 the-folder`. With Podman without root, use `podman unshare chown 1000:1000 the-folder`.

### Fedora and other systems with SELinux

The container may be refused access to your films, and the library stays empty. Add this option:

```
--security-opt label=disable
```

It turns the SELinux separation off for this container only. Do not use `:z` or `:Z` on a folder with your films. They work, but they change the label of every file in it, and other programs may lose access.

## Network

**The host's network is the simple way** (`--network host`). Apps can then find the server by themselves. They call out on UDP port 7359, and the server answers with its address.

**With published ports** (`-p 16192:16192`) everything works except finding it. You type the address in the app. Do not publish 7359: from inside its own network the server would answer with an address that other devices cannot reach.

On Docker Desktop for Windows and macOS, host networking works differently. This has not been tested there.

The port is fixed to 16192 in the image, so the Port setting has no effect. For another port, use `-p 9000:16192`.

## Health

The image asks the server every 30 seconds whether it still answers. `docker ps` shows `healthy`. With Podman, the image must be built in Docker's format for this, and `scripts/build-image.sh` does that.

## Update

Get the newer image by its version number, for example with `docker pull ghcr.io/bee-zed/crabaret:<version>`. Then remove the container, and start it again with the command from [Start it](#start-it) and the new number, or change the number in `compose.yaml` and run `docker compose up -d`. If you built the image yourself, build it again instead. Users and settings stay in the volume. Make a backup first.

```
docker rm -f crabaret
```

## Backup

This saves everything except your films in one file, `crabaret-data.tar.gz`, in the current folder. The server is stopped meanwhile.

```
docker stop crabaret
docker run --rm -v crabaret-data:/data:ro -v "$PWD":/backup --user 0 \
  --entrypoint tar ghcr.io/bee-zed/crabaret:0.7.0 -czf /backup/crabaret-data.tar.gz -C /data .
docker start crabaret
```

On Fedora, add `--security-opt label=disable` to the second command too.

## What was tested

On 25 December 2026, with an image of a server from before version 0.2.0, on Fedora 44 with Podman without root. The films were eight open films by the Blender Foundation.

| Test | Result |
| --- | --- |
| Image size, 64-bit Intel and AMD | 24.6 MB (server and web app) |
| First user, signing in, adding a folder, films found | Works |
| Playing a DASH film in Chromium | Works |
| Read-only container without extra rights, as user 1000 | Works |
| Changing files in `/media` from inside | Refused, as it should be |
| Health check | Reports healthy |
| Stop, backup and start again | Works, users are kept |
| Compose file, with `podman-compose` | Works |
| Host network | Works |
| Finding the server on its own | Works inside a container network. **Not tested on a home network**, because another server used port 7359 on the test computer |
| Fedora without the SELinux option | The films cannot be read, as described above |
| Image for 64-bit ARM | Starts on Alpine on an ARM computer of GitHub. Not tried on a Raspberry Pi |

**Not tested:** Docker itself, Docker Desktop, Raspberry Pi, NAS devices, Kubernetes, and an update from an older version.
