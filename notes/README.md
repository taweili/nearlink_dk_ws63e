# NearLink_DK_WS63E — Research & Dev Environment Notes

Research compiled for the HiHope **NearLink_DK_WS63E** (a.k.a. `HiHope_NearLink_DK3863E_V03`, resold as Youyeetoo HH-D02) and the Linux development environment on this machine (Omarchy/Arch, x86_64).

## Files

| File | Contents |
| --- | --- |
| [board.md](board.md) | Board identity, SoC/module specs, onboard peripherals, demo inventory, WS63 vs WS63E differences |
| [dev-environment-linux.md](dev-environment-linux.md) | **Verified** FBB CLI install + build on this Omarchy host, config/build/flash/monitor commands, paths, troubleshooting |
| [openharmony-route.md](openharmony-route.md) | Alternative OpenHarmony (LiteOS-M) route via `device_board_hihope/nearlink_dk_3863` |
| [resources.md](resources.md) | Docs, SDK repos, tools, community links |

## TL;DR quick start (verified on this machine)

```bash
# 1. SDK
git clone --depth 1 https://gitcode.com/HiSpark/fbb_ws63.git ~/Work/nearlink_dk_ws63e/sdk

# 2. One-shot toolchain/CLI bootstrap (installs uv-managed Python + fbb + hcc + hs-flash)
curl -fsSL https://dl.hispark.hisilicon.com/bootstrap.sh | sh -- --chips ws63

# 3. Build Hello World
cd ~/Work/nearlink_dk_ws63e/sdk/src
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_ENABLE=y
fbb config --target ws63-liteos-app unset CONFIG_ENABLE_BT_SAMPLE
fbb config --target ws63-liteos-app set CONFIG_ENABLE_PERIPHERAL_SAMPLE=y
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_SUPPORT_HELLOWORLD=y
fbb build --clean ws63-liteos-app        # ~37 s clean on this 16-core box

# 4. Flash (this host: board is /dev/ttyUSB1; verify with the unplug/replug test below)
fbb flash ws63-liteos-app --port /dev/ttyUSB1 --baud 921600
fbb monitor --chip ws63 --port /dev/ttyUSB1 --baud 115200
```

Artifacts:

```
sdk/src/output/ws63/acore/ws63-liteos-app/ws63-liteos-app.elf
sdk/src/output/ws63/fwpkg/ws63-liteos-app/ws63-liteos-app_all.fwpkg
sdk/src/output/ws63/fwpkg/ws63-liteos-app/ws63-liteos-app_load_only.fwpkg
```

## Status of this research (2026-11-30)

- Board **confirmed** as the DK_WS63E: flashed the Hello World image and captured repeating `hello world` on the console.
- Host: `/dev/ttyUSB1` is the WS63E (QinHeng CH340 `1a86:7522`, driver `ch341`). `/dev/ttyUSB0` is an unrelated USB-UART that happens to sit next to it — do not use it.
- End-to-end verified: bootstrap → build (`fbb 1.3.0`) → flash (7 sections, ~33 s) → serial monitor.
- `fbb flash` default auto-reset works on this board; `--manual-reset` is unnecessary here.
- See [dev-environment-linux.md](dev-environment-linux.md) for exact commands, port-identification steps and gotchas.
