# Privacy

[All pages](index.md)

Crabaret has no account, no advertising and no statistics about you. The project does not run a server that your server talks to.

## What stays at home

The server keeps these in its data folder:

- usernames, display names and, if given, email addresses
- profile pictures, if given
- passwords as a hash (Argon2), which cannot be read back
- progress, favourites and watched marks
- which devices signed in, when, and recent activity such as who started which film
- settings, and downloaded posters and descriptions

Administrators can see who watches what, and from which device.

## What goes to The Movie Database

**Without a key: nothing.** With your own key, for each film or series that has no poster or no description beside it, the server sends to `api.themoviedb.org`:

- the title and, if known, the year
- or its number in The Movie Database, if an `.nfo` file gives it
- the season numbers you have
- your key

When an administrator uses **Identify**, the server also sends the name, year or number they type. The pictures in the results come through your server too, so the browser itself asks The Movie Database nothing.

Pictures are fetched from `image.tmdb.org`. As with any web page, The Movie Database also sees the internet address of your home. It does not receive file names, your users, or what you watch. But a title is taken from the file or folder name, so a private name would be sent too.

What is found is kept, and not asked for again. A title that was not found is asked for again after a week. To stop it, delete the key. The server never shows the key again after you saved it. On a phone it is stored encrypted, with the help of Android’s Keystore. On a computer or in a container it is stored in `config.json`, which only its owner can read, but it is not encrypted.

This product uses the TMDB API but is not endorsed or certified by TMDB.

## What the web app loads from outside

One thing. In Chrome, Edge, Opera and browsers based on them, the web app loads a script from Google for Chromecast, `cast_sender.js` from `www.gstatic.com`. Google then sees the internet address of your home and which browser you use, but not your films or users. This comes with Jellyfin’s web app and has not been taken out yet. In our test in Chromium, it was the only outside address the web app asked for.

## What goes to GitHub

**Once a day the server looks whether there is a newer version** (from version 0.3.0). It asks GitHub for one small file, the same for everybody. As with any web page, GitHub sees the internet address of your home and the time. The server sends nothing about itself, about you or about your films.

After version 0.6.2 the [converter](converter.md) comes with the Docker image and the Windows and Linux packages, and nothing is downloaded for it. When an administrator presses **Install** for one (older versions, or if the included one is missing), the server downloads it from GitHub. GitHub sees the internet address of your home, the time and which file was asked for, and so which kind of system you have.

When you press **Download and install** in the Crabaret Server app, the phone also gets the app file from GitHub. Nothing is installed without your press.

To stop the daily look, turn off **Look for updates once a day** in Settings, General, or in the phone app under Phone options, Updates. **Check now** still asks when you press it.

## Other apps

An app that you connect has rules of its own.

## This website

No cookies, no trackers, and nothing loaded from elsewhere. When the top bar shows a number of GitHub stars, it was written into the pages when the site was made. Your browser does not ask GitHub for it. Whoever hosts the site can see visits in its log, as with every website.
