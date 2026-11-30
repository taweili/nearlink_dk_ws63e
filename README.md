# NearLink_DK_WS63E — Research & Development Bench

Host-side workspace for the **HiHope NearLink_DK_WS63E** (`HiHope_NearLink_DK3863E_V03`,
sold by Youyeetoo as the HH-D02): a low-cost dev kit around the HiSilicon
**WS63E** SoC / `HH-SPARK-WS63E` module.

The chip is a 2.4 GHz **Wi-Fi 6 + BLE 5.2 + SparkLink Low-Energy (SLE) 1.0**
combo SoC (240 MHz 32-bit core, 606 KB SRAM, 4 MB flash) with hardware crypto and
the E-variant's **SLP radar human-motion sensing** (up to ~6 m). The kit exposes
SPI/I2C/UART/PWM/ADC/GPIO, an OLED sub-board, traffic-light LEDs, AHT20 sensor,
buzzer and a CH341 USB-UART console.

## Layout

| Path | Purpose |
| --- | --- |
| [`examples/`](examples/README.md) | Board-specific samples (`NN_name`) installed into the SDK by `install.sh`; starts with `01_hello_world` |
| [`notes/`](notes/README.md) | **Canonical research** — board specs/peripherals/demos, the verified Linux dev environment, the OpenHarmony alternative route, resource links |
| `sdk/` | Vendored `HiSpark/fbb_ws63` SDK checkout (git-ignored; clone/update separately) |
| [`AGENTS.md`](AGENTS.md) | Agent-facing operations: environment, non-obvious traps, build/flash/monitor commands |

## Quick start (verified on this machine, 2026-11-30)

```bash
# one-time toolchain + CLI bootstrap
curl -fsSL https://dl.hispark.hisilicon.com/bootstrap.sh | sh -- --chips ws63

# SDK (already cloned here)
cd ~/Work/nearlink_dk_ws63e/sdk/src

# configure + build Hello World
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_ENABLE=y
fbb config --target ws63-liteos-app unset CONFIG_ENABLE_BT_SAMPLE
fbb config --target ws63-liteos-app set CONFIG_ENABLE_PERIPHERAL_SAMPLE=y
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_SUPPORT_HELLOWORLD=y
fbb build --clean ws63-liteos-app        # ~37 s clean on a 16-core host

# flash (board is /dev/ttyUSB1 on this desk — verify!) and watch
fbb flash ws63-liteos-app --port /dev/ttyUSB1 --baud 921600
fbb monitor --chip ws63 --port /dev/ttyUSB1 --baud 115200   # -> repeating "hello world"
```

Two serial adapters are plugged into this desk: `/dev/ttyUSB1` is the WS63E,
`/dev/ttyUSB0` is an unrelated CH340. See [`AGENTS.md`](AGENTS.md) for how to
re-identify the port after re-plugging.

## Status

- Board confirmed by flashing a locally built image and reading `hello world`
  back over the console (full chain: FBB bootstrap → Kconfig → hcc build →
  hs-flash → serial).
- Notes cover both the **FBB/LiteOS** workflow (primary) and the
  **OpenHarmony LiteOS-M** route via `device_board_hihope/nearlink_dk_3863`.

## Links

- [WS63 developer center](https://docs.hisilicon.com/projects/fbb_ws63/master/)
- [fbb_ws63 SDK repo](https://gitcode.com/HiSpark/fbb_ws63)
- [Board selection & schematics](https://docs.hisilicon.com/projects/fbb_ws63/master/get-started/board-introduction.html)
- More in [`notes/resources.md`](notes/resources.md)

## License

GPL-3.0-only. See [`LICENSE`](LICENSE) for the full text.
