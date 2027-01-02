# Crabaret and Jellyfin

[All pages](index.md)

Crabaret exists because of Jellyfin. The web app is Jellyfin's, heavily redesigned. The server is new, written in Rust, and follows Jellyfin's API so that existing apps work. Crabaret is a separate project. The Jellyfin team did not make it and does not endorse it.

**Choose Jellyfin** if you want music, live TV or plugins, need apps for your TV, or want software that has been tested for years. **Look at Crabaret** if you want a small server with a new interface for films, series and your own videos, on a computer, in Docker or as an app on an Android phone, and do not mind an early version.

## What Jellyfin does better

- Music, photos, books, live TV, collections and playlists
- Pictures made from a video, for videos that have no picture file
- Joining a film or video that lies in several files, and putting versions of one together
- Plugins, and watching together
- Converting many more kinds of film, such as AV1, VP9 and MPEG-2, and in more than 720p
- Converting with video chips and graphics cards, and several films at once on a small computer
- Adjusting the colours of HDR films, and drawing subtitles into the picture
- Keeping more than two sound channels when it converts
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
| Home videos, music videos and mixed libraries | From 0.6.0, with less than Jellyfin. [The differences](#home-videos-music-videos-and-mixed-libraries) | Yes |
| DASH and HLS films in the library | Listed like other films | These file types are not listed as videos |
| Heat and battery of a phone | Pauses when too hot or nearly empty | Not part of a server made for computers |
| Settings | One list for your own and the server's | Your own settings and the server's dashboard are separate |
| Files on a computer or in a container | Sent as they are, or converted with the [converter](converter.md) when needed: sound, and H.264 and HEVC pictures to 720p at most, on the processor only | Picture and sound are converted when needed, also with graphics cards |
| Converted films | Converted pictures are kept, so the same part is not converted twice | Converted pieces are deleted when the viewing ends |
| A server too slow for a size | Measures its speed and gives the next smaller size | Reports the speed; the size stays as the player asked |
| FFmpeg, the program that converts on a computer | A small one comes with the Docker image and the Windows and Linux packages | Comes with the server |

Checked against Jellyfin's source code (13.0.0, not released yet) in December 2026.

## Home videos, music videos and mixed libraries

[Kinds of library](kinds.md) says how these work, from version 0.6.0. They were made to behave as in Jellyfin. What Jellyfin does was read from its source code. Nothing was compared with a running Jellyfin.

Where Jellyfin does more:

- It makes pictures for videos that have none. Crabaret takes pictures only from files beside the videos, in `.jpg`, `.png` or `.webp`.
- It can show photos. Crabaret shows videos only.
- It joins files in parts into one video.
- It reads artist and date from more kinds of file, such as WebM and AVI. Crabaret reads MP4, MOV and MKV.
- It has artist lists, music genres, playlists and collections.
- In a mixed library it also finds series that lie deeper than the top folder.
- It makes a DVD folder into a video.

Where Crabaret does something else:

- Two music videos in one folder, such as `Artist B - One` and `Artist B - Two`, stay two. By its source, Jellyfin would make them one video with two versions.
- A mixed library never holds loose videos that are neither film nor series. Jellyfin can.
- In a music video library, a folder directly in the library with a name such as `Clips` and one video in it is replaced by the video. Jellyfin keeps the folder.
- Folders are shown six levels deep.
- Files with names ending in words such as `-scene` or `-short` are left out.
- A file called `.ignore` hides its whole folder.
- A folder is sorted as new as the newest video in it. Jellyfin uses the folder's own date.
- On the home screen, Crabaret shows home videos on wide cards and mixed libraries as posters. Jellyfin's older home screen uses square cards for home videos and wide cards for mixed libraries.
- In Crabaret for Android, a mixed library is one list of films and series, not folder by folder. There are no Suggestions, Playlists or Collections tabs.

## The measurements

**This compares two ways of running a server on a phone, not two servers in general.** HomeDroid runs Jellyfin inside a small Linux system with a helper (proot) that slows every file and network operation. Jellyfin on a normal computer does not carry that burden and was not part of this test. Both measurements below used HomeDroid 1.2.0. Newer versions exist (2.1.1 on 27 December 2026), and they may be faster or slower.

We also asked whether HomeDroid slows Crabaret itself. On a Galaxy A20e, with small requests only (such as the list of films), we saw no clear difference between the Crabaret app and Crabaret inside HomeDroid (2.1.0), in two full runs. A first try broke off when requests to the one in HomeDroid failed, and we do not know why.

### 27 December 2026: Galaxy S20 FE

This is the better of our two measurements. Both servers had the same library, two free short films (Big Buck Bunny and Caminandes: Gran Dillama). Each server ran three times, and a program took the numbers.

The phone was a Galaxy S20 FE (Android 13). We measured Crabaret Server 0.4.2 (a test build of the same code) and Jellyfin 10.11.11 in HomeDroid. A laptop asked for pages and played the films over Wi-Fi.

Each cell shows the middle value of 3 runs, then the lowest and highest in brackets. Three runs are few. We planned 6, and did 3 to save time. So we call a difference "clear" only when it is large and the two ranges are far apart. The full file says "too few runs" in every row that compares the two servers, because the program names no better server below 6 runs.

| | Crabaret | Jellyfin in HomeDroid | What it shows |
| --- | ---: | ---: | --- |
| From start until it answers about the films | 0.75 s (0.67 to 0.82) | 80 s (57 to 92) | Crabaret, clear |
| Memory at rest | 116 MB (111 to 134) | 340 MB (317 to 344) | Crabaret, clear |
| Memory with the app open | 171 MB (154 to 178) | 382 MB (378 to 385) | Crabaret, clear |
| Memory after playing films | 169 MB (123 to 171) | 420 MB (375 to 455) | Crabaret, clear |
| Fall in the phone's free memory at rest | 262 MB (143 to 531) | 282 MB (186 to 400) | No clear difference |
| List of films, over Wi-Fi | 2.9 ms (2.6 to 3.2) | 88 ms (69 to 90) | Crabaret, clear |
| Search, over Wi-Fi | 3.2 ms (2.9 to 3.7) | 89 ms (69 to 91) | Crabaret, clear |
| Details of one film, over Wi-Fi | 4.5 ms (3.7 to 4.7) | 61 ms (50 to 65) | Crabaret, clear |
| Getting ready to play, over Wi-Fi | 3.5 ms (3.3 to 3.9) | 56 ms (43 to 57) | Crabaret, clear |
| Processor time per request | 0.64 ms (0.57 to 0.64) | 91 ms (78 to 94) | Crabaret, clear |
| Server's processor use at rest (of one core) | 0.23% (0.17 to 0.30) | 0.17% (0.16 to 0.17) | No clear difference |
| Server's processor use while one film plays (of one core) | 4.0% (2.7 to 4.1) | 45% (43 to 46) | Crabaret, clear |
| From pressing Play until the film starts | 1.3 s (1.2 to 1.9) | 2.2 s (2.2 to 2.5) | Crabaret lower, but the ranges are not far apart |
| One jump within the film | 0.41 s (0.41 to 0.47) | 0.20 s (0.17 to 0.26) | Jellyfin lower here. See below |
| Pictures dropped with 4 players at once | 6 (2 to 237) | 0 (0 to 1) | Jellyfin better |
| Most players without a pause (8 was the most tried) | 8 (4 to 8) | 8 (8 to 8) | No clear difference |
| Simulated viewers at 8 Mbit/s without falling behind | 6 (6 to 8) | 6 (6 to 10) | No clear difference |
| Highest total speed sent to the simulated viewers | 8.0 MB/s (7.4 to 8.0) | 7.6 MB/s (6.8 to 9.7) | No clear difference |
| First byte of a film, one simulated viewer | 11 ms (9 to 14) | 86 ms (51 to 88) | Crabaret, clear |

#### How to read it

- Both servers sent the films as they were. Nothing was converted.
- With only two films, lists and search answers are short. A large library was not tested here.
- **Wi-Fi was probably the limit for sending films.** The simulated viewers came close to the speed of the Wi-Fi with both servers: in the middle, 94% of it. Before each run, without a server, we measured 8.5 MB/s (6.6 to 9.9) in Crabaret's runs and 9.25 MB/s (8.1 to 9.6) in Jellyfin's. The ranges overlap. The simulated viewers were a program on the laptop that read a film at the speed of a viewer.
- The players were real browser windows on the laptop, each using that server's own web app. **The laptop was busier with Crabaret.** While one film played, its processor was 33% busy (31 to 40) with Crabaret and 16% (13 to 16) with Jellyfin. We have not looked for the cause. With several players the laptop was often the limit.
- The clock for Crabaret started when its app was opened. For Jellyfin it started when "Start server" was pressed in HomeDroid. Jellyfin gave a first answer of some kind after 2.1 s (1.7 to 2.2), but could not yet answer about the films.
- Memory counts everything that belongs to each app. For Crabaret this includes Android's part that draws the app's screen (WebView, about 56 MB at rest), which the list of 25 December did not show. For Jellyfin it includes all of HomeDroid.
- We also ran each server while the phone's screen was recorded: 3 times for Jellyfin, but only 2 for Crabaret. The table leaves these runs out, because recording made the laptop very busy. They are in the full file. There, Jellyfin started in 53 s (50 to 56), and the jump took 0.20 s (0.18 to 0.21) with Crabaret and 0.23 s (0.21 to 0.26) with Jellyfin.
- **8 runs were spoiled, all of them Crabaret runs.** In 2, other apps on the phone used the processor. In 3, the laptop was too busy. In 3, the web page did not open in time, because it waited for a script from Google (changed in 0.4.3). Spoiled runs were done again, except the last one: it was also lost because the phone left the Wi-Fi, and we stopped there.
- We changed rules during the day, the same for both servers. Most importantly, after 3 counted runs the laptop was allowed to be 85% busy while it played a film, not 70%. Those 3 runs also met the old limit.
- The phone was plugged in and warm (38 to 42 °C), and we did not wait for it to cool down. In most runs Android had lowered the top speed of some processor cores. This happened with both servers.
- **Battery use was not measured.**

The full results are [one text file](data/benchmark-2026-12-27-s20fe.txt), with every number of both kinds of runs.

#### Jumping within a film

In the table above, a jump took longer with Crabaret. That was one jump in each run, through each server's own web app, and the runs with recording showed the opposite. So on 28 December we compared again on a Galaxy A20e, in a different setup: **both servers ran inside HomeDroid 2.1.0**, with Crabaret 0.4.3. Both sent the same 62 MB file to the same bare player. Over 20 jumps each, in 2 runs of 10, the middle value was 804 ms for Crabaret and 937 ms for Jellyfin. The wait for the server itself was 24 ms against 136 ms in the middle (the longest waits were 337 and 272 ms). This test did not include the web apps' own part of a jump, and it was not done on the S20 FE.

### 25 December 2026: the earlier, rougher measurement

On 25 December 2026 we ran both servers on two phones, one full run each, with libraries that were not the same. Jellyfin 10.11.11 ran in HomeDroid 1.2.0, the usual way to have it on a phone. Only one server ran at a time, and background apps were cleared before each test.

#### Galaxy S20 FE (Android 13)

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

#### Galaxy A20e (Android 11, 3 GB of memory)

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

#### How to read it

- The first number is the usual case. 95 of 100 requests were faster than the number in brackets.
- Requests were made on the phone itself, so Wi-Fi is not included. Over Wi-Fi people wait for the network as well.
- **The 10 viewers were simulated.** A test program on the phone itself read the film at the speed of 10 viewers, without Wi-Fi and without 10 real devices.
- **One full run for each server and phone.** Only the start of Jellyfin was timed three times. Another run may give somewhat different numbers.
- HomeDroid 1.2.0 was used. Version 2.0.2 was already out on 24 December 2026, and may be faster or slower.
- Both could serve the 10 simulated viewers at 8 Mbit/s without falling behind (Jellyfin at most 0.3 s). While a film plays, nobody would notice a difference. Starting, browsing and the memory left for other apps are where it can be felt.
- HomeDroid is more than a media server. Its own dashboard, SSH and web hosting are part of its memory (about 90 MB).
- The libraries were not the same. On the S20 FE Crabaret had 5 films and 45 episodes, and Jellyfin 2 films, which is easier for Jellyfin. On the A20e both had the same 13 folders, which Jellyfin showed as 36 films, because it lists the loose pieces of DASH and HLS films.
- Crabaret's requests were made 100 times each, Jellyfin's 25 times, because 100 took too long.
- Posters are left out of the first tables. Crabaret sent the original (238 KB), Jellyfin a smaller copy (55 KB).
- The time Jellyfin needs to start was taken by hand, from pressing "Start server" in HomeDroid until Jellyfin answered: 75.2, 84 and 84 seconds on the S20 FE, and 64.7, 64.8 and 63.0 seconds on the A20e. One more try on the S20 FE was given up because the timer's limit was too short.
- **Battery use was not measured.** We do not claim that Crabaret uses less power.

### On a laptop, without HomeDroid

| | Crabaret | Jellyfin |
| --- | --- | --- |
| Memory after starting | 11 MB, with 43 titles | 287 MB, with an empty library |
| Time until it answers | 0.04 seconds | 6 to 11 seconds |

Both ran on the same laptop. The Jellyfin was a development build and the laptop was busy, so a released version may do better. These numbers do not describe the container image.

## Every number

The results of 27 December are in [one text file](data/benchmark-2026-12-27-s20fe.txt). The results of 25 December are files you can download: [Crabaret on the S20 FE](data/crabaret-s20fe.json), [Jellyfin on the S20 FE](data/jellyfin-s20fe.json), [Crabaret on the A20e](data/crabaret-a20.json), [Jellyfin on the A20e](data/jellyfin-a20.json). The test program of 25 December is `scripts/bench/bench.py` in the server's source code. "Middle" is the median: half of the requests were faster.

### Every number of 25 December: Galaxy S20 FE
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

### Every number of 25 December: Galaxy A20e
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
