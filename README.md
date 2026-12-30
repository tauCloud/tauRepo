# tauRepo

English · [简体中文](README.zh-CN.md)　|　[Build a FIN consumer](docs/tutorial/README.md) · [Component pins](#taucloud-components) · [Mirror updates](#updates)

Xmake package registry for [tauCloud](https://github.com/tauCloud). Use it from a project's `xmake.lua` with a project-local repository declaration.

```lua
add_repositories("tau-repo https://github.com/tauCloud/tauRepo.git")
add_requires("pace 1.4.1", {configs = {tls = true, http2 = true, http3 = true}})

target("app")
    set_kind("binary")
    set_languages("c++20")
    add_files("src/*.cpp")
    add_packages("pace")
```

Use a single registry for the same package name. To migrate from `tab-repo`, replace its declaration and keep the existing requirements and options. Refresh cached recipes with `xrepo update-repo`. Changing the version required by an application remains a separate decision.

![The consumer chooses the registry recipe and a separate component commit](docs/diagrams/resolution.svg)

## Recipes

| Package | Source |
| --- | --- |
| [pace](packages/p/pace/xmake.lua) | [PACE](https://github.com/TabNahida/PACE) networking library |
| [pace-botan](packages/p/pace-botan/xmake.lua) | Optional Botan dependency used by PACE |

[TabNahida/repo-xmake](https://github.com/TabNahida/repo-xmake) is the trusted upstream for the recipes listed in [mirror.json](mirror.json). The [upstream MIT notice](licenses/repo-xmake.txt) accompanies those files. [mirror.lock.json](mirror.lock.json) records the last imported commit and SHA-256 digests. It tracks recipes, not a consumer's resolved dependencies.

## Updates

[Sync Xmake recipes](https://github.com/tauCloud/tauRepo/actions/workflows/sync.yml) checks upstream once a day at 00:23 UTC. You can also run it from the Actions tab. It copies recipes byte for byte from one commit without running their Lua code and pushes changed snapshots to `main`. An upstream PACE release becomes available here once its recipe is published in repo-xmake. Consumers run recipe code during installation, so only mirror trusted sources.

- Add another single-file upstream package by listing its name in `mirror.json`. The expected layout is `packages/<initial>/<name>/xmake.lua`.
- Add a tauCloud-owned package directly under the same layout and leave it out of `mirror.json`. The sync job leaves unlisted packages alone.
- A collision, local edit, removed upstream recipe or extra upstream patch file stops synchronization for review. To take over a package, remove its name from the manifest and its file entry from the lock in the same commit. Preserve the original license notice.

Use Python 3.10+ and Git for local checks.

```sh
python3 -B -m unittest discover -s scripts
python3 -I -B scripts/sync.py --check
python3 -I -B scripts/sync.py
```

The check exits with status 1 if an update is pending. The last command applies updates in the working tree.

## tauCloud components

Pin each Git repository independently using a full commit ID. Keep these pins in the consuming project. Updating one component leaves the others unchanged. The daily PACE mirror runs independently.

```lua
add_repositories("tau-repo https://github.com/tauCloud/tauRepo.git")
add_requires("taufin d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
add_requires("tautide a0a5ec3aefb171a6cbf5aaae0a44c412e92a9c6d")
add_requires("tauport cebc863fae020e52a4268f6027424c7d189786b3")
add_requires("tauwave 58d089dba40e699011e1a5a6b2cf31a23da30c47")
```

To build from trusted local Git repositories, set `TAUCLOUD_LOCAL` to the absolute path containing tauRepo and the four sibling checkouts. Select the local registry with `add_repositories("tau-local " .. path.join(os.getenv("TAUCLOUD_LOCAL"), "tauRepo"))`. The recipes fetch committed files only.

For projects that use legacy package numbers, check out tauRepo at the commit recorded in their lockfile before resolving dependencies. Registry commit `c0447a6a6d436dc667ec96b63c722c48ef2a6738` contains the last complete mapping.

| Recipe | Contents | License of the upstream code |
|---|---|---|
| [taufin](packages/t/taufin/xmake.lua) | Static libraries and full source, or `source_only = true` | MIT |
| [tautide](packages/t/tautide/xmake.lua) | Selectable protocol sources and transport contracts | GPL-3.0-only or separate agreement |
| [tauport](packages/t/tauport/xmake.lua) | Tunnel library, independent binaries, optional AnyTLS adapter | Apache-2.0 |
| [tauwave](packages/t/tauwave/xmake.lua) | VNet switch, shared node runtime and access CLI | AGPL-3.0-only or separate agreement |

For FIN, use `add_packages("taufin")` in a C++23 target. The [consumer test](tests/fin) links all three libraries. Run it with `xmake f -P tests/fin -y` then `xmake build -P tests/fin`.

The other recipes install source distributions, not precompiled libraries. Use a host Xmake project and copy `share/tauFIN`, `share/tauTIDE`, `share/tauPORT` and `share/tauWAVE` from the installed packages, preserving all license files. Build them together for a single PACE/crypto ABI. EDGE's resolver demonstrates the workflow. No release credentials are needed.

## Licensing

Original registry tooling and documentation use the [MIT license](LICENSE). Mirrored recipes retain the [upstream MIT notice](licenses/repo-xmake.txt). Each package has its own license. Adding the registry does not grant rights to link or redistribute the packaged libraries.
