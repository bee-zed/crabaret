# Install on a phone

[All pages](index.md)

The app is called **Crabaret Server**. It holds the whole server and the web app, and takes about 12 MB. Nothing else has to be installed on the phone. If the phone should run other services too, you can [run Crabaret inside HomeDroid](install-homedroid.md) instead.

[Download Crabaret Server](https://github.com/bee-zed/crabaret/releases/latest)

## Before you begin

- The phone needs Android 8 or newer.
- Put it on your home Wi-Fi, near the router if you can.
- Your films can be in the phone's storage or on a memory card. They stay where they are.

## Install the app

1. Get the file whose name ends in `arm64.apk`. Very old phones with a 32-bit system need the one that ends in `arm32.apk`.
2. Open it on the phone. Android asks whether this source may install apps. Allow it for this one time.

Or from a computer, with [Android's adb tool](https://developer.android.com/tools/adb) and USB debugging turned on:

```
adb install -r crabaret-server-0.6.2-arm64.apk
```

The `-r` keeps your settings when you update.

## Set it up

1. Open the app and press **Start**.
2. Under **To finish setting up**, press **Let the app read your files**. The app needs this to find your films.
3. Press **Create your user**. Choose a username without spaces, and a password of at least four characters. This user is the administrator.
4. Press **Choose a folder**, and choose the folder with your films or series.
5. The app now shows an address. Open it in a browser on any device on the same Wi-Fi.

Under **Recommended** the app also asks for:

- **Notifications**, which show that the server is running and carry a Stop button.
- **Running in the background**. Without it the phone may stop the server when the screen is off.
- On Huawei and Honor phones, a change in Android's own Settings, under Battery, App launch. This step has not been tested on a Huawei phone yet.

## Phone options

These are in the phone app only, because they belong to the phone.

| Option | What it does |
| --- | --- |
| Start when the phone starts | Starts what was running before |
| Run only while charging | Stops when unplugged, and starts again on the charger |
| Stay reachable with the screen off | Keeps answering while the phone sleeps. Uses more battery |
| Protect the battery | Pauses at 8% battery, and goes on above 15% or on the charger |
| Heat limit | Pauses when the phone reaches the limit, and goes on 4 °C below it. 45 °C as installed. You can choose 40, 50, 55 or 60 °C, or switch it off |
| Port | Change it if another app uses 16192 |
| Forgotten password | Gives a user a new password |
| Updates | Looks for a newer version, downloads it and installs it when you press the button |

Everything else is in [Settings](settings.md), which is the same in the phone app and in a browser.

## Update

From version 0.3.0 the app can update itself. Open **Phone options**, **Updates**. When there is a newer version, press **Download and install**.

1. The first time, Android asks for a permission. Press **Open settings** and allow it for Crabaret Server. Then come back and press the button again. The app may have started anew meanwhile.
2. The app downloads the file and checks that it is the right one.
3. Android asks whether to install it. The server stops for a moment and starts again. Whoever is watching is interrupted.
4. Google Play Protect may say that it has not seen the app before, and offer to scan it. That sends the app to Google. It is your choice.

Users, settings and progress stay. From an older version, download the new file yourself and open it, as described above.

## The Monitor page

It shows data sent, processor and memory use, battery level and heat over the last day, the space your folders take, and recent activity.

## A phone that is always plugged in

The app pauses at 45 °C unless you change the heat limit, which helps, but a phone that stays on its charger for months has not been tested. Keep it in the open, not under a cushion or in the sun. If the back of the phone bulges, unplug it and stop using it.
