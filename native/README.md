# refrata_native (Rust)

Refrata's native module, in Rust (PyO3 + maturin). Today it brings `FramePool`: the libVLC
callbacks of each frame (lock / unlock / display) without the Python GIL. It is experimental and
stays off by default; enable it with `REFRATA_NATIVE=1`. The measurements and the plan live in
[docs/roadmap-performance-and-platforms.md](../docs/roadmap-performance-and-platforms.md).

## Build

On Windows Visual Studio is not needed: the Rust GNU toolchain brings its own linker.

```
rustup toolchain install stable-x86_64-pc-windows-gnu --profile minimal
cd native
rustup override set stable-x86_64-pc-windows-gnu
pip install maturin
maturin build --release -o ../build/wheels
pip install ../build/wheels/refrata_native-*.whl
```

On Linux and macOS: `pip install maturin && maturin build --release` with the default toolchain.

Without the module, the app uses the Python path: nothing depends on it.