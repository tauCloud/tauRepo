# 用指定的 Git 提交构建 FIN 示例

[English](README.md) · [配方仓库说明](../../README.zh-CN.md)

在 tauRepo 根目录开始，准备 Git、Xmake 3 和 C++23 工具链。[示例工程](../../tests/fin/xmake.lua)从当前检出的仓库读取配方，并请求指定提交的 tauFIN。

![配方版本和组件提交是两个独立的输入](../diagrams/resolution.svg)

## 1. 查看版本来源

用 `git rev-parse HEAD` 查看配方仓库的提交。示例中的 `add_requires` 行给出组件提交。[FIN 配方](../../packages/t/taufin/xmake.lua)默认从 GitHub 读取源码。已有可信的本地 `tauFIN` 克隆时，可把 `TAUCLOUD_LOCAL` 设为其父目录的绝对路径，确保本地仓库包含该提交。

## 2. 编译并运行

```sh
xmake f -P tests/fin -y
xmake build -P tests/fin
xmake run -P tests/fin fin-consumer
```

成功时退出码为 0。[main.cpp](../../tests/fin/main.cpp) 解析 `127.0.0.1:8080`，创建协议栈，再解析 `::1`。程序无需 TUN 设备，成功时没有额外输出。

## 3. 用到自己的项目

把完整的组件提交号写入项目的 Xmake 依赖。将示例里的相对仓库路径改为[项目声明](../../README.zh-CN.md)，在目标上保留 `add_packages("taufin")`。若使用 `source_only = true` 只安装源码，需要自行构建这些源码，或改用默认配方链接静态库。
