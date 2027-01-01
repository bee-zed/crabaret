#!/usr/bin/env python3
"""Tries Crabaret's small FFmpeg the way the server uses it. Standard library only; run with python3 -I.

  test.py make    --out FILMS                       makes test films with a full FFmpeg (only a tool here)
  test.py convert --ffmpeg PROGRAM --films FILMS --out RESULTS
                                                    the server's checks, its self-test, and every film
                                                    converted from the start and after a seek: the sound of
                                                    one set of films, the picture of another
  test.py check   --films FILMS RESULTS...          looks at the results with the full FFmpeg and ffprobe

The three steps are apart so that the Windows program can run on Windows and be judged on Linux.
The command and the checks are those of the server: server/src/ffmpeg.rs and addon.rs. Keep them alike.
arguments() is a copy of the server's function of that name, for both kinds of conversion: both change together.
"""

import argparse
import array
import json
import math
import os
import re
import shutil
import struct
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SHIFT = 10.0  # the server moves every time in the output this much later
LENGTH = 20  # seconds of each test film
GOP = 2  # seconds from one keyframe to the next
CUT_BEFORE = 8.0  # the seek form: a run that has to make everything from the keyframe after this one
SEEK = CUT_BEFORE + min(0.5, GOP / 2)  # as start_for() in ffmpeg.rs


class Failed(Exception):
    pass


def need(truth, what):
    if not truth:
        raise Failed(what)


# --- The server's command and checks -----------------------------------------------------------------------------

def arguments(film, container, start, sound, video, picture=None):
    """The arguments of arguments() and add_picture() in ffmpeg.rs. sound: None for a film without sound.
    picture: None to copy it, or (width, height, bit rate, key picture times) to convert it."""
    all_ = ["-hide_banner", "-nostdin", "-loglevel", "error", "-protocol_whitelist", "file,pipe", "-f", container]
    if start > 0:
        all_ += ["-ss", f"{start:.6f}"]
        if picture is None:
            all_ += ["-noaccurate_seek"]
    all_ += ["-i", "file:" + os.path.abspath(film), "-map", "0:V:0"]
    if sound is not None:
        all_ += ["-map", f"0:a:{sound}"]
    all_ += ["-sn", "-dn", "-map_metadata", "-1", "-map_chapters", "-1"]
    if picture is None:
        all_ += ["-c:v", "copy"]
        if video == "hevc":
            all_ += ["-tag:v", "hvc1"]
    else:
        width, height, bit_rate, keys = picture
        # A turned film reaches the scaler already turned: then width and height change places
        kept = f"eq(gt(iw,ih),gt({width},{height}))"
        all_ += ["-vf", f"scale=w='if({kept},{width},{height})':h='if({kept},{height},{width})',format=yuv420p"]
        all_ += ["-c:v", "libx264", "-preset", "veryfast", "-crf", "23"]
        all_ += ["-maxrate", str(bit_rate), "-bufsize", str(2 * bit_rate), "-enc_time_base:v", "1/90000"]
        all_ += ["-g", "100000", "-sc_threshold", "0", "-forced-idr", "1"]
        if keys:
            all_ += ["-force_key_frames", ",".join(f"{max(key - KEY_SLACK, 0):.6f}" for key in keys)]
    if sound is not None:
        all_ += ["-c:a", "aac", "-ac", "2", "-b:a", "192k"]
    all_ += ["-copyts", "-start_at_zero"]
    all_ += ["-avoid_negative_ts", "disabled", "-output_ts_offset", "10", "-max_muxing_queue_size", "2048"]
    all_ += ["-f", "mp4", "-movflags",
             "+frag_keyframe+empty_moov+default_base_moof+frag_discont+negative_cts_offsets", "pipe:1"]
    return all_


# What the picture is made into here: the server's 480p
WIDE, HIGH, BIT_RATE = 854, 480, 1_200_000
PIECE = 3.0  # seconds of one piece of a 25 pictures a second film, as piece_length() in live.rs
LATER = 9.0  # where the later run's first piece starts: not at a key picture of the film, which come every GOP seconds
RUN_UP = 0.5  # as in ffmpeg.rs
KEY_SLACK = 0.0015  # as in ffmpeg.rs
SOUND_RATE = 48000


