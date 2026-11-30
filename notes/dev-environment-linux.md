# Dev Environment on This Machine (Omarchy / Arch Linux, x86_64)

Verified 2026-11-30. Host: Omarchy 4.5.0, kernel 7.2.15-4-omarchy, 16 cores, 62 GB RAM, ~182 GB free on `/home`.

Official HiSilicon docs only describe Ubuntu/Windows/WSL. The FBB CLI bootstrap is distro-agnostic and works on Arch. Everything below was actually executed.

## 1. Prerequisites already present

| Tool | Version / note |
| --- | --- |
| git | present |
| cmake | 4.4.4 (system; SDK requires ≥ 3.14.1) |
| ninja | 1.13.2 |
| gcc | 16.2.1 (not used for target build; hcc is used) |
| python3 | 3.15.2 system — **not used**; fbb installs its own managed 3.12.10 |
| uv | already installed via mise |
| yay | present (AUR) |
| sudo | password required (no passwordless sudo) |

Optional but useful (not installed, install with your password):

```bash
sudo pacman -S minicom        # or picocom / screen for the serial console
sudo pacman -S usbutils       # lsusb
```

Serial port permission: device is `root:uucp 0660`; user `david` is in group `uucp`, so no udev rule or sudo needed to read/write `/dev/ttyUSB*`.

## 2. One-shot bootstrap (installs CLI + toolchain)

```bash
curl -fsSL https://dl.hispark.hisilicon.com/bootstrap.sh | sh -- --chips ws63
```

What it does:

1. Downloads `uv` (from Hispark OBS mirror, `~/.local/bin`).
2. Installs managed Python 3.12.10 (`~/.local/share/uv/python/...`) and `fbb` as a uv tool → `~/.local/bin/fbb`.
3. Runs `fbb setup --targets ws63`, which downloads into `~/.hs-fbb`:
   - `hcc 7.3.0-20240618` (HiSilicon compiler collection, provides `riscv32-linux-musl-gcc`)
   - `ccache 4.13.6`
   - `hs-flash 26.09.1` (UART/DFU flasher)
   - build venv `~/.hs-fbb/venv` with cmake, ninja, kconfiglib 14.1.0, pycparser, numpy, opencv-python, pillow, pyserial, etc.

Layout on this machine:

```
~/.local/bin/fbb                     # CLI entry point
~/.local/share/uv/tools/hs-fbb-cli/  # fbb tool env
~/.hs-fbb/venv                       # build Python (3.12.10)
~/.hs-fbb/tools/hcc/7.3.0-20240618   # target toolchain
~/.hs-flash -> ~/.hs-fbb/tools/hs-flash/26.09.1/hsflash
~/hispark                            # FBB_SDK_ROOT (empty; we clone manually)
```

`fbb` resolves on login/interactive PATH here (`bash -lc 'command -v fbb'` succeeds). If not, add `export PATH="$HOME/.local/bin:$PATH"` to your shell rc.

Verify:

```bash
fbb -V          # fbb 1.3.0 (SDK needs >= 1.1.0)
fbb doctor      # all checks passed
fbb describe --json
```

`fbb doctor` reported: ninja on PATH, `riscv32-linux-musl-gcc` on PATH, hcc matches the SDK pin `7.3.0-20240618`, hs-flash present, all Python modules importable.

## 3. Get the SDK

Manual clone (used here; repo checkout ~1.5 GB including `.git` 365 MB):

```bash
cd ~/Work/nearlink_dk_ws63e
GIT_LFS_SKIP_SMUDGE=1 git clone --depth 1 https://gitcode.com/HiSpark/fbb_ws63.git sdk
```

Two files are tracked with Git LFS (`src/protocol/wifi/ws63-liteos-matter/libwifi_driver_hmac.a`, `libwpa_supplicant.a`, both currently 133-byte pointer stubs). They are only needed for the **Matter** target, not for `ws63-liteos-app`; the Hello World build above succeeded without them. If you later build Matter, install git-lfs and run:

```bash
sudo pacman -S git-lfs && git lfs install
cd ~/Work/nearlink_dk_ws63e/sdk && git lfs pull
```

Alternative managed install: `fbb sdk install ws63` puts the checkout under `~/hispark`.

