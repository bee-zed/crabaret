# Crabaret and Jellyfin

[All pages](index.md)

Crabaret exists because of Jellyfin. The web app is Jellyfin's, heavily redesigned. The server is new, written in Rust, and follows Jellyfin's API so that existing apps work. Crabaret is a separate project. The Jellyfin team did not make it and does not endorse it.

**Choose Jellyfin** if you have a normal computer or home server, want music, live TV or plugins, need apps for your TV, or want software that has been tested for years. **Look at Crabaret** if you have an old Android phone, want films and series only, and do not mind an early version.

## What Jellyfin does better

- Music, photos, books, live TV, collections and playlists
- Plugins, and watching together
- Converting several films at once, in more than 720p, and 10-bit or HDR films
- Picture subtitles from Blu-ray and DVD, and styled subtitles
- Limits for each user, such as age ratings
- HTTPS, and access from outside your home
- Apps for TVs, iPhones and many other devices
- Years of testing by many people

## What Crabaret does differently

| | Crabaret | Jellyfin |
| --- | --- | --- |
| Server on an Android phone | One app of about 12 MB | Needs a Linux environment inside Android. The free app HomeDroid sets that up for you |
| Converting on a phone | With Android's own converter, picture and sound | HomeDroid adds the phone's chip for writing video. Reading is done by the processor, according to its guide |
| DASH and HLS films in the library | Listed like other films | These file types are not listed as videos |
| Heat and battery of a phone | Pauses when too hot or nearly empty | Not part of a server made for computers |
| Settings | One list for your own and the server's | Your own settings and the server's dashboard are separate |
| Files on a computer or in a container | Sent as they are, never converted | Converted when needed, also with graphics cards |

Checked against Jellyfin's source code (13.0.0, not released yet) in December 2026.

## The measurements

On 25 December 2026 we ran both servers on two phones. Jellyfin 10.11.11 ran in HomeDroid 1.2.0, the usual way to have it on a phone. Only one server ran at a time, and background apps were cleared before each test.

**This compares two ways of running a server on a phone, not two servers in general.** HomeDroid runs Jellyfin inside a small Linux system with a helper (proot) that slows every file and network operation. Jellyfin on a normal computer does not carry that burden and was not part of this test.

### Galaxy S20 FE (Android 13)

| | Crabaret | Jellyfin in HomeDroid | Difference |
| --- | --- | --- | --- |
| From starting it until the server answers | 0.3 s | 75 to 84 s | about 250 times |
| Memory, app closed | 70 MB (the server itself: 4.9 MB) | 376 MB (Jellyfin itself: 285 MB) | 5 times less |
| Memory with 10 simulated viewers at 8 Mbit/s | 82 MB | 392 MB | 5 times less |
| Processor when nobody is watching | 0.2% of one core | 0.5% of one core | both very low |
| List of 10 films | 0.26 ms (0.34) | 117 ms (129) | about 450 times |
| Details of one film | 0.27 ms (0.70) | 47 ms (52) | about 170 times |
| Search | 0.90 ms (1.1) | 73 ms (105) | about 80 times |
| Getting ready to play | 0.63 ms (1.5) | 69 ms (71) | about 110 times |
| Sending a film as fast as possible | 312 MB/s | 104 MB/s | 3 times |
| Processor time for each GB sent | 3.1 s | 26 s | 8 times less |
| Size | 11.6 MB | HomeDroid 52 MB, and 364 MB for Jellyfin and what it needs | 36 times smaller |

### Galaxy A20 (Android 11, 3 GB of memory)

| | Crabaret | Jellyfin in HomeDroid | Difference |
| --- | --- | --- | --- |
| From starting it until the server answers | 0.6 s | 63 to 65 s | about 100 times |
| Memory, app closed | 59 to 86 MB (the server itself: 3.8 MB) | 375 MB (Jellyfin itself: 290 MB) | 4 to 6 times less |
| Memory with 10 simulated viewers at 8 Mbit/s | 75 to 97 MB | 377 MB | 4 to 5 times less |
| List of 10 films | 1.9 ms (2.1) | 164 ms (192) | about 90 times |
| Details of one film | 1.3 ms (1.5) | 108 ms (145) | about 85 times |
| Search | 1.6 ms (1.8) | 196 ms (198) | about 120 times |
| Getting ready to play | 1.2 ms (1.5) | 95 ms (129) | about 80 times |
| Sending a film as fast as possible | 200 MB/s | 42 MB/s | 5 times |
| Processor time for each GB sent | 6.5 s | 59 s | 9 times less |