def start_of_picture(cut, rate):
    """As start_of_picture() in ffmpeg.rs: a little before the piece, on a whole AAC frame"""
    start = cut - RUN_UP
    if start <= 0:
        return 0.0
    if rate == 0:
        return start
    frame = 1024 / rate
    return math.floor(start / frame) * frame


def picture_runs(film):
    """For each run that is tried: its name, where it starts, and the piece starts it is asked key pictures at"""
    cuts = [n * PIECE for n in range(math.ceil(LENGTH / PIECE))]
    rate = 0 if film["sound"] is None else SOUND_RATE
    return [("start", 0, cuts[1:]), ("later", start_of_picture(LATER, rate), [c for c in cuts if c >= LATER])]


def run(program, args, limit=60):
    """Runs a program as the server does: nothing to read, and nearly nothing of our environment"""
    keep = ("PATH", "LD_LIBRARY_PATH", "SystemRoot", "TEMP", "TMP", "TMPDIR")
    env = {name: os.environ[name] for name in keep if name in os.environ}
    done = subprocess.run([program, *args], env=env, stdin=subprocess.DEVNULL, capture_output=True, timeout=limit)
    errors = done.stderr.decode("utf-8", "replace").strip()
    need(done.returncode == 0, f"{' '.join(args)}\n  ended with {done.returncode}: {errors[-2000:]}")
    if errors:
        print(f"  it complained: {errors[-600:]}")
    return done.stdout


def listed(text, kind=None):
    """The names in one of FFmpeg's lists, as listed() in addon.rs reads them"""
    names, past = set(), False
    for line in text.splitlines():
        if not past:
            past = bool(line.strip()) and set(line.strip()) == {"-"}
            continue
        words = line.split()
        if len(words) >= 2 and (kind is None or words[0].startswith(kind)):
            names.update(words[1].split(","))
    return names


def server_checks(program, any_licence):
    def ask(what):
        return run(program, ["-hide_banner", what], 20).decode("utf-8", "replace")

    version = ask("-version")
    need(version.startswith("ffmpeg version "), "it is not FFmpeg")
    print(f"  version {version.split()[2]}")
    decoders = listed(ask("-decoders"), "A")
    for name in ("ac3", "eac3", "dca", "truehd"):
        need(name in decoders, f"no {name} decoder")
    need("aac" in listed(ask("-encoders"), "A"), "no AAC encoder")
    need("mp4" in listed(ask("-muxers")), "no mp4 muxer")
    demuxers = listed(ask("-demuxers"))
    need("matroska" in demuxers and "mov" in demuxers, "no matroska or mov demuxer")
    reads, _, writes = ask("-protocols").partition("Output:")
    need("file" in reads.split(), 'no "file" protocol')
    need("pipe" in writes.split(), 'no "pipe" protocol')

    # Not the server's checks but ours: what we ship converts pictures too
    need("libx264" in listed(ask("-encoders"), "V"), "no libx264 encoder")
    # The list of filters has no line of dashes, so listed() cannot read it. FFmpeg's own program turns a turned
    # film with transpose, hflip and vflip.
    filters = [line.split()[1:2] for line in ask("-filters").splitlines()]
    for name in ("scale", "transpose", "hflip", "vflip"):
        need([name] in filters, f"no {name} filter")

    # Ours too: with x264 in it, it must be GPL 2 or later, and nothing newer
    licence = " ".join(ask("-L").split())
    wrong = []
    if any(f"--enable-{flag}" in version for flag in ("nonfree", "version3")):
        wrong.append("-version shows a version 3 or nonfree option")
    if not ("GNU General Public License" in licence
            and "either version 2 of the License, or (at your option) any later version" in licence):
        wrong.append("-L does not say GPL 2 or later")
    if any_licence:
        print(f"  licence not judged (--any-licence); it would {'fail: ' + '; '.join(wrong) if wrong else 'pass'}")
    else:
        need(not wrong, "; ".join(wrong))


