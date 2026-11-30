# 01_hello_world

First example for the **NearLink_DK_WS63E** (FBB / LiteOS target
`ws63-liteos-app`). Prints, on the 115200 8N1 console:

```text
start hello world example
hello world from NearLink_DK_WS63E
```

repeating once per second.

When installed into the SDK this directory becomes
`sdk/src/application/samples/peripheral/hello_world/` (the `01_` ordering
prefix is dropped), matching the naming of the built-in samples.

## Files

| File | Role |
| --- | --- |
| `hello_world_example.c` | Sample task (`app_run`, `osal_kthread_create`) |
| `CMakeLists.txt` | Adds the source to the peripheral sample build |
| `Kconfig` | Local option `HELLO_WORLD_PRINT_PERIOD_MS` (100–10000 ms) |
| `.symbol` | Gate symbol name consumed by `examples/install.sh` |

## Install into the SDK

Easiest (copies this directory and registers it in the parent CMake/Kconfig):

```bash
../../install.sh ~/Work/nearlink_dk_ws63e/sdk/src
```

Manual equivalent:

```bash
SDK=~/Work/nearlink_dk_ws63e/sdk
cp -r examples/01_hello_world "$SDK/src/application/samples/peripheral/hello_world"

# in src/application/samples/peripheral/CMakeLists.txt, BEFORE the final
# set(SOURCES "${SOURCES}" PARENT_SCOPE) line:
if(DEFINED CONFIG_SAMPLE_SUPPORT_HELLO_WORLD)
    add_subdirectory_if_exist(hello_world)
endif()

# in src/application/samples/peripheral/Kconfig:
config SAMPLE_SUPPORT_HELLO_WORLD
    bool
    prompt "Support Hello World Example."
    default n
    depends on ENABLE_PERIPHERAL_SAMPLE
    help
        Run examples/01_hello_world on the NearLink_DK_WS63E console.

if SAMPLE_SUPPORT_HELLO_WORLD
menu "Hello World Sample Configuration"
    osource "application/samples/peripheral/hello_world/Kconfig"
endmenu
endif
```

## Build / flash / monitor

```bash
cd ~/Work/nearlink_dk_ws63e/sdk/src

fbb config --target ws63-liteos-app set CONFIG_SAMPLE_ENABLE=y
fbb config --target ws63-liteos-app set CONFIG_ENABLE_PERIPHERAL_SAMPLE=y
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_SUPPORT_HELLO_WORLD=y
# optional: fbb config --target ws63-liteos-app set CONFIG_HELLO_WORLD_PRINT_PERIOD_MS=2000

fbb build --clean ws63-liteos-app
fbb flash ws63-liteos-app --port /dev/ttyUSB1 --baud 921600   # verify port first!
fbb monitor --chip ws63 --port /dev/ttyUSB1 --baud 115200
```

`install.sh` is idempotent: re-running refreshes the copied sources and skips
registration blocks that are already present. Removing an example means
deleting its directory under `src/application/samples/peripheral/` plus its
two registration blocks, or simply re-cloning the SDK.
