# Minecraft Instance Update Safety

[中文说明](README.zh-CN.md)

A reusable [Codex skill](https://developers.openai.com/codex/skills/) for evaluating Minecraft instance updates without treating a launcher update badge as proof of compatibility.

It covers the complete safety path for existing worlds: inventory, candidate classification, disposable-clone testing, main-instance application, real-world verification, and cleanup. It applies to any launcher or manually assembled instance.

## What It Covers

- Mods and required library jars
- Resource packs, models, animations, fonts, and language packs
- Shader packs, renderer bridges, and shader-specific settings
- World and global datapacks
- KubeJS, CraftTweaker, LootJS, default configs, and other custom scripts
- Locally patched, renamed, or otherwise unidentifiable files

## Safety Rules

- A newer release is only a candidate until it is tested against the real existing world.
- Do not use a bulk `Update all` action for a modpack with worlds that matter.
- Test one dependency chain or content surface at a time in a disposable clone.
- Keep the main instance untouched until the user explicitly approves application.
- In a full-cycle handoff, remove only run-specific test and rollback artifacts after the main world passes verification.
- Never publish or commit worlds, launcher databases, logs, credentials, personal paths, or generated audit reports.

## Install

Copy this repository folder into your Codex skills directory:

```text
~/.codex/skills/minecraft-mod-update-safety/
```

Restart or reload Codex if your environment does not discover skills dynamically.

## Quick Start

Use the included Modrinth audit script to identify *candidates* without changing the instance:

```powershell
./scripts/audit-modrinth-candidates.ps1 `
  -InstancePath 'D:\Minecraft\MyInstance' `
  -MinecraftVersion '1.21.1' `
  -Loader neoforge `
  -WorldPath 'D:\Minecraft\MyInstance\saves\MyWorld'
```

The script inventories Modrinth-identifiable jars and zip content. Its JSON output is audit-only: it does not download, replace, enable, disable, or delete anything.

For every candidate, follow the workflow in [`SKILL.md`](SKILL.md): inspect local data, test the appropriate chain in a disposable clone, enter the existing world, apply only tested files after approval, then verify and clean up.

## Result Labels

| Label | Meaning |
| --- | --- |
| `already current` | No matching newer file exists. |
| `candidate` | A matching newer release exists but is untested. |
| `verified target` | A tested compatible version; it can be older than the official latest. |
| `blocked` | A concrete loader, dependency, data, config, script, or gameplay conflict was found. |
| `unknown source` | The local file cannot be matched to an authoritative release. |
| `manual verification required` | A local patch or custom content surface requires human review. |

## Requirements

- PowerShell 5.1+ for the audit helper
- Network access to the Modrinth API when using the audit helper
- GitHub is not required to use the skill

## Scope Limits

The skill provides a reproducible safety workflow, not universal compatibility guarantees. Visual and gameplay checks remain necessary for the actual updated content, especially shader packs, custom resource packs, datapacks, scripted recipes, world generation, and mod interactions.

## Contributing

Keep contributions launcher-agnostic and stability-first. Do not add examples containing real player data, local machine paths, worlds, credentials, launcher databases, or generated reports.

## License

MIT. See [LICENSE](LICENSE).