### How to read it

- The first number is the usual case. 95 of 100 requests were faster than the number in brackets.
- Requests were made on the phone itself, so Wi-Fi is not included. Over Wi-Fi people wait for the network as well.
- **The 10 viewers were simulated.** A test program on the phone itself read the film at the speed of 10 viewers, without Wi-Fi and without 10 real devices.
- **One full run for each server and phone.** Only the start of Jellyfin was timed three times. Another run may give somewhat different numbers.
- HomeDroid 1.2.0 was used. Version 2.0.2 was already out on 24 December 2026, and may be faster or slower.
- Both could serve the 10 simulated viewers at 8 Mbit/s without falling behind (Jellyfin at most 0.3 s). While a film plays, nobody would notice a difference. Starting, browsing and the memory left for other apps are where it can be felt.
- HomeDroid is more than a media server. Its own dashboard, SSH and web hosting are part of its memory (about 90 MB).
- The libraries were not the same. On the S20 FE Crabaret had 5 films and 45 episodes, and Jellyfin 2 films, which is easier for Jellyfin. On the A20 both had the same 13 folders, which Jellyfin showed as 36 films, because it lists the loose pieces of DASH and HLS films.
- Crabaret's requests were made 100 times each, Jellyfin's 25 times, because 100 took too long.
- Posters are left out of the first tables. Crabaret sent the original (238 KB), Jellyfin a smaller copy (55 KB).
- The time Jellyfin needs to start was taken by hand, from pressing "Start server" in HomeDroid until Jellyfin answered: 75.2, 84 and 84 seconds on the S20 FE, and 64.7, 64.8 and 63.0 seconds on the A20. One more try on the S20 FE was given up because the timer's limit was too short.
- **Battery use was not measured.** We do not claim that Crabaret uses less power.

### On a laptop, without HomeDroid

| | Crabaret | Jellyfin |
| --- | --- | --- |
| Memory after starting | 11 MB, with 43 titles | 287 MB, with an empty library |
| Time until it answers | 0.04 seconds | 6 to 11 seconds |

Both ran on the same laptop. The Jellyfin was a development build and the laptop was busy, so a released version may do better. These numbers do not describe the container image.

## Every number

The complete results are files you can download: [Crabaret on the S20 FE](data/crabaret-s20fe.json), [Jellyfin on the S20 FE](data/jellyfin-s20fe.json), [Crabaret on the A20](data/crabaret-a20.json), [Jellyfin on the A20](data/jellyfin-a20.json). The test program is `scripts/bench/bench.py` in the server's source code. "Middle" is the median: half of the requests were faster.

### Every number: Galaxy S20 FE
Measured 2026-12-25 02:35 (Crabaret) and 2026-12-25 02:42 (Jellyfin). Times in milliseconds.

| Request | Crabaret: middle | 95 of 100 | slowest | bytes | Jellyfin: middle | 95 of 100 | slowest | bytes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Server information | 0.15 | 0.66 | 0.92 | 206 | 23.91 | 31.19 | 34.35 | 209 |
| Libraries | 0.26 | 0.7 | 1.4 | 3,397 | 112.67 | 118.83 | 121.36 | 1,170 |
| Home: continue watching | 0.2 | 0.49 | 1.45 | 2,061 | 114.1 | 121.93 | 122.97 | 48 |
| Home: newest | 0.2 | 0.97 | 1.23 | 1,339 | 73.12 | 77.55 | 83.31 | 1,424 |
| List of 10 films | 0.26 | 0.34 | 1.82 | 3,721 | 116.61 | 129.32 | 133.32 | 1,530 |
| Search | 0.9 | 1.09 | 1.48 | 22,279 | 72.59 | 105.47 | 495.95 | 1,440 |
| One film | 0.27 | 0.7 | 1.43 | 4,113 | 47.1 | 52.41 | 56.62 | 4,863 |
| Ready to play | 0.63 | 1.52 | 1.83 | 1,863 | 68.78 | 71.11 | 74.62 | 2,158 |
| Poster | 3.39 | 6.56 | 7.32 | 238,185 | 46.68 | 52.94 | 54.12 | 54,917 |

