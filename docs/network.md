# Your network

[All pages](index.md)

## Keep it at home

**Do not open the server's port to the internet.** There is no HTTPS yet. Outside your home, passwords and films would travel in the open, and the server has not been tested against attacks.

If you need it while you are away, use a VPN into your home network. Many routers have one. This has not been tested with Crabaret.

## The address

It is the address of the device, then a colon and the port: `http://server-address:16192`. A server that was set up before 0.4.2 keeps its old port, 8096. The app shows the right address. Routers give addresses for a time only. If yours changes, look in the router's settings for a fixed or reserved address.

## How apps find it

The app calls out on the home network, on UDP port 7359, and the server answers with its address. This does not work when:

- the devices are on different networks, such as a guest Wi-Fi
- the router keeps Wi-Fi devices apart (often called client or AP isolation)
- a firewall on the computer blocks it. Open TCP 16192 (8096 on a server set up before 0.4.2) and UDP 7359 for your home network
- the server is in a container with published ports. See [Docker](install-docker.md)
- it is turned off in Settings, under General
- another server uses the port. Only one program can answer on 7359

Typing the address works in all of these cases, if the devices can reach each other.

## Wi-Fi is often the limit

On our test phone the server could send far more than the Wi-Fi could carry. Use 5 GHz if you can, and place the phone near the router.