SDK source root used by every command below: `~/Work/nearlink_dk_ws63e/sdk/src` (must be `src`, not the repo root).

## 4. Configure Kconfig options

Interactive menu:

```bash
cd ~/Work/nearlink_dk_ws63e/sdk/src
fbb menuconfig ws63-liteos-app
```

Scriptable (recommended, choice-safe):

```bash
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_ENABLE=y
fbb config --target ws63-liteos-app unset CONFIG_ENABLE_BT_SAMPLE
fbb config --target ws63-liteos-app set CONFIG_ENABLE_PERIPHERAL_SAMPLE=y
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_SUPPORT_HELLOWORLD=y

# read back
fbb config --target ws63-liteos-app get CONFIG_SAMPLE_SUPPORT_HELLOWORLD   # -> y
```

Config file written: `sdk/src/build/config/target_config/ws63/menuconfig/acore/ws63_liteos_app.config`. Do not hand-edit; use `fbb config`.

Save a minimal defconfig: `fbb save-defconfig`.

## 5. Build

```bash
cd ~/Work/nearlink_dk_ws63e/sdk/src

fbb build --clean ws63-liteos-app     # clean build; first build ~37 s on this host
fbb build ws63-liteos-app             # incremental afterwards
fbb build --help                      # supports -j N, --json-summary, extra args forwarded to build.py
```

Raw `build.py` equivalents (from vendor docs):

```bash
python build.py ws63-liteos-app            # incremental
python build.py -c ws63-liteos-app         # clean rebuild
python build.py -c ws63-liteos-app menuconfig
```

For parallel builds with build.py directly, set before building:

```bash
export CMAKE_BUILD_PARALLEL_LEVEL=$(nproc)
export MAKEFLAGS="-j$(nproc)"
```

Build log tail looked like:

```
######### Build target:ws63_liteos_app success
ws63-liteos-app takes 34.17 s
generate_efuse_bin done!
packet success!
```

Outputs (verified):

```
sdk/src/output/ws63/acore/ws63-liteos-app/ws63-liteos-app.elf          (~17 MB)
sdk/src/output/ws63/fwpkg/ws63-liteos-app/ws63-liteos-app_all.fwpkg    (~1.46 MB, full image incl. bootloader)
sdk/src/output/ws63/fwpkg/ws63-liteos-app/ws63-liteos-app_load_only.fwpkg (~1.33 MB, application only)
```

Useful analysis: `fbb size ws63-liteos-app`, `fbb addr2line ...` for crash addresses.

### Building a HiHope vendor demo

