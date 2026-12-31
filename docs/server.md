# Server for a NAS

English | [简体中文](server.zh-CN.md) | [Back to README](../README.md)

A small program for a NAS or any computer that is always on. Your Mac or phone sends it links, and it downloads them to its own disk, even while the Mac is off. It handles ordinary files and videos from sites that yt-dlp supports, but not torrents, live recording or files that need your browser's sign-in.

The Docker files haven't been tried on a real NAS yet. Reports are welcome.

## Install with Docker

1. Get the source code on the NAS: `git clone https://github.com/letianshi/download-manager.git`, or download it as a ZIP from GitHub.
2. In `Server/compose.yml`, change `./downloads` to the folder you want. Create that folder and the `data` folder next to the file, and set `user` to the numbers that `id` shows for your account.
3. Run this in the project folder:

```bash
docker compose -f Server/compose.yml up -d --build
```

4. Show the address:

```bash
docker compose -f Server/compose.yml logs
```

## Install without Docker

You need Python 3.10 or later and FFmpeg. In the project folder:

```bash
python3 -m pip install --no-deps --require-hashes -r requirements.txt
```

```bash
DMS_DIR=/path/to/downloads DMS_DATA=/path/to/data python3 Server/server.py
```

To keep it running after a restart, start it from your NAS's task scheduler or from systemd.

## Connect

The program prints an address like `http://NAS-ADDRESS:47822/#…`. Replace `NAS-ADDRESS` with the IP address of the NAS.

- **Mac:** choose Downloads → Phone and other devices → Download on a NAS…, paste the address and click OK. To hand over a download you already have, right-click it and choose Send to NAS.
- **Phone:** open the address in the browser. The page appears in the browser's language.

The part after `#` is the key. Whoever has it can see, add and remove downloads. Removing one deletes its unfinished parts, never a finished file. To change the key, stop the program, delete `key` in the data folder and start it again.

## Settings

| Variable | Meaning | Default |
| --- | --- | --- |
| `DMS_DIR` | Folder for finished files | `downloads` |
| `DMS_DATA` | Folder for the key and the list | `data` |
| `DMS_PORT` | Port | `47822` |
| `DMS_LIMIT` | Downloads at the same time, 1 to 8 | `3` |

## Safety

Requests are signed with the key, and each signature works only once. The connection isn't encrypted, so others on the same network may see file names and links. **Don't open the port to the internet.** To reach the NAS from outside, use a VPN.

The clocks of both devices must agree within five minutes.

Anyone with the key can have the NAS open addresses in your home network, just as you can in a browser there.

## Update

Get the new source code and run the same command again. The list and the key stay in the data folder. The Docker image keeps its version of yt-dlp until you build it again.
