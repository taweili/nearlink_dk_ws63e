# examples/

Board-specific sample code for the **NearLink_DK_WS63E** on top of the vendored
FBB/LiteOS SDK (`../sdk`, git-ignored). These are *drop-in* sources: the FBB
build compiles samples from `sdk/src/application/samples/`, so each example is
copied there and registered by [`install.sh`](install.sh).

Directories use `NN_name` ordering; the numeric prefix is dropped when the
example is copied into the SDK (`01_hello_world` → `samples/peripheral/hello_world`).

| Example | Gate symbol | What it does |
| --- | --- | --- |
| [`01_hello_world/`](01_hello_world/) | `CONFIG_SAMPLE_SUPPORT_HELLO_WORLD` | Prints `hello world from NearLink_DK_WS63E` once per second on the console |

## Workflow

```bash
# one-time: install/refresh example sources inside the SDK
./install.sh ~/Work/nearlink_dk_ws63e/sdk/src

# enable + build + flash (see AGENTS.md for the verified commands)
cd ~/Work/nearlink_dk_ws63e/sdk/src
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_ENABLE=y
fbb config --target ws63-liteos-app set CONFIG_ENABLE_PERIPHERAL_SAMPLE=y
fbb config --target ws63-liteos-app set CONFIG_SAMPLE_SUPPORT_HELLO_WORLD=y
fbb build --clean ws63-liteos-app
fbb flash ws63-liteos-app --port /dev/ttyUSB1 --baud 921600   # verify port!
fbb monitor --chip ws63 --port /dev/ttyUSB1 --baud 115200
```

## Adding an example

1. Create `NN_<name>/` with the sources, a `CMakeLists.txt` fragment
   (`set(SOURCES ... PARENT_SCOPE)`) and optionally a `Kconfig` for local options.
2. Add a `.symbol` file containing the gate symbol (e.g. `SAMPLE_SUPPORT_HELLO_WORLD`).
3. `install.sh` copies it into the SDK as `<name>` (prefix stripped) and inserts
   the two registration blocks; the CMake block goes **before** the peripheral
   CMakeLists' final `set(SOURCES "${SOURCES}" PARENT_SCOPE)` line (blocks after
   that line are ignored by the build). The gate symbol itself is defined in the
   parent Kconfig, mirroring the built-in samples.
4. Re-run `install.sh` after editing sources; it refreshes the copy and skips
   existing registrations.

The SDK checkout stays pristine (examples are copied in, never committed with
the SDK). To uninstall, delete the example directory under
`sdk/src/application/samples/peripheral/` and its two registration blocks, or
re-clone the SDK.
