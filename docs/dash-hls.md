# DASH and HLS films

[All pages](index.md)

DASH and HLS are ways to cut a film into small pieces, often in several sizes. The player takes the size that fits its connection, and changes it on the way. The server only sends files, so even an old phone can serve several people.

Crabaret lists such films in your library like any other.

## Where to put them

One folder for each film:

```
Films/
  Big Buck Bunny (2008)/
    manifest.mpd
    chunk-stream0-00001.m4s
    ...
    poster.jpg
  Sintel (2010)/
    hls/
      master.m3u8
      720p/...
```

General names such as `master`, `index`, `manifest`, `hls` or `dash` are skipped, and the film gets the name of its folder. The pieces themselves are hidden. If a folder holds both kinds, HLS is used.

## Apps that know only HLS

Most apps made for Jellyfin play HLS and not DASH. The server writes matching HLS lists for your DASH films. The pieces are used as they are, and nothing is converted.

## What does not work yet

- DASH with WebM pieces, with several parts (periods), copy protection, or live streams
- Subtitles listed inside the DASH or HLS list. `.srt` and `.vtt` files beside it do work
- Lists that point to other web addresses. All pieces must be in the film's folder

A film that cannot be read is left out, and the server's messages say why.

## Make one yourself

With FFmpeg, for three sizes and pieces of 6 seconds. You need a full FFmpeg for this: the small one of the [converter](converter.md) does not have everything this command needs.

```
ffmpeg -i film.mkv -filter_complex "[0:v]split=3[a][b][c];[b]scale=-2:720[b1];[c]scale=-2:360[c1]" \
  -map "[a]" -map "[b1]" -map "[c1]" -map 0:a:0 \
  -c:v libx264 -preset veryfast -pix_fmt yuv420p \
  -force_key_frames "expr:gte(t,n_forced*6)" -sc_threshold 0 \
  -b:v:0 4000k -b:v:1 2000k -b:v:2 600k -c:a aac -ac 2 -b:a 128k \
  -f dash -seg_duration 6 -adaptation_sets "id=0,streams=v id=1,streams=a" \
  "Film (2020)/manifest.mpd"
```

## How many people can watch?

Measured on a Galaxy A20e as server, with everyone on one 2.4 GHz Wi-Fi: twelve at 360p or four at 720p without waiting. Four at 1080p was too much for that Wi-Fi.