# --- Reading a fragmented MP4 ------------------------------------------------------------------------------------

def boxes(data):
    at = 0
    while at + 8 <= len(data):
        size, name, head = struct.unpack_from(">I4s", data, at) + (8,)
        if size == 1:
            need(at + 16 <= len(data), "the output is cut off")
            size, head = struct.unpack_from(">Q", data, at + 8)[0], 16
        need(size >= head and at + size <= len(data), "the output has a box of an impossible size, or is cut off")
        yield name, data[at + head:at + size]
        at += size
    need(at == len(data), "the output ends in the middle of a box")


def find(data, *path):
    for wanted in path:
        data = next((body for name, body in boxes(data) if name == wanted), None)
        if data is None:
            return None
    return data


def number(data, at, width=4):
    return int.from_bytes(data[at:at + width], "big")


def tracks_of(out):
    """For each track of a fragmented MP4: its kind, the name of its codec, and its samples (decoded, shown, size)
    in seconds as written, and the number of fragments"""
    top = list(boxes(out))
    moov = next((body for name, body in top if name == b"moov"), None)
    need(moov is not None, "no moov in the output")
    tracks, defaults = {}, {}
    for name, body in boxes(moov):
        if name == b"trak":
            header, media = find(body, b"tkhd"), find(body, b"mdia")
            mdhd = find(media, b"mdhd")
            entry = find(media, b"minf", b"stbl", b"stsd")[12:16].decode("ascii", "replace")
            tracks[number(header, 20 if header[0] == 1 else 12)] = {
                "kind": find(media, b"hdlr")[8:12].decode("ascii", "replace"), "codec": entry,
                "scale": number(mdhd, 20 if mdhd[0] == 1 else 12), "samples": []}
        elif name == b"mvex":
            for inner, trex in boxes(body):
                if inner == b"trex":
                    defaults[number(trex, 4)] = (number(trex, 12), number(trex, 16))
    fragments = 0
    for name, moof in top:
        if name != b"moof":
            continue
        fragments += 1
        for inner, traf in boxes(moof):
            if inner != b"traf":
                continue
            tfhd, tfdt = find(traf, b"tfhd"), find(traf, b"tfdt")
            flags, which = number(tfhd, 1, 3), number(tfhd, 4)
            duration, size = defaults.get(which, (0, 0))
            at = 8 + (8 if flags & 1 else 0) + (4 if flags & 2 else 0)
            if flags & 8:
                duration, at = number(tfhd, at), at + 4
            if flags & 0x10:
                size = number(tfhd, at)
            need(tfdt is not None, "a fragment without its time")
            decoded = int.from_bytes(tfdt[4:12 if tfdt[0] == 1 else 8], "big", signed=True)
            track = tracks[which]
            for last, trun in boxes(traf):
                if last != b"trun":
                    continue
                flags, count = number(trun, 1, 3), number(trun, 4)
                at = 8 + (4 if flags & 1 else 0) + (4 if flags & 4 else 0)
                for _ in range(count):
                    took, bytes_, later = duration, size, 0
                    if flags & 0x100:
                        took, at = number(trun, at), at + 4
                    if flags & 0x200:
                        bytes_, at = number(trun, at), at + 4
                    if flags & 0x400:
                        at += 4
                    if flags & 0x800:
                        later = int.from_bytes(trun[at:at + 4], "big", signed=trun[0] == 1)
                        at += 4
                    scale = track["scale"]
                    track["samples"].append((decoded / scale, (decoded + later) / scale, bytes_, took / scale))
                    decoded += took
    return tracks, fragments


def self_test(program, work):
    """As self_test() and converted_well() in addon.rs, with the server's own test film"""
    film = work / "selftest.mkv"
    shutil.copyfile(HERE / "selftest.mkv", film)
    tracks, fragments = tracks_of(run(program, arguments(film, "matroska", 0, 0, "h264"), 10))
    codecs = {track["codec"] for track in tracks.values()}
    need("avc1" in codecs and "mp4a" in codecs, f"the self-test gave the codecs {sorted(codecs)}")
    need(fragments >= 1, "the self-test gave no fragment")
    print("  self-test passed")


