# Minecraft 实例更新安全流程

[English README](README.md)

这是一个可复用的 Agent Skill，用于评估 Minecraft 实例更新；它不会把启动器里的“可更新”标记当作兼容性的证明。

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
- 默认保留备份，验证通过后仅清理用户明确批准的临时产物。删除备份须另获授权并有可靠的替代恢复方式。
- 永远不要上传或提交世界存档、启动器数据库、日志、凭据、个人路径或生成的审计报告。

## Agent 兼容性

流程本身可移植：以 [`SKILL.md`](SKILL.md) 和独立的 PowerShell 审计脚本为准，不局限于 Codex。

| Agent 环境 | 使用方式 |
| --- | --- |
| 原生支持 Skills | 将整个目录安装到该 Agent 文档规定的 skills 目录，并在评估 Minecraft 更新时调用它。 |
| Codex | 安装到 `~/.codex/skills/minecraft-mod-update-safety/`。可选的 `agents/openai.yaml` 仅提供 Codex 的显示元数据。 |
| 不原生支持 Skills | 克隆或复制本仓库，并明确要求 Agent 在改动 Minecraft 实例前先阅读和遵循 [`SKILL.md`](SKILL.md)。 |

Agent 需要具备本地文件检查能力、必要时运行 PowerShell 的能力，并且在改动主实例前请求授权。具体安装目录和调用方式以所用 Agent 的文档为准。

## 在 Codex 中安装

将整个仓库目录放入 Codex skill 目录：

```text
~/.codex/skills/minecraft-mod-update-safety/
```

如果 Codex 不会自动发现新 skill，请重启或重新加载。其他 Agent 请按上面的兼容性表接入，不使用此 Codex 专用路径。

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

## 新增保护

- 离线盘点：`./scripts/audit-modrinth-candidates.ps1 -InstancePath ./instance -Offline`。联机会发送文件哈希，须先核实并明确指定游戏版本和加载器。默认向控制台输出 JSON 数组，可指定输入目录之外的新文件 `-OutputPath`。散装目录需人工检查；查询失败不等于已是最新。
- [设置保护](references/settings-check.md) 与[维护决策](references/maintenance.md)：失败启动也检查，按收益、保档风险、补丁退出条件决定是否值得更新。
- 离线测试：`python -B -m unittest discover -s tests -v`。使用合成样本，不启动游戏，不证明实际兼容。

## 环境要求

- 审计脚本需要 PowerShell 5.1 或更高版本
- 仅在线查候选时需要访问 Modrinth API；设置检查与测试使用 Python 3.11+
- 使用该流程不需要 GitHub，也不依赖 Codex

## 边界

该 skill 提供可复用的安全流程，并不承诺所有更新一定兼容。光影、自定义资源包、数据包、脚本配方、世界生成和复杂 mod 交互仍需要针对实际内容做视觉与玩法验证。

## 贡献规则

贡献应保持启动器无关、稳定性优先。不要提交真实玩家数据、本机路径、世界存档、凭据、启动器数据库或生成的报告。

## 许可证

MIT，见 [LICENSE](LICENSE)。
