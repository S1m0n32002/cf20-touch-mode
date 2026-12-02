# cf20-touch-mode

KDE Plasma 6 utilities, system integration, and widgets to manage active touchscreen and stylus controller modes **eGalax EXC3104 (`0eef:c066`)** on **Panasonic Toughbook CF-20 Mk2** under Linux (with native `hid-multitouch` driver, without proprietary `eGTouchD` drivers).

## Components included

* **CLI (`/usr/bin/cf20-touch-mode`):** sets the desired mode and saves it in `/var/lib/cf20-touch-mode/mode` (automatic elevation via `pkexec` without password for users in the `wheel` group).
* **`udev` rule (`99-cf20-touch-mode.rules`):** Automatically reverts to the last saved mode on cold boot and when the screen is docked again.
* **`systemd` service (`cf20-touch-mode-resume.service`):** Restores mode when waking from standby/hibernation.
* **Rule `polkit` (`50-cf20-touch-mode.rules`):** Allows users of the `wheel` group to switch modes without password prompts.
* **KDE Plasma 6 widget (`org.kde.plasma.cf20touchmode`):** integrated into the system tray (notification area) to change modes by touch.

## Supported modes

| Command | Bytes | Description |
| :--- | :---: | :--- |
| `pen-touch` | `0x01` | Active Pen + Touch (default) |
| `pen` | `0x04` | Active Pen Only |
| `touch` | `0x00` | Capacitive touch only |
| `glove` | `0x02` | Touch with gloves |
| `water` | `0x03` | Touch resistant to water/rain |
| `restore` | — | Restore last saved mode |

## HID protocol

Commands are sent as a 64-byte *HID Output Report* on the `/dev/hidraw*` node corresponding to `VID=0eef PID=c066`:

1. **Set Mode:** `03 04 3f 65 01 <MODE> 00...`
2. Wait `115 ms`
3. **Query Status:** `03 04 3f 65 00 00 00...`
4. Wait `30 ms`
5. **Query Status:** `03 04 3f 65 00 00 00...`

## Build and Installation (Fedora/RPM)

```bash
./build-rpm.sh
sudo dnf install ./cf20-touch-mode-1.2-1.*.noarch.rpm
```