# --- Test films --------------------------------------------------------------------------------------------------

def tone(frequency):
    return ["-f", "lavfi", "-i", f"sine=frequency={frequency}:sample_rate=48000:duration={LENGTH}"]


def picture():
    return ["-f", "lavfi", "-i", f"testsrc2=size=320x180:rate=25:duration={LENGTH}"]


H264 = ["-c:v", "libx264", "-preset", "veryfast", "-pix_fmt", "yuv420p", "-g", str(25 * GOP),
        "-keyint_min", str(25 * GOP), "-sc_threshold", "0", "-bf", "3"]
HEVC = ["-c:v", "libx265", "-preset", "veryfast", "-pix_fmt", "yuv420p",
        "-x265-params", f"keyint={25 * GOP}:min-keyint={25 * GOP}:scenecut=0:open-gop=0:bframes=3:log-level=error"]
SIX = ["-af", "aformat=channel_layouts=5.1(side)"]

# name: (the picture's codec, how to make it, the sound that is converted, its tone, what it needs)
FILMS = {
    "eac3-51.mkv": ("h264", [*picture(), *tone(440), *H264, *SIX, "-c:a", "eac3", "-b:a", "384k"], 0, 440, []),
    "dts-51.mkv": ("h264", [*picture(), *tone(440), *H264, *SIX, "-c:a", "dca", "-strict", "-2"], 0, 440, ["dca"]),
    "truehd.mkv": ("h264", [*picture(), *tone(440), *H264, "-ac", "2", "-c:a", "truehd", "-strict", "-2"], 0, 440,
                   ["truehd"]),
    "ac3.mp4": ("h264", [*picture(), *tone(440), *H264, "-ac", "2", "-c:a", "ac3"], 0, 440, []),
    "hevc.mkv": ("hevc", [*picture(), *tone(440), *HEVC, "-ac", "2", "-c:a", "eac3"], 0, 440, ["libx265"]),
    # A name with spaces and letters beyond ASCII, and the second of two sounds, told apart by their tones
    "two sounds – é.mkv": ("h264", [*picture(), *tone(440), *tone(1000), "-map", "0:v", "-map", "1:a", "-map", "2:a",
                                    *H264, "-ac", "2", "-c:a:0", "ac3", "-c:a:1", "eac3"], 1, 1000, []),
}
ZLIB = "compressed-headers.mkv"

# Films whose picture is converted: larger than what is made of them. name: (codec, sound, how to make it, what it needs)
LARGE = ["-f", "lavfi", "-i", f"testsrc2=size=1280x720:rate=25:duration={LENGTH}"]
AAC = ["-ac", "2", "-c:a", "aac"]
TEN_BIT = [*HEVC[:5], "yuv420p10le", *HEVC[6:]]
PICTURES = {
    "large-h264.mp4": ("h264", 0, [*LARGE, *tone(440), *H264, *AAC], []),
    "large-hevc.mkv": ("hevc", 0, [*LARGE, *tone(440), *HEVC, *AAC], ["libx265"]),
    "large-hevc-10bit.mkv": ("hevc", 0, [*LARGE, *tone(440), *TEN_BIT, *AAC], ["libx265"]),
    "no-sound.mkv": ("h264", None, [*LARGE, *H264], []),
}
# A phone's upright video: the first film's picture as it is, with a mark that says to turn it by 90 degrees
TURNED = "turned.mp4"


def probe(ffprobe, film, *what):
    done = subprocess.run([ffprobe, "-v", "error", *what, "-of", "json", "file:" + os.path.abspath(film)],
                          capture_output=True, check=True)
    return json.loads(done.stdout)


