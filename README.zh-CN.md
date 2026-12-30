# tauRepo

[English](README.md) · 简体中文　|　[构建 FIN 示例](docs/tutorial/README.zh-CN.md) · [锁定组件](#锁定组件) · [更新镜像](#更新镜像)

tauRepo 为 [tauCloud](https://github.com/tauCloud) 提供 Xmake 包配方。在项目自己的 `xmake.lua` 中声明仓库，再按项目需要选择依赖。

```lua
add_repositories("tau-repo https://github.com/tauCloud/tauRepo.git")
add_requires("pace 1.4.1", {configs = {tls = true, http2 = true, http3 = true}})

target("app")
    set_kind("binary")
    set_languages("c++20")
    add_files("src/*.cpp")
    add_packages("pace")
```

同名包只使用一个仓库。从 `tab-repo` 迁移时替换仓库声明，保留已有的依赖与选项。用 `xrepo update-repo` 刷新配方缓存。项目选择的版本由 `add_requires` 单独控制。

![配方仓库决定如何安装，组件提交决定使用哪一份源代码](docs/diagrams/resolution.svg)

## 锁定组件

各组件分别使用完整 Git 提交号，保存在使用方的工程或锁文件中。升级其中一个不会自动更改其他组件，也不会改变每日 PACE 镜像任务。

```lua
add_repositories("tau-repo https://github.com/tauCloud/tauRepo.git")
add_requires("taufin d70aa094fdcb4401d7f848c3ceaffc6a7a54f060")
add_requires("tautide a0a5ec3aefb171a6cbf5aaae0a44c412e92a9c6d")
add_requires("tauport cebc863fae020e52a4268f6027424c7d189786b3")
add_requires("tauwave 58d089dba40e699011e1a5a6b2cf31a23da30c47")
```

| 配方 | 安装内容 | 上游许可 |
|---|---|---|
| [taufin](packages/t/taufin/xmake.lua) | 静态库和完整源码，或用 `source_only = true` 只装源码 | MIT |
| [tautide](packages/t/tautide/xmake.lua) | 传输契约和可选协议源码 | GPL-3.0-only 或单独协议 |
| [tauport](packages/t/tauport/xmake.lua) | 隧道库、独立程序及可选 AnyTLS 适配器源码 | Apache-2.0 |
| [tauwave](packages/t/tauwave/xmake.lua) | VNet 交换、共享运行时和接入命令行源码 | AGPL-3.0-only 或单独协议 |

在 C++23 目标中用 `add_packages("taufin")` 链接 FIN。[本机教程](docs/tutorial/README.zh-CN.md)提供完整示例。

其他三个配方以源码形式交付。参考 [EDGE 组件解析](https://github.com/tauCloud/tauEDGE/blob/main/deps/xmake.lua)，用宿主机 Xmake 工程准备 `share/tauFIN`、`share/tauTIDE`、`share/tauPORT` 和 `share/tauWAVE`，保留所有许可文件。一起构建时统一 PACE 和加密库的 ABI。

本地开发可将 `TAUCLOUD_LOCAL` 设为包含 tauRepo 和其他四个仓库的父目录绝对路径，并使用 `add_repositories("tau-local " .. path.join(os.getenv("TAUCLOUD_LOCAL"), "tauRepo"))`。配方只获取 Git 已提交内容。

仍使用旧包编号的项目应按原锁文件检出配方仓库。最后包含完整旧映射的提交为 `c0447a6a6d436dc667ec96b63c722c48ef2a6738`。

## 更新镜像

[自动同步](https://github.com/tauCloud/tauRepo/actions/workflows/sync.yml)每天 00:23 UTC 检查 [上游配方仓库](https://github.com/TabNahida/repo-xmake)，也可手动触发。镜像范围由 [mirror.json](mirror.json) 决定，包含 [pace](packages/p/pace/xmake.lua) 和 [pace-botan](packages/p/pace-botan/xmake.lua)。[镜像锁](mirror.lock.json)记录导入的提交与配方摘要。应用实际依赖另由使用方锁定。

同步任务从单个提交原样复制文件并把改动推送至 main，同步时不执行配方。安装依赖会执行配方代码，因此只镜像可信来源。

- 上游单文件配方放在 `packages/<首字母>/<包名>/xmake.lua` 并登记到镜像清单。自有包放在相同目录结构下，无需登记。
- 文件冲突、本地编辑、上游删除或额外补丁都会中止同步。接管配方时，在同一提交中移除对应清单及锁文件条目，保留原始许可。

使用 Python 3.10 以上版本及 Git 在本机验证。

```sh
python3 -B -m unittest discover -s scripts
python3 -I -B scripts/sync.py --check
```

有待同步更新时，检查命令返回 1。维护者在确认要更新工作区时才执行 `python3 -I -B scripts/sync.py`。

## 许可

原创工具与文档使用 [MIT 许可](LICENSE)。镜像配方保留[上游 MIT 声明](licenses/repo-xmake.txt)。各组件单独授权，链接和再分发前请核对相应条款。
