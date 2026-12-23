# 石冢 · 后山古墓

[TARP](https://jointarp.party) 官方示例模组，使用简化改编的《石冢》（Cairn）第一版规则，仅用于快速体验 TARP 的冒险内容与玩法，支持独行或两人同行。规则以本模组手册为准，完整原版规则请参阅 Cairn 第一版 SRD。

后山滑坡露出一座古墓，前来寻宝的你听见门内深处传来求救声。带上有限的照明与工具，探索墓道、应对危险，寻找归途。

模组提供两名预设角色，包含探索、交涉、战斗与资源管理。玩法说明见 [模组概览](module/概览.md) 和 [玩家手册](module/玩家手册.md)。

## 导入

从本仓库的 [Releases](https://github.com/joinTARP/cairn-houshan-tomb/releases) 下载 `.tarp` 文件，并使用同版本 `.sha256` 核对下载。

```sh
shasum -a 256 -c cairn-houshan-tomb-v1.0.0.tarp.sha256
```

校验成功后，在 TARP 中选择「导入模组 → .tarp」。也可以把仓库中的 `module/` 作为本地文件夹导入。

测试使用的 TARP 版本：CLI 0.1.0。

## 本地打包

先提交需要发布的文件。脚本只读取 HEAD，使用 Bash、Git、Python 3、tar、zstd 和 shasum。TOML 入口需要 Python 3.11 或更高版本，可通过 `PYTHON=python3.13` 指定解释器。

```sh
PYTHON=python3.13 bash scripts/package.sh
```

输出为 `dist/cairn-houshan-tomb-vX.Y.Z.tarp` 和对应的 `.sha256`。模组 ID 取 GitHub 的 `joinTARP/cairn-houshan-tomb`。包采用 PAX tar 和 Zstd 级别 3，根目录包含 `manifest.json`（formatVersion 为 1、id、version）、完整的 `module/` 和 `LICENSE`。

## 发布

准备发布时更新 `module/module.toml` 的版本，校验并验收后提交。PR 和推送到 `main` 时，Actions 会打包并检查解压内容。发布时，在已推送到 `main` 的验收提交上创建与模组版本一致的标签。例如发布 1.0.0 时执行：

```sh
git tag -a v1.0.0 -m "发布后山古墓 v1.0.0"
git push origin refs/tags/v1.0.0
```

工作流检查提交属于 `main` 历史、版本匹配且包内无符号链接或子模块，再创建 GitHub Release，附上模组包和校验文件。已发布版本需要修改时请递增版本号。自动打包检查不覆盖游戏内容校验和开局试玩。

## 授权

原规则由 Yochai Gal 创作，来源为 [Cairn 第一版 SRD](https://cairnrpg.com/first-edition/cairn-srd/)。本模组由 joinTARP 改编和整理，内容采用 [CC BY-SA 4.0](LICENSE)，图片由 AI 生成或编辑，详见 [素材说明](素材说明.md)。