def make(args):
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    encoders = subprocess.run([args.full, "-hide_banner", "-encoders"], capture_output=True, check=True).stdout.decode()
    have = listed(encoders)
    films, skipped = [], []

    def add(name, video, sound, frequency):
        film = out / name
        start = float(probe(args.probe, film, "-show_entries", "format=start_time")["format"].get("start_time", 0))
        streams = probe(args.probe, film, "-select_streams", "v:0", "-show_entries",
                        "stream=codec_name,width,height,has_b_frames:packet=pts_time,size,flags")
        packets = streams["packets"]
        stream = streams["streams"][0]
        need(stream["codec_name"] == video and stream["has_b_frames"] > 0, f"{name} is not {video} with B-frames")
        films.append({
            "file": name, "container": "mov" if name.endswith(".mp4") else "matroska", "video": video,
            "width": stream["width"], "height": stream["height"], "sound": sound, "tone": frequency,
            "times": sorted(float(p["pts_time"]) - start for p in packets),
            "keys": sorted(float(p["pts_time"]) - start for p in packets if "K" in p["flags"]),
            "bytes": sum(int(p["size"]) for p in packets)})
        print(f"made {name}")

    for name, (video, how, sound, frequency, needs) in FILMS.items():
        if any(n not in have for n in needs):
            skipped.append(f"{name}: no encoder {needs}")
            continue
        subprocess.run([args.full, "-hide_banner", "-nostdin", "-loglevel", "error", "-y", *how, str(out / name)],
                       check=True)
        add(name, video, sound, frequency)

    # MKV with zlib-compressed frames, which only a build with zlib can read. FFmpeg cannot write one.
    if shutil.which("mkvmerge"):
        subprocess.run(["mkvmerge", "-q", "-o", str(out / ZLIB), "--compression", "0:zlib", "--compression", "1:zlib",
                        str(out / "eac3-51.mkv")], check=True)
        need(b"\x6d\x80" in (out / ZLIB).read_bytes()[:20000], "mkvmerge did not compress the film")
        add(ZLIB, "h264", 0, 440)
    else:
        skipped.append(f"{ZLIB}: no mkvmerge")

    pictures = []

    def add_picture(name, video, sound, turned):
        stream = probe(args.probe, out / name, "-select_streams", "v:0", "-show_entries",
                       "stream=codec_name,pix_fmt:stream_side_data=rotation:packet=pts_time")
        want = "yuv420p10le" if "10bit" in name else "yuv420p"
        said = stream["streams"][0]
        need((said["codec_name"], said["pix_fmt"]) == (video, want), f"{name} is {said}")
        marks = [d.get("rotation") for d in said.get("side_data_list", []) if "rotation" in d]
        need(bool(marks) == turned and (not turned or abs(int(marks[0])) == 90), f"{name} has the marks {marks}")
        times = sorted(float(p["pts_time"]) for p in stream["packets"])
        pictures.append({"file": name, "container": "mov" if name.endswith(".mp4") else "matroska", "video": video,
                         "sound": sound, "turned": turned, "times": [t - times[0] for t in times]})
        print(f"made {name}")

    for name, (video, sound, how, needs) in PICTURES.items():
        if any(n not in have for n in needs):
            skipped.append(f"{name}: no encoder {needs}")
            continue
        made = subprocess.run([args.full, "-hide_banner", "-nostdin", "-loglevel", "error", "-y", *how,
                               str(out / name)])
        if made.returncode:
            skipped.append(f"{name}: the full FFmpeg cannot make it")  # an x265 without 10 bit, say
            continue
        add_picture(name, video, sound, False)
    turned = subprocess.run([args.full, "-hide_banner", "-nostdin", "-loglevel", "error", "-y",
                             "-display_rotation", "90", "-i", str(out / "large-h264.mp4"), "-c", "copy",
                             str(out / TURNED)])
    if turned.returncode:
        skipped.append(f"{TURNED}: the full FFmpeg cannot make it")  # older than FFmpeg 6
    else:
        add_picture(TURNED, "h264", 0, True)

    for why in skipped:
        print(f"SKIPPED {why}")
    need(not (args.require_all and skipped), "a test film is missing")
    (out / "films.json").write_text(json.dumps(films, indent=1), encoding="utf-8")
    (out / "pictures.json").write_text(json.dumps(pictures, indent=1), encoding="utf-8")


# --- Converting and judging --------------------------------------------------------------------------------------

