# AGENTS.md

Notes for AI agents working in this repo: a host-side research + development
bench for the **HiHope NearLink_DK_WS63E** (WS63E SoC; Wi-Fi 6 / BLE 5.2 /
SparkLink LE combo, plus radar motion sensing).

- `examples/` — board samples named `NN_<name>`; `install.sh` copies them into
  the SDK sample tree (prefix stripped) and registers them. See
  [`examples/README.md`](examples/README.md).
- `notes/` — **canonical research**. Board specs, peripheral/demo inventory,
  verified Linux environment, OpenHarmony route, resource links. Start at
  [`notes/README.md`](notes/README.md).
- `sdk/` — vendored `HiSpark/fbb_ws63` checkout (~1.9 GB), **git-ignored**;
  it is its own git repo. Never commit it; clone/update with git.
- Root `README.md` — project overview and quick start.

Deep research lives in `notes/`; this file only records what is specific to
working here and the non-obvious traps.

---

## 1. Environment (this machine)

Omarchy/Arch, x86_64. Toolchain is managed by FBB under `~/.hs-fbb`; nothing is
project-local except the SDK checkout.

```bash
curl -fsSL https://dl.hispark.hisilicon.com/bootstrap.sh | sh -- --chips ws63   # one-time
fbb -V        # 1.3.0
fbb doctor    # all checks passed
```

| Thing | Path / version |
| --- | --- |
| `fbb` CLI | `~/.local/bin/fbb` (uv tool) |
| build Python | `~/.hs-fbb/venv` (managed CPython 3.12.10) |
| target compiler | `~/.hs-fbb/tools/hcc/7.3.0-20240618` (`riscv32-linux-musl-gcc`) |
| flasher | `~/.hs-fbb/tools/hs-flash/26.09.1/hsflash` |
| ccache | `~/.hs-fbb/tools/ccache/4.13.6` |
| SDK | `~/Work/nearlink_dk_ws63e/sdk` (master, clone into `src/` for all commands) |

Build from `sdk/src`, never the repo root.

### Traps that will bite you

| Trap | Reality |
| --- | --- |
| Two CH340 adapters on this desk | `/dev/ttyUSB1` is the **WS63E**; `/dev/ttyUSB0` is an unrelated USB-UART. Flashing the wrong node yields `Shakehand failed, The board does not respond`, or a silent monitor. Identify physically (below) before flashing. |
| `--manual-reset` | Not needed; `fbb flash` default auto-reset works on this board. Manual mode waits for a button press that this board's reset doesn't map to. |
| System `python3` is 3.15 | Do **not** pip-install into it. Use `fbb`'s managed env (`fbb run python ...`, `~/.hs-fbb/venv/bin/python`). The SDK pins kconfiglib 14.1.0, which the build venv provides. |
| Paths with spaces/non-ASCII | Avoid for SDK/build dirs; official requirement. |
| `build.py` vs `fbb` | Always prefer `fbb build/config/menuconfig`. Raw `python build.py …` works but bypasses env activation. |
| Vendor demos | `vendor/HiHope_NearLink_DK_WS63E_V03/demo/*` are source drops: copy into `src/application/samples/peripheral/<name>` and register in its `CMakeLists.txt`/`Kconfig`. Generic samples under `src/application/samples/` build directly. |
| Sample registration | The CMake `add_subdirectory_if_exist(...)` block must be **before** the peripheral CMakeLists' final `set(SOURCES "${SOURCES}" PARENT_SCOPE)` line; after it the source is silently dropped. `examples/install.sh` handles this. |
| Git LFS | Only two Matter-target `.a` files use it; not needed for `ws63-liteos-app`. `git-lfs` isn't installed. |
| Radar | Needs Wi-Fi started (STA/AP) and, for sane results, the external IPEX radar antenna (kit may not include one). |

## 2. Build / flash / monitor

```bash
cd ~/Work/nearlink_dk_ws63e/sdk/src

# config
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_ENABLE=y
fbb config --target ws63-liteos-app unset CONFIG_ENABLE_BT_SAMPLE
fbb config --target ws63-liteos-app set CONFIG_ENABLE_PERIPHERAL_SAMPLE=y
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_SUPPORT_HELLOWORLD=y
fbb menuconfig ws63-liteos-app            # interactive alternative

# build
fbb build --clean ws63-liteos-app         # ~37 s clean here
fbb build ws63-liteos-app                 # incremental

# artifacts
#   output/ws63/acore/ws63-liteos-app/ws63-liteos-app.elf
#   output/ws63/fwpkg/ws63-liteos-app/ws63-liteos-app_all.fwpkg
#   output/ws63/fwpkg/ws63-liteos-app/ws63-liteos-app_load_only.fwpkg
```

Flash + verify:

```bash
fbb flash ws63-liteos-app --port /dev/ttyUSB1 --baud 921600
# -> [fbb] flash OK: 7 section(s)   (~33 s)
fbb monitor --chip ws63 --port /dev/ttyUSB1 --baud 115200
# -> repeating "hello world" at ~1 Hz
```

Daily iteration can use `--load-only` (application image only, keeps bootloader).
Direct flasher form (subcommand first!): `hsflash write -c ws63 -p /dev/ttyUSB1
-b 921600 --before-reset --after-reset -f <file>.fwpkg`.
Fallbacks if hsflash misbehaves: AUR `ws63flash-git`, or `fbb flash
--json-summary` for scripting.

### Identifying the board's serial port (do this after any re-plug)

```bash
ls /dev/ttyUSB*                      # both adapters look identical via lsusb/hsflash
# watch while unplugging/replugging the WS63E:
for i in $(seq 1 24); do printf "%s %s\n" "$(date +%T)" "$(ls /dev/ttyUSB* | tr '\n' ' ')"; sleep 2; done
udevadm info -q property -n /dev/ttyUSB1 | grep -E 'ID_VENDOR_ID|ID_MODEL_ID|DEVPATH'
```

Known mapping (this desk): `ttyUSB1` = WS63E (`1a86:7522`, path `…/usb1/1-8`);
`ttyUSB0` = unrelated (`1a86:7523`, path `…/1-1.2`). USB paths change if the
cable moves to another port, so re-verify rather than trusting the node number
blindly.

## 3. Repo rules

- **Never** `git add sdk/` — it is ignored by design (embedded repo, huge).
- Commit only `notes/`, `README.md`, `AGENTS.md`, `.gitignore` and any
  user-authored sources added later.
- Flash only when the user expects it: flashing overwrites the board's current
  firmware. Ask before the first flash of a session unless the user has already
  said "go ahead".

## 4. References

See [`notes/resources.md`](notes/resources.md) for the full link list. Key ones:
[WS63 developer center](https://docs.hisilicon.com/projects/fbb_ws63/master/),
[fbb_ws63 repo](https://gitcode.com/HiSpark/fbb_ws63),
[board intro / schematics](https://docs.hisilicon.com/projects/fbb_ws63/master/get-started/board-introduction.html).
