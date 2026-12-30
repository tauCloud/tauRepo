# Build a FIN consumer from a Git pin

[简体中文](README.zh-CN.md) · [Registry guide](../../README.md)

Start at the tauRepo root with Git, Xmake 3 and a C++23 toolchain. The included [consumer](../../tests/fin/xmake.lua) reads recipes from this checkout and requests a specific commit of tauFIN.

![Two inputs for a FIN build](../diagrams/resolution.svg)

## 1. Read the inputs

Run `git rev-parse HEAD` for the registry revision. The `add_requires` line in the example holds the component revision. The [FIN recipe](../../packages/t/taufin/xmake.lua) uses GitHub by default. For a local build, set `TAUCLOUD_LOCAL` to the absolute parent of a trusted `tauFIN` clone containing that commit.

## 2. Compile and run

```sh
xmake f -P tests/fin -y
xmake build -P tests/fin
xmake run -P tests/fin fin-consumer
```

Success is a zero exit status. [main.cpp](../../tests/fin/main.cpp) parses `127.0.0.1:8080`, creates a stack and parses `::1`. It needs no TUN device. The program prints nothing on success.

## 3. Apply it to your project

Copy the full Git pin into your own Xmake requirement. Replace the example's relative registry path with the [project declaration](../../README.md). Keep `add_packages("taufin")` on the target. If you only installed source files with `source_only = true`, build those sources separately or use the default recipe to link static libraries.