def films_of(folder, which="films"):
    return json.loads((Path(folder) / f"{which}.json").read_text(encoding="utf-8"))


def convert(args):
    program = os.path.abspath(args.ffmpeg)
    out = Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    print("The server's checks:")
    server_checks(program, args.any_licence)
    self_test(program, out)
    failed = []
    for at, film in enumerate(films_of(args.films)):
        for form, start in (("start", 0), ("seek", SEEK)):
            print(f"converting {film['file']} ({form})")
            try:
                output = run(program, arguments(Path(args.films) / film["file"], film["container"], start,
                                                film["sound"], film["video"]))
                (out / f"{at}-{form}.mp4").write_bytes(output)
            except (Failed, subprocess.TimeoutExpired) as why:
                failed.append(f"{film['file']} ({form}): {why}")
    for at, film in enumerate(films_of(args.films, "pictures")):
        for form, start, keys in picture_runs(film):
            print(f"converting the picture of {film['file']} ({form})")
            try:
                output = run(program, arguments(Path(args.films) / film["file"], film["container"], start,
                                                film["sound"], film["video"], (WIDE, HIGH, BIT_RATE, keys)))
                (out / f"picture-{at}-{form}.mp4").write_bytes(output)
            except (Failed, subprocess.TimeoutExpired) as why:
                failed.append(f"picture of {film['file']} ({form}): {why}")
    need(not failed, "\n".join(failed))