| | Unit | Crabaret | Jellyfin in HomeDroid |
| --- | --- | ---: | ---: |
| Memory, app closed | MB | 70.4 | 375.9 |
| Memory after the requests | MB | 73.5 | 387.6 |
| Memory with 10 simulated viewers | MB | 82.0 | 391.9 |
| Processor when idle | % of one core | 0.19 | 0.48 |
| Processor time per request | ms | 0.56 | 97.62 |
| One viewer, as fast as possible | MB/s | 311.8 | 103.9 |
| One viewer: first byte after | ms | 4.0 | 109.3 |
| One viewer: processor time per GB | s | 3.14 | 26.44 |
| 10 simulated viewers: slowest first byte | ms | 14.6 | 163.6 |
| 10 simulated viewers: furthest behind | s | 0.00 | 0.14 |
| 10 simulated viewers: processor time per GB | s | 8.06 | 45.25 |
| Processes |  | 2 | 5 |
| App size | MB | 11.6 | 52.3 |
| Battery temperature at the end | °C | 34.0 | 35.0 |

Memory by program: Crabaret: `com.crabaret.hub` 65.5 MB, `libmedia_server.so` 4.9 MB; Jellyfin: `libcaddy.so` 35.2 MB, `libsshd.so` 5.1 MB, `libproot.so` 1.3 MB, `jellyfin` 284.7 MB, `dev.homedroid` 53.9 MB.

### Every number: Galaxy A20
Measured 2026-12-25 02:31 (Crabaret) and 2026-12-25 02:26 (Jellyfin). Times in milliseconds.

| Request | Crabaret: middle | 95 of 100 | slowest | bytes | Jellyfin: middle | 95 of 100 | slowest | bytes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Server information | 0.9 | 1.31 | 1.46 | 206 | 29.58 | 57.79 | 59.28 | 209 |
| Libraries | 0.9 | 1.34 | 1.5 | 1,163 | 143.47 | 170.56 | 171.02 | 1,360 |
| Home: continue watching | 0.5 | 0.73 | 0.84 | 685 | 154.47 | 193.38 | 196.07 | 48 |
| Home: newest | 0.88 | 1.12 | 1.45 | 4,219 | 110.91 | 118.66 | 145.18 | 10,452 |
| List of 10 films | 1.88 | 2.1 | 3.54 | 6,308 | 164.1 | 191.79 | 193.54 | 8,771 |
| Search | 1.57 | 1.82 | 3.06 | 4,362 | 195.78 | 197.56 | 220.2 | 8,843 |
| One film | 1.26 | 1.51 | 1.77 | 4,080 | 108.31 | 144.81 | 148.87 | 4,863 |
| Ready to play | 1.16 | 1.5 | 2.0 | 1,870 | 94.5 | 129.16 | 130.11 | 2,158 |
| Poster | 5.04 | 7.83 | 9.96 | 238,185 | 90.26 | 98.45 | 100.58 | 54,917 |

| | Unit | Crabaret | Jellyfin in HomeDroid |
| --- | --- | ---: | ---: |
| Memory, app closed | MB | 85.5 | 375.1 |
| Memory after the requests | MB | 86.7 | 374.0 |
| Memory with 10 simulated viewers | MB | 96.8 | 376.8 |
| Processor when idle | % of one core | 0.0 | 0.19 |
| Processor time per request | ms | 1.18 | 138.13 |
| One viewer, as fast as possible | MB/s | 200.3 | 41.6 |
| One viewer: first byte after | ms | 4.4 | 423.2 |
| One viewer: processor time per GB | s | 6.49 | 58.88 |
| 10 simulated viewers: slowest first byte | ms | 65.3 | 388.0 |
| 10 simulated viewers: furthest behind | s | 0.01 | 0.33 |
| 10 simulated viewers: processor time per GB | s | 14.43 | 86.54 |
| Processes |  | 2 | 8 |
| App size | MB | 11.6 | 52.3 |
| Battery temperature at the end | °C | 33.2 | 32.3 |

Memory by program: Crabaret: `com.crabaret.hub` 81.5 MB, `libmedia_server.so` 3.8 MB; Jellyfin: `setsid` 2.4 MB, `libsshd.so` 6.5 MB, `libcaddy.so` 33.0 MB, `libproot.so` 1.1 MB, `jellyfin` 290.3 MB, `dev.homedroid` 41.8 MB.


## Found a mistake?

If something here is unfair to Jellyfin or wrong, it should be corrected. [Source and licence](../README.md#the-parts) says where to report it.
