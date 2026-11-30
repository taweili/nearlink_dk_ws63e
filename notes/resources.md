# Resources

## Official SDK / docs

| Resource | URL |
| --- | --- |
| FBB WS63 SDK repo (primary) | https://gitcode.com/HiSpark/fbb_ws63 |
| WS63 developer center (docs home) | https://docs.hisilicon.com/projects/fbb_ws63/master/ |
| Linux env setup (official) | https://docs.hisilicon.com/projects/fbb_ws63/master/guides/sdk-development/environment-setup/linux.html |
| CLI first development | https://docs.hisilicon.com/projects/fbb_ws63/master/get-started/cli/index.html |
| Quick start (Windows/HiSpark Studio) | https://docs.hisilicon.com/projects/fbb_ws63/master/get-started/quick-start.html |
| Board selection (all WS63 boards, specs, schematics) | https://docs.hisilicon.com/projects/fbb_ws63/master/get-started/board-introduction.html |
| Radar sample + API | https://docs.hisilicon.com/projects/fbb_ws63/master/samples/connectivity/radar/basic/basic-radar.html |
| HiSilicon developer forum (WS63) | https://developers.hisilicon.com/forum/0133146886267870001 |
| HiHope downloads (spec PDFs, manuals) | http://www.hihope.org/download/download.aspx |

Local copies inside `sdk/`:

- `README.md` — SDK overview, purchase links, supported boards, demo tables
- `docs/zh-CN/` — full online-doc sources (get-started, guides, samples, api-reference, hardware-guide)
- `tools/` — HiSpark Studio plugin / WSL environment and build docs
- `vendor/HiHope_NearLink_DK_WS63E_V03/doc/星闪实验指导手册.md` (+ PDF, schematics in `doc/hardware/`)
- `docs/zh-CN/docker/Dockerfile`

## OpenHarmony

| Resource | URL |
| --- | --- |
| Board port `nearlink_dk_3863` | https://gitcode.com/openharmony/device_board_hihope/tree/master/nearlink_dk_3863 |
| LiteOS-M board config | https://gitcode.com/openharmony/device_board_hihope/tree/master/nearlink_dk_3863/liteos_m |
| OH source manifest | https://gitee.com/openharmony/manifest |
| OneConnect ecosystem vendor tree (3863e apps) | https://gitcode.com/ohos-oneconnect/communication_nearlink |

## Tools

| Tool | URL |
| --- | --- |
| fbb bootstrap script | https://dl.hispark.hisilicon.com/bootstrap.sh |
| hs-flash (official flasher, bundled by fbb) | installed at `~/.hs-fbb/tools/hs-flash/` |
| ws63flash (community, reverse-engineered BurnTool) | https://github.com/goodspeed34/ws63flash |
| AUR package `ws63flash-git` | https://aur.archlinux.org/packages/ws63flash-git |
| CH34x serial driver (Linux built in; Windows installer) | https://www.wch.cn/downloads/CH341SER_EXE.html |
| HiSpark Studio (Windows IDE) | https://hispark-obs.obs.cn-east-3.myhuaweicloud.com/HiSparkStudio.exe |

## Community write-ups used

- CNX Software, "$7 NearLink WS63E board supports Wi-Fi 6, BLE, and SparkLink Low Energy (SLE)", 2025-06-10 — https://www.cnx-software.com/2025/06/10/7-nearlink-ws63e-board-supports-wi-fi-6-ble-and-sparklink-low-energy-sle/
- RoboMico, "在 Linux 上搭建华为海思 WS63 开发环境" (Arch-tested manual route, ws63flash, minicom) — https://robomico.cn/posts/ws63-dev-on-linux-zh-CN/
- CSDN, "WS63E模块的雷达功能浅析" / "WS63E的雷达天线" — https://blog.csdn.net/bit_mike/article/details/143193725 , https://blog.csdn.net/bit_mike/article/details/143273328
- HiHope community, Dockerfile-based WS63E dev env — https://bbs.elecfans.com/jishu_2464190_1_1.html
- GitHub mirror of Hoperun SDK notes — https://github.com/Hny0305Lin/Hihope_WS63_NearLink_SDK
- HiHope WS63E guide on NearLink ToolBox — https://nearlink.docs.haohanyh.ovh/en/guides/hihopews63e/

## Machine-specific state (this host)

```
SDK checkout      /home/david/Work/nearlink_dk_ws63e/sdk        (master, commit aef5aca, 2026-11-24)
fbb               1.3.0          ~/.local/bin/fbb
build Python      3.12.10        ~/.hs-fbb/venv
target compiler   hcc 7.3.0-20240618 -> riscv32-linux-musl-gcc
flasher           hs-flash 26.09.1
serial            /dev/ttyUSB1  (WS63E, QinHeng CH340 1a86:7522, ch341 driver, group uucp)
other UART        /dev/ttyUSB0  (unrelated CH340 1a86:7523 — not the board)

Verified on 2026-11-30:
  fbb flash ws63-liteos-app --port /dev/ttyUSB1 --baud 921600   -> flash OK, 7 sections
  fbb monitor --chip ws63 --port /dev/ttyUSB1 --baud 115200     -> repeating "hello world"
```

Installed system packages that matter: git, cmake 4.4.4, ninja 1.13.2, gcc 16.2.1. Not installed: `minicom`/`picocom`, `usbutils`.
