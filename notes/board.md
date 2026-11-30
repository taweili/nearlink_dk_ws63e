# Board — HiHope NearLink_DK_WS63E

## Identity

| Field | Value |
| --- | --- |
| Official name | `NearLink_DK_WS63E` / `HiHope_NearLink_DK3863E_V03` |
| Vendor | 润和软件 (Hoperun / HiHope), SparkLink alliance member |
| Resold as | Youyeetoo HH-D02 NearLink Dev Board ($~7) |
| Module | `HH-SPARK-WS63E` (星闪模组) |
| SoC | HiSilicon **WS63E** (`WS63EV100` family; SDK target chip id `ws63`) |
| SDK board dir | `fbb_ws63/vendor/HiHope_NearLink_DK_WS63E_V03/` |
| Form factor | Core board + base board + swappable sub-boards (OLED / traffic-light / environment) |
| Purchase | Taobao/JD links in `sdk/README.md`; Youyeetoo listing |

There is also a non-E `NearLink_DK_WS63` / `nearlink_dk_3863`. The E part adds the **radar / human-motion sensing** function; otherwise Wi-Fi/BLE/SLE capability is the same.

## SoC / module specifications (from CNX Software, HiHope and WS63 docs)

- CPU: 32-bit, up to **240 MHz**
- Memory: **606 KB SRAM**, 300 KB ROM, **4 MB embedded Flash**
- Wireless, all 2.4 GHz:
  - **Wi-Fi 6**: 802.11b/g/n/ax, ch1–14; 20/40 MHz (n), 20 MHz (ax); up to 150 Mbps (HT40) / 114.7 Mbps (HE20); STA / AP (6 clients) / sniffer; WPA/WPA2/WPA3-Personal, WPS 2.0; A-MPDU/A-MSDU, Block ACK, QoS, STBC, LDPC, RF self-calibration; integrated PA/LNA/TXRX switch/balun
  - **BLE 5.2** (backward to 4.0): 125K/500K/1M/2M PHY; BLE Mesh, BLE gateway, multicast, Class 1, up to +20 dBm
  - **SLE 1.0** (SparkLink Low Energy): 1/2/4 MHz, max air rate 12 Mbps, Polar channel coding, SLE gateway support
  - Antennas: onboard PCB antenna + u.FL/IPEX for external SLE antenna + u.FL/IPEX for the **radar** antenna
- Peripherals: SPI ×1, QSPI ×1, I2C ×2, I2S ×1, UART ×3, GPIO ×19, ADC ×6, PWM ×8 (multiplexed)
- Security: AES-128/256, SHA256, HMAC, RSA, ECC; TLS/DTLS accel; TRNG (FIPS 140-2); SM2/SM3/SM4; EFUSE secure boot / hardware ID; MPU
- USB: 1× Type-C (power + program + console)
- Misc: user button, reset button, power LED, tri-color status LED; 5 V input; −40…+85 °C
- Dimensions: ~53 × 22.8 mm (core/module board; full kit larger with base board)

## Onboard / kit peripherals (DK3863E_V03)

- SSD1306 OLED 128×64 (I2C, OLED sub-board)
- Traffic-light LEDs red/yellow/green (sub-board)
- User button on sub-board (GPIO14 on traffic light board; earlier docs mention GPIO13/GPIO5 — check `星闪实验指导手册.md` version notes)
- AHT20 temperature/humidity (environment sub-board), LSM6DSM gyro/accel (SPI)
- Passive buzzer (sub-board)
- SK6812 RGB LED, HC-SR04 ultrasonic, SG92R servo (expansion)
- Debug: CH341SER USB-UART; SWD SWCLK=GPIO14, SWDIO=GPIO13

## Demo inventory

### Generic samples in SDK (`sdk/src/application/samples/`)

