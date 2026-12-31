# tauRepo

Xmake 包仓库，提供 [tauCloud](https://github.com/tauCloud) 各组件和 [PACE](https://github.com/TabNahida/PACE)。

An Xmake package repository for [tauCloud](https://github.com/tauCloud) components and [PACE](https://github.com/TabNahida/PACE).

## 导入 / Import

在项目的 `xmake.lua` 里声明仓库，再引用需要的包：

Declare the repository in your `xmake.lua`, then require what you need:

```lua
add_repositories("tau-repo https://github.com/tauCloud/tauRepo.git")
add_requires("pace 1.4.1", {configs = {tls = true, http2 = true, http3 = true}})

target("app")
    set_kind("binary")
    set_languages("c++20")
    add_files("src/*.cpp")
    add_packages("pace")
```

更新已缓存的配方 / Refresh cached recipes:

```sh
xrepo update-repo
```

如果项目里已有提供 `pace` 的 `tab-repo`，请替换掉，不要同时使用两个。

If the project already uses `tab-repo` for `pace`, replace it instead of keeping both.

## 包 / Packages

| 包 / Package | 内容 / Contents | 许可 / License |
|---|---|---|
| [`pace`](packages/p/pace/xmake.lua) | [PACE](https://github.com/TabNahida/PACE) 网络库 / networking library | MIT |
| [`taufin`](packages/t/taufin/xmake.lua) | [tauFIN](https://github.com/tauCloud/tauFIN) 静态库和源码 / static libraries and source | MIT |
| [`tautide`](packages/t/tautide/xmake.lua) | [tauTIDE](https://github.com/tauCloud/tauTIDE) 源码 / source | GPL-3.0-only 或商业许可 / or commercial |
| [`tauport`](packages/t/tauport/xmake.lua) | [tauPORT](https://github.com/tauCloud/tauPORT) 源码 / source | Apache-2.0 |
| [`tauwave`](packages/t/tauwave/xmake.lua) | [tauWAVE](https://github.com/tauCloud/tauWAVE) 源码 / source | AGPL-3.0-only 或商业许可 / or commercial |

tauCloud 组件用完整的提交 ID 固定版本：

Pin tauCloud components to a full commit ID:

```lua
add_requires("taufin d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
add_requires("tautide a0a5ec3aefb171a6cbf5aaae0a44c412e92a9c6d")
add_requires("tauport cebc863fae020e52a4268f6027424c7d189786b3")
add_requires("tauwave 58d089dba40e699011e1a5a6b2cf31a23da30c47")
```

`taufin` 可以直接 `add_packages("taufin")`，见[示例工程](tests/fin)。其余三个安装的是源码，位于包目录的 `share/tauTIDE`、`share/tauPORT` 和 `share/tauWAVE`，由你的 Xmake 工程一起编译。
`taufin` works with `add_packages("taufin")` directly, as in the [example project](tests/fin). The other three install source under `share/tauTIDE`, `share/tauPORT` and `share/tauWAVE` in the package directory, for your Xmake project to build.

## 使用本地仓库 / Use local checkouts

把 tauRepo 和用到的组件放在同一个目录下，让 `TAUCLOUD_LOCAL` 指向这个目录。只会读取已提交的内容。

Put tauRepo and the components side by side and point `TAUCLOUD_LOCAL` at the parent directory. Only committed files are used.

```sh
export TAUCLOUD_LOCAL=/absolute/path/to/parent
```

```lua
add_repositories("tau-local " .. path.join(os.getenv("TAUCLOUD_LOCAL"), "tauRepo"))
```

## 许可 / License

仓库工具和文档使用 [MIT](LICENSE)。`pace` 和 `pace-botan` 的配方每天从 [repo-xmake](https://github.com/TabNahida/repo-xmake) 同步，保留[原许可声明](licenses/repo-xmake.txt)。各个包适用自己的许可。

Tooling and documentation are [MIT](LICENSE). The `pace` and `pace-botan` recipes are synced daily from [repo-xmake](https://github.com/TabNahida/repo-xmake) and keep their [original notice](licenses/repo-xmake.txt). Each package has its own license.