def judge(args, film, form, path):
    tracks, fragments = tracks_of(path.read_bytes())
    need(fragments >= 1, "no fragment")
    need(sorted(t["kind"] for t in tracks.values()) == ["soun", "vide"], "not one picture and one sound")
    video = next(t for t in tracks.values() if t["kind"] == "vide")
    sound = next(t for t in tracks.values() if t["kind"] == "soun")
    streams = probe(args.probe, path, "-show_entries", "stream=codec_name,codec_type,width,height,channels,sample_rate")
    said = {s["codec_type"]: s for s in streams["streams"]}
    picture_, audio = said["video"], said["audio"]
    need((picture_["codec_name"], picture_["width"], picture_["height"])
         == (film["video"], film["width"], film["height"]), f"the picture is now {picture_}")
    need(video["codec"] == {"h264": "avc1", "hevc": "hvc1"}[film["video"]], f"the picture is named {video['codec']}")
    need((audio["codec_name"], audio["channels"], audio["sample_rate"]) == ("aac", 2, "48000"),
         f"the sound is {audio}")

    # Times, read from the boxes: ffprobe shows the picture of such a file a little late
    shown = sorted(s[1] - SHIFT for s in video["samples"])
    need(shown, "no picture at all")
    decoded = [s[0] for s in video["samples"]]
    need(all(a < b for a, b in zip(decoded, decoded[1:])), "decode times do not go forward")
    if form == "start":
        expected = film["times"]
        need(sum(s[2] for s in video["samples"]) == film["bytes"], "the picture was not copied byte for byte")
    else:
        # It begins at a keyframe at or a little before the one asked for, never after the cut
        early = [k for k in film["keys"] if CUT_BEFORE - GOP - 0.1 <= k <= CUT_BEFORE + 0.1]
        first = next((k for k in early if abs(shown[0] - k) < 0.1), None)
        need(first is not None, f"after a seek it begins at {shown[0]:.3f}, not at {early}")
        expected = [t for t in film["times"] if t >= first - 0.001]
    need(len(shown) == len(expected), f"{len(shown)} pictures, expected {len(expected)}")
    need(abs(shown[0] - expected[0]) < 0.1, f"the first picture is at {shown[0]:.3f}, not {expected[0]:.3f}")
    off = max(abs((a - shown[0]) - (b - expected[0])) for a, b in zip(shown, expected))
    need(off < 0.002, f"picture times differ from the film's by up to {off * 1000:.1f} ms")

    begins = min(s[1] for s in sound["samples"]) - SHIFT
    ends = max(s[1] + s[3] for s in sound["samples"]) - SHIFT
    need(abs(ends - LENGTH) <= 1, f"the sound ends at {ends:.2f} s of {LENGTH}")
    need(abs(begins - shown[0]) <= 1, f"the sound begins at {begins:.2f} s, the picture at {shown[0]:.2f} s")

    # The sound can be heard, and is the one that was asked for
    raw = subprocess.run([args.full, "-v", "error", "-i", "file:" + os.path.abspath(path), "-map", "0:a",
                          "-ac", "1", "-f", "s16le", "pipe:1"], capture_output=True, check=True).stdout
    samples = array.array("h", raw[:len(raw) // 2 * 2])
    if sys.byteorder == "big":
        samples.byteswap()
    middle = samples[48000:48000 * 6]
    need(len(middle) == 48000 * 5, "the sound cannot be decoded to its end")
    loudness = math.sqrt(sum(x * x for x in middle) / len(middle))
    tone_ = sum(1 for a, b in zip(middle, middle[1:]) if a < 0 <= b) / 5
    need(loudness > 300, f"the sound is silent or nearly so ({loudness:.0f})")
    need(abs(tone_ - film["tone"]) < film["tone"] * 0.05, f"a tone of {tone_:.0f} Hz, expected {film['tone']}")


def judge_picture(args, film, start, keys, path):
    tracks, fragments = tracks_of(path.read_bytes())
    sounds = [] if film["sound"] is None else ["soun"]
    need(sorted(t["kind"] for t in tracks.values()) == sounds + ["vide"], "not the expected tracks")
    video = next(t for t in tracks.values() if t["kind"] == "vide")
    need(video["codec"] == "avc1", f"the picture is named {video['codec']}")
    told = probe(args.probe, path, "-show_entries",
                 "stream=codec_name,codec_type,width,height,pix_fmt,sample_aspect_ratio,channels:"
                 "stream_side_data=rotation:packet=codec_type,flags")
    said = {s["codec_type"]: s for s in told["streams"]}
    picture_ = said["video"]
    # A turned film comes out upright: width and height the other way round, and no mark left
    wide, high = (HIGH, WIDE) if film["turned"] else (WIDE, HIGH)
    need((picture_["codec_name"], picture_["width"], picture_["height"], picture_["pix_fmt"])
         == ("h264", wide, high, "yuv420p"), f"the picture is {picture_}")
    need(not any("rotation" in d for d in picture_.get("side_data_list", [])), "a mark to turn it is left")
    # The shape is kept: where the even numbers do not fit it exactly, the output's picture points say so
    across, down = (int(n) for n in picture_.get("sample_aspect_ratio", "1:1").split(":"))
    shape = 720 / 1280 if film["turned"] else 1280 / 720
    need(abs(wide * across / down / high - shape) < shape * 0.005, f"the shape is wrong: {picture_}")

    # Every picture of the film from the asked time on, at the film's own time (moved by SHIFT, as all are)
    expected = [t for t in film["times"] if t >= start - 0.001]
    shown = [s[1] - SHIFT for s in video["samples"]]
    need(len(shown) == len(expected), f"{len(shown)} pictures, expected {len(expected)}")
    off = max(abs(a - b) for a, b in zip(sorted(shown), expected))
    need(off < 0.002, f"picture times differ from the film's by up to {off * 1000:.1f} ms")

    if film["sound"] is not None:
        sound = next(t for t in tracks.values() if t["kind"] == "soun")
        need((sound["codec"], said["audio"]["codec_name"], said["audio"]["channels"]) == ("mp4a", "aac", 2),
             f"the sound is {said['audio']}")
        begins = min(s[1] for s in sound["samples"]) - SHIFT
        ends = max(s[1] + s[3] for s in sound["samples"]) - SHIFT
        need(abs(begins - start) < 0.05 and abs(ends - LENGTH) < 0.15,
             f"the sound goes from {begins:.3f} to {ends:.3f} s, asked from {start:.3f}")

    # A key picture first, then at each piece's start and nowhere else; each begins a fragment of its own
    flags = [p["flags"] for p in told["packets"] if p["codec_type"] == "video"]
    need(len(flags) == len(shown), "ffprobe sees another number of pictures")
    found_keys = [t for t, f in zip(shown, flags) if "K" in f]
    wanted = [expected[0]] + [min(t for t in expected if t >= key - KEY_SLACK) for key in keys]
    need(len(found_keys) == len(wanted) and all(abs(a - b) < 0.002 for a, b in zip(found_keys, wanted)),
         f"key pictures at {[round(k, 3) for k in found_keys]}, expected {[round(k, 3) for k in wanted]}")
    need(fragments == len(wanted), f"{fragments} fragments for {len(wanted)} key pictures")

    # It is the film's picture from the asked time on, upright: compared with the film as the full FFmpeg turns and
    # sizes it. testsrc2 counts the seconds in the picture, so a start elsewhere does not pass.
    graph = (f"[0:v]trim=start={max(0, expected[0] - 0.001)},setpts=PTS-STARTPTS,scale={wide}:{high},"
             "format=yuv420p,setsar=1[film];[1:v]setpts=PTS-STARTPTS,setsar=1[made];[made][film]psnr=shortest=1")
    compared = subprocess.run([args.full, "-hide_banner", "-nostdin", "-i",
                               "file:" + os.path.abspath(Path(args.films) / film["file"]),
                               "-i", "file:" + os.path.abspath(path), "-lavfi", graph, "-an", "-f", "null", "-"],
                              capture_output=True, check=True).stderr.decode("utf-8", "replace")
    found = re.search(r"PSNR .*average:([0-9.]+|inf)", compared)
    need(found, "the pictures could not be compared")
    need(float(found[1]) > 30, f"the picture is not the film's (PSNR {found[1]} dB)")
    print(f"      {wide}x{high}, {len(shown)} pictures, {len(found_keys)} key pictures, PSNR {found[1]} dB")


def check(args):
    failed, films = [], films_of(args.films)
    for folder in args.results:
        for at, film in enumerate(films):
            for form in ("start", "seek"):
                what = f"{folder}: {film['file']} ({form})"
                try:
                    judge(args, film, form, Path(folder) / f"{at}-{form}.mp4")
                    print(f"good  {what}")
                except (Failed, OSError, KeyError, subprocess.CalledProcessError) as why:
                    print(f"WRONG {what}: {why}")
                    failed.append(what)
        pictures = films_of(args.films, "pictures")
        need(pictures, "no film to judge the picture with")
        for at, film in enumerate(pictures):
            for form, start, keys in picture_runs(film):
                what = f"{folder}: picture of {film['file']} ({form})"
                try:
                    judge_picture(args, film, start, keys, Path(folder) / f"picture-{at}-{form}.mp4")
                    print(f"good  {what}")
                except (Failed, OSError, KeyError, subprocess.CalledProcessError) as why:
                    print(f"WRONG {what}: {why}")
                    failed.append(what)
    need(films and not failed, f"{len(failed)} results are wrong")


def main():
    for stream in (sys.stdout, sys.stderr):
        stream.reconfigure(encoding="utf-8", errors="replace")  # Windows would use another
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    steps = parser.add_subparsers(dest="step", required=True)
    one = steps.add_parser("make")
    one.add_argument("--out", required=True)
    one.add_argument("--require-all", action="store_true", help="fail if a film cannot be made")
    two = steps.add_parser("convert")
    two.add_argument("--ffmpeg", required=True, help="the program under test")
    two.add_argument("--films", required=True)
    two.add_argument("--out", required=True)
    two.add_argument("--any-licence", action="store_true", help="for trying this script with another FFmpeg")
    three = steps.add_parser("check")
    three.add_argument("--films", required=True)
    three.add_argument("results", nargs="+")
    for step in (one, three):
        step.add_argument("--full", default="ffmpeg", help="a full FFmpeg, as a tool")
        step.add_argument("--probe", default="ffprobe")
    args = parser.parse_args()
    try:
        {"make": make, "convert": convert, "check": check}[args.step](args)
    except Failed as why:
        sys.exit(f"FAILED: {why}")


if __name__ == "__main__":
    main()
