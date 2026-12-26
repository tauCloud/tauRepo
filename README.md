# tauRepo

Xmake package registry for [tauCloud](https://github.com/tauCloud). Use it from a project's `xmake.lua` with a project-local repository declaration.

```lua
add_repositories("tau-repo https://github.com/tauCloud/tauRepo.git")
add_requires("pace 1.3.4", {configs = {tls = true, http2 = true, http3 = true}})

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

## Licensing

Original registry tooling and documentation use the [MIT license](LICENSE). Mirrored recipes retain the [upstream MIT notice](licenses/repo-xmake.txt). Each package has its own license. Adding the registry does not grant rights to link or redistribute the packaged libraries.
