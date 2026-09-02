# Minecraft 实例更新安全流程

[English README](README.md)

这是一个可复用的 [Codex skill](https://developers.openai.com/codex/skills/)，用于评估 Minecraft 实例更新；它不会把启动器里的“可更新”标记当作兼容性的证明。

它覆盖已有存档的完整安全链路：盘点、候选分类、隔离副本测试、主实例应用、旧世界验证与临时文件清理。支持任意启动器或手动组装的实例。

## 覆盖范围

- Mod 与其依赖库 jar
- 资源包、模型、动画、字体、语言包
- 光影包、渲染器桥接/连接器、光影专用设置
- 世界数据包与全局数据包
- KubeJS、CraftTweaker、LootJS、默认配置及其他自定义脚本
- 本地补丁、改名文件及无法识别来源的内容

## 核心安全规则

- 有新版只代表“候选”，必须在真实旧世界测试通过才算可用。
- 有重要存档的整合包不要使用批量“全部更新”。
- 每次只在隔离副本中测试一条紧密相关的依赖链或内容面。
- 未获得用户明确许可前，主实例不做任何改动。
- 全流程模式下，主世界验证通过后，只清理本轮生成的测试与回滚产物。
- 永远不要上传或提交世界存档、启动器数据库、日志、凭据、个人路径或生成的审计报告。

## 安装

将整个仓库目录放入 Codex skill 目录：

```text
~/.codex/skills/minecraft-mod-update-safety/
```

如果你的环境不会自动发现新 skill，请重启或重新加载 Codex。

## 快速开始

附带的 Modrinth 审计脚本只会查找候选更新，不会改动实例：

```powershell
./scripts/audit-modrinth-candidates.ps1 `
  -InstancePath 'D:\Minecraft\MyInstance' `
  -MinecraftVersion '1.21.1' `
  -Loader neoforge `
  -WorldPath 'D:\Minecraft\MyInstance\saves\MyWorld'
```

脚本会盘点可由 Modrinth 识别的 jar 与 zip 内容，并生成 JSON 审计结果。它不会下载、替换、启用、禁用或删除任何文件。

之后请按照 [`SKILL.md`](SKILL.md) 处理每个候选：先读本地数据，再在隔离副本测试对应链路，进入旧世界验证；得到许可后才应用已测试文件，最后验证和清理。

## 结果标签

| 标签 | 含义 |
| --- | --- |
| `already current` | 没有匹配的更高版本。 |
| `candidate` | 存在匹配的新版本，但尚未测试。 |
| `verified target` | 已测试的兼容版本；它可以不是官方最新版。 |
| `blocked` | 已找到明确的加载器、依赖、数据、配置、脚本或玩法冲突。 |
| `unknown source` | 本地文件无法匹配到权威发布源。 |
| `manual verification required` | 本地补丁或自定义内容需要人工检查。 |

## 环境要求

- 审计脚本需要 PowerShell 5.1 或更高版本
- 使用审计脚本时需要访问 Modrinth API
- 使用 skill 本身不需要 GitHub

## 边界

该 skill 提供可复用的安全流程，并不承诺所有更新一定兼容。光影、自定义资源包、数据包、脚本配方、世界生成和复杂 mod 交互仍需要针对实际内容做视觉与玩法验证。

## 贡献规则

贡献应保持启动器无关、稳定性优先。不要提交真实玩家数据、本机路径、世界存档、凭据、启动器数据库或生成的报告。

## 许可证

MIT，见 [LICENSE](LICENSE)。
