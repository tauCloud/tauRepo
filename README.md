# tauRepo

Xmake package registry for [tauCloud](https://github.com/tauCloud). Use it from a project's `xmake.lua` with a project-local repository declaration.

```lua
add_repositories("tau-repo https://github.com/tauCloud/tauRepo.git")
add_requires("pace 1.3.10", {configs = {tls = true, http2 = true, http3 = true}})

target("app")
    set_kind("binary")
    set_languages("c++20")
    add_files("src/*.cpp")
    add_packages("pace")
```

Use a single registry for the same package name. To migrate from `tab-repo`, replace its declaration and keep the existing requirements and options. Refresh cached recipes with `xrepo update-repo`. Changing the version required by an application remains a separate decision.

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

Development set `0.1.0-dev.9` applies backpressure when a large QUIC window causes excessive Hysteria 2 queueing. WAVE, FIN and PORT keep their dev.8 revisions.

Development set `0.1.0-dev.8` bounds bulk Hysteria 2 writes on constrained multiplexed paths. WAVE, FIN and PORT keep their dev.7 revisions.

Development set `0.1.0-dev.7` adds an optional CUBIC upload controller to the TIDE Hysteria 2 client. WAVE, FIN and PORT keep their dev.6 revisions.

Development set `0.1.0-dev.6` aligns the standalone TIDE, WAVE and PORT builds on PACE 1.3.10. FIN remains unchanged.

Development set `0.1.0-dev.5` updates tauTIDE to handle delayed Hysteria 2 replies across short port hops. FIN, PORT and WAVE keep their dev.4 revisions.

Development set `0.1.0-dev.4` updates tauTIDE to PACE 1.3.9 with native QUIC packet processing for plain Hysteria 2 clients. FIN, PORT and WAVE keep their dev.3 revisions.

Development set `0.1.0-dev.2` includes the shared configuration for per-route mTLS readers and a gateway build using FIN endpoint codecs only. WAVE and EDGE use PACE 1.3.7. The FIN, TIDE and PORT revisions are unchanged from the preceding set.

Package revision `0.1.0-alpha.3` pins WAVE and PORT Alpha 3 for the EDGE Alpha 5 release. The FIN and TIDE source commits remain at Alpha 2. The new version selects a consistent package set across both build profiles.

Package revision `0.1.0-alpha.2.1` includes the Windows IP Helper build fix in FIN and pins the four Alpha 2 projects used by tauEDGE Alpha 4. The earlier `0.1.0-dev.1` snapshot is for development only. TIDE VPN builds do not need FIN. Proxy transports and PORT use only `tau_endpoint`, including the IP prefix codecs. The full FIN package still installs its device and packet stack libraries. The EDGE build selects which sources to stage and link.

To verify a set before publishing, point `TAUCLOUD_LOCAL` at the absolute path of a trusted directory containing sibling Git checkouts of tauRepo and the components. The package recipes still check out the pinned commits. Local uncommitted files in those components are excluded. Unset the variable to use GitHub again.

Package revision `0.1.0-alpha.1.1` pins Git commits, independently of product release tags. It packages the four `v0.1.0-alpha.1` releases, including the final macOS relay tuning in WAVE. The earlier `0.1.0-alpha.1` package set remains available for builds pinned before that change. The daily PACE mirror does not update these pins. Keep released revisions immutable. Publish a new synchronized revision when changing component sources.

| Recipe | Contents | License of the upstream code |
|---|---|---|
| [taufin](packages/t/taufin/xmake.lua) | Static libraries and full source, or `source_only = true` | MIT |
| [tautide](packages/t/tautide/xmake.lua) | Selectable protocol sources and transport contracts | GPL-3.0-only or separate agreement |
| [tauport](packages/t/tauport/xmake.lua) | Tunnel library, independent binaries, optional AnyTLS adapter | Apache-2.0 |
| [tauwave](packages/t/tauwave/xmake.lua) | VNet switch, shared node runtime and access CLI | AGPL-3.0-only or separate agreement |

For FIN, use `add_requires("taufin 0.1.0-alpha.1.1")` and `add_packages("taufin")` in a C++23 target. The [consumer test](tests/fin) links all three libraries. Run it with `xmake f -P tests/fin -y` then `xmake build -P tests/fin`.

The other recipes install source distributions, not precompiled libraries. Use a host Xmake project and copy `share/tauFIN`, `share/tauTIDE`, `share/tauPORT` and `share/tauWAVE` from the installed packages, preserving all license files. Build them together for a single PACE/crypto ABI. EDGE's resolver demonstrates the workflow. No release credentials are needed.

## Licensing

Original registry tooling and documentation use the [MIT license](LICENSE). Mirrored recipes retain the [upstream MIT notice](licenses/repo-xmake.txt). Each package has its own license. Adding the registry does not grant rights to link or redistribute the packaged libraries.