`peripheral/{adc, blinky, dma, helloworld, helloworld_oled, i2c, i2s_dma_lli, pinctrl, pmp, pwm, rtc, sfc, sfc_perf, spi, systick, tasks, tcxo, timer, uart, watchdog}`, plus BT/Wi-Fi/SLE/MQTT samples under other trees. These build with the normal `ws63-liteos-app` target.

### HiHope DK_WS63E-specific demos (`sdk/vendor/HiHope_NearLink_DK_WS63E_V03/demo/`)

`beep`, `buttondemo`, `environment` (AHT20 + OLED), `event`, `gyro` (LSM6DSM), `lcd_st7796` (LVGL), `led`, `lwip_sntp`, `message`, `mqtt` (Huawei Cloud), `mutex`, `oled`, `radar_led`, `semaphore`, `servo`/`sg90_demo`, `sle_distribute_network`, `sle_led`, `sle_one_to_many`, `sle_throughput`, `sle_wifi_coexist`, `thread`, `timer`, `trafficlight`, `tricolored` (SK6812), `uartdemo`, `ultrasonic`, `wifiap`, `wifidemo`, `wifi_promiscuous_mode`, `wifista`.

These are source drops intended to be copied into `src/application/samples/peripheral/<name>` and registered in that folder's `CMakeLists.txt` / `Kconfig` (the vendor manual walks through this). Build definitions per demo are listed in `vendor/HiHope_NearLink_DK_WS63E_V03/build_config.json` (used by HiSpark Studio). Example special defines:

```text
radar_led_sta        CONFIG_SAMPLE_SUPPORT_RADAR_STA=y
radar_led_softap     CONFIG_SAMPLE_SUPPORT_RADAR_SOFTAP=y
sle_throughput       CONFIG_SAMPLE_SUPPORT_SLE_SERVER_SPEED / _CLIENT_SPEED
sle_distribute_net   CONFIG_SAMPLE_SUPPORT_SLE_DISTRIBUTE_NETWORK_SERVER / _CLIENT
sle_wifi_coexist     CONFIG_SAMPLE_SUPPORT_SLE_WIFI_COEXIST_SERVER / _CLIENT
sle_led              CONFIG_SAMPLE_SUPPORT_SLE_LED_SERVER / _CLIENT
lcd_st7796           CONFIG_SAMPLE_SUPPORT_LCD + LVGL + SPI pin options (see JSON)
```

### Radar (WS63E signature feature)

- SLP radar detects human presence/motion up to ~6 m (some docs say 0–700 cm configurable), tracks up to 3 targets, reports distance/speed/angle.
- Requires WiFi to be started (STA or AP, does not need to associate) — radar and Wi-Fi share the radio path.
- **External IPEX antenna matters**: community testing found results are erratic without a radar antenna attached; the kit may not ship one.
- Practical use is "is somebody moving" (doppler-like), not precision ranging.
- API headers: `include/middleware/services/radar/radar_service.h`, `radar_errcode.h`.
- Demos: `vendor/.../demo/radar_led` (`CONFIG_SAMPLE_SUPPORT_RADAR_STA` / `_SOFTAP`).

## Documentation inside the SDK

- `vendor/HiHope_NearLink_DK_WS63E_V03/doc/星闪实验指导手册.md` (+ `.pdf`) — full experiment manual (Windows IDE setup, every demo, API descriptions)
- `vendor/HiHope_NearLink_DK_WS63E_V03/doc/hardware/*.pdf` — schematics: core board `HIHOPE_NEARLINK_DK_3863E_V03.pdf`, base `HiSpark_WiFi_IoT_EXB_VER.A.pdf`, OLED `HiSpark_WiFi_IoT_OLED_VER.A.pdf`, traffic light `HiSpark_WiFi_IoT_SSL_VER.A.pdf`, environment `HiSpark_WiFi_IoT_EM_VER.A.pdf`
- `sdk/docs/zh-CN/` — official online docs source (guides, samples, API reference)
- `sdk/tools/` — HiSpark Studio / WSL setup docs
