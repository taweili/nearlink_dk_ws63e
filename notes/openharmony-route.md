# Alternative Route: OpenHarmony (LiteOS-M) for WS63

The DK_WS63E supports two software stacks:

1. **FBB / LiteOS** — `HiSpark/fbb_ws63` SDK, the primary route documented above (targets `ws63-liteos-app`, `ws63-liteos-matter`, etc.).
2. **OpenHarmony** — upstream `device_board_hihope` board port + OpenHarmony source tree, built with `hb`.

The vendor manual explicitly notes: the Windows IDE flow is **LiteOS only**; OpenHarmony builds are Linux/WSL (DevEco Studio on Windows is used in some Chinese tutorials, but the OpenHarmony build itself runs under Linux).

## Board port

- Repo: `openharmony/device_board_hihope`, board dir **`nearlink_dk_3863`** (`liteos_m/` with `config.gni`).
  https://gitcode.com/openharmony/device_board_hihope/tree/master/nearlink_dk_3863
- README (`README_zh.md`) calls it "NearLink_DK_WS63星闪开发板". It is based on HiSilicon `WS63V100`; the E variant's distinguishing radar feature is not covered by this board port. Treat OpenHarmony support as WS63-focused and verify pin/regulator differences for the V03/E board before relying on it.
- A separate vendor tree exists under `ohos-oneconnect/communication_nearlink`: `openharmony/vendor/hihope/nearlink_dk3863e/app` (gas leak detector, control valves, SN test), indicating ecosystem work targeting the 3863E.

## Build outline (from the board README)

```bash
# 1. fetch OpenHarmony source
repo init -u https://gitee.com/openharmony/manifest.git -b master --no-repo-verify
repo sync -c
repo forall -c 'git lfs pull'

# 2. prebuilt build tools
./build/prebuilts_download.sh

# 3. cmake
sudo apt install cmake        # Arch: sudo pacman -S cmake

# 4. hb
python3 -m pip install --user build/hb

# 5. toolchain env (path inside the OH tree)
export PATH="$PWD/device/soc/hisilicon/ws63v100/sdk/tools/bin/compiler/riscv/cc_riscv32_musl_b090/cc_riscv32_musl/bin:$PATH"
riscv32-linux-musl-gcc -v     # verify

# 6. configure + build
hb set        # choose mini, then nearlink_dk_3863
hb build -f
# optional XTS:
hb build -f --gn-args="build_xts=true"   # after selecting nearlink_dk_3863_xts
```

Output (per README example): `out/nearlink_dk_3863/nearlink_dk_3863/ws63-liteos-app/...`

Flashing the resulting image is via BurnTool/HiSpark Studio (serial, press RST); the same `fbb flash`/`hsflash`/`ws63flash` path may accept a compatible `.fwpkg` if one is produced.

## Standalone OpenHarmony SDK package

Chinese tutorials describe a self-contained tarball (`oh_sdk_*.tar.gz` → `near_link_sdk/`) distributed through Hoperun/HiHope, with credentials posted in blogs (e.g. user `developer`). Treat such credentials as unofficial; prefer asking Hoperun or using the full OH tree. There is also a Dockerfile-based environment referenced by the community (`docs/zh-CN/docker/Dockerfile` uses base image `ohos_ws63:v1.0.0`).

## Practical recommendation

For this machine and the FBB workflow already validated, use **fbb_ws63** (see `dev-environment-linux.md`). Switch to the OpenHarmony route only if you specifically need OpenHarmony APIs, the OH codec/build system, or an OH distribution (e.g. KaihongOS). Note that `nearlink_dk_3863` is the non-E port; radar support would need the E-variant board files, which are currently distributed through the fbb vendor tree rather than mainline OH.

## References

- Board README: https://gitcode.com/openharmony/device_board_hihope/blob/master/nearlink_dk_3863/README_zh.md
- LiteOS-M port: https://gitcode.com/openharmony/device_board_hihope/tree/master/nearlink_dk_3863/liteos_m
- Tutorial series (Chinese, OpenHarmony 5.0 + WS63): https://jishuzhan.net/article/1911729823011110914 (and Ch.1 environment article 1911812785425678338)
- Community OH southbound setup guide: https://blog.sanchuanhehe.com/2025/01/20/openharmony-southbound-dev-guide/
- 51CTO one-stop quick start (DevEco + OH 5.1 + release_5_1_0/nearlink_dk_3863): https://blog.51cto.com/hinearlink/14133565