Vendor demos are not wired into the default build. Copy the demo into the sample tree and register it (see `vendor/HiHope_NearLink_DK_WS63E_V03/doc/星闪实验指导手册.md`, each demo's step list):

```bash
cp -r vendor/HiHope_NearLink_DK_WS63E_V03/demo/radar_led \
      src/application/samples/peripheral/radar_led
# then add an entry in src/application/samples/peripheral/CMakeLists.txt
# and in src/application/samples/peripheral/Kconfig, plus the demo's Kconfig
```

Then set the matching `CONFIG_SAMPLE_SUPPORT_*` option (list in `board.md`) and build. The generic samples under `src/application/samples/` (blinky, uart, spi, i2c, pwm, ...) are already integrated — prefer them where they match.

## 6. Serial port / flashing

Port detection — **this host has two CH340 ports**; identify the WS63E physically before flashing:

```bash
ls /dev/ttyUSB* /dev/ttyACM*
~/.hs-fbb/tools/hs-flash/26.09.1/hsflash list serial
# unplug the board, re-run ls, note which node vanished, plug it back
for i in $(seq 1 24); do printf "%s %s\n" "$(date +%T)" "$(ls /dev/ttyUSB* | tr '\n' ' ')"; sleep 2; done
```

Current mapping (confirmed by unplug/replug):

| Node | Device |
| --- | --- |
| `/dev/ttyUSB1` | **WS63E** — QinHeng CH340 `1a86:7522`, USB path `…/usb1/1-8`, driver `ch341` |
| `/dev/ttyUSB0` | unrelated USB-UART that stays plugged in (`1a86:7523`, path `…/1-1.2`) — **not the board** |

The first `--manual-reset` attempt failed with `Shakehand failed` because it was pointed at `/dev/ttyUSB0`.

Flash (verified 2026-11-30; auto reset, full image):

```bash
cd ~/Work/nearlink_dk_ws63e/sdk/src
fbb flash ws63-liteos-app --port /dev/ttyUSB1 --baud 921600
# result: [fbb] flash OK: 7 section(s)   (~33 s)
```

Default auto-reset toggles the CH340 control lines and works on this board, so `--manual-reset` / pressing RST is unnecessary. If the handshake ever fails, power-cycle the board and retry once before changing options.

Application-only reflash (safer for daily iteration):

```bash
fbb flash ws63-liteos-app --port /dev/ttyUSB1 --baud 921600 --load-only
```

Chain monitor after a successful flash:

```bash
fbb flash ws63-liteos-app --port /dev/ttyUSB1 --then-monitor
```

Direct `hsflash` usage (no fbb). Note the subcommand-first form; global flags before `write` make hsflash print help instead of running:

```bash
H=~/.hs-fbb/tools/hs-flash/26.09.1/hsflash
$H list serial
$H parse -f <file>.fwpkg                       # inspect image table without a device
$H write -c ws63 -p /dev/ttyUSB1 -b 921600 --before-reset --after-reset -f <file>.fwpkg
```

Fallback / community tool (unofficial, reverse-engineered BurnTool): `ws63flash-git` in the AUR.

```bash
yay -S ws63flash-git          # needs sudo password; installs to /usr/local/bin
# or build from source: github.com/goodspeed34/ws63flash (autotools, CC="musl-gcc" ./configure)
sudo ws63flash -b921600 --flash /dev/ttyUSB1 <file>_all.fwpkg
```

## 7. Serial console / monitoring

```bash
fbb monitor --chip ws63 --port /dev/ttyUSB1 --baud 115200
# Ctrl+C exits; press RST to see the boot log again
```

Or a plain terminal (not installed yet):

```bash
minicom -D /dev/ttyUSB1        # 115200 8N1
picocom -b 115200 /dev/ttyUSB1
```

Verified after the flash:

```text
[fbb] monitor: /dev/ttyUSB1 @ 115200  (Ctrl+C to exit)
hello world
hello world
APP|[SYS INFO] mem: used:91072, free:275940; log: drop/all[0/0], at_recv 0.
...
```

Repeating `hello world` at ~1 Hz confirms both the firmware and the console wiring. The early silent-monitor attempts were simply the wrong port (`ttyUSB0`).

## 8. Debugging

The CLI also exposes:

```bash
fbb openocd ...     # OpenOCD for WS63
fbb gdb ...         # GDB against the target
fbb shell           # subshell with the activated build env
fbb env             # print env activation snippet
```

SWD pins: SWCLK=GPIO14, SWDIO=GPIO13.

## 9. Gotchas / troubleshooting

- Always run commands from `sdk/src`, not the repo root — several tools select the package path by cwd.
- Keep SDK/build paths free of spaces and non-ASCII characters.
- `fbb build --clean` after changing Kconfig; incremental builds may otherwise keep stale objects.
- System `python3` is 3.15; do not `pip install` kconfiglib into it. Use `fbb`'s managed env (`fbb run python ...` or `~/.hs-fbb/venv/bin/python`).
- Warnings such as `default on the choice symbol SAMPLE_SUPPORT_MESH ... will have no effect` are benign during `fbb config`.
- If `fbb` disappears from PATH in a new shell: `export PATH="$HOME/.local/bin:$PATH"` (the bootstrap's `uv tool update-shell` did not modify rc files on this machine).
- Windows-only: HiSpark Studio IDE / plugin (LiteOS route) — not usable here; use fbb on Linux or WSL2.
- Radar demo needs WiFi enabled and (for sane results) the external IPEX radar antenna.
- Full `*_all.fwpkg` reflashes bootloader/flashboot too; for normal iteration use `--load-only`.
- Wrong-port symptom: `Shakehand failed, The board does not respond` / fbb heartbeat stuck at `flashing... Ns` then `flash failed; reset the board manually`. Re-identify the node with the unplug/replug poll before retrying.
- Two CH340 adapters are common on this desk; `hsflash list serial` alone cannot tell them apart because both report `QinHeng USB Serial`.
