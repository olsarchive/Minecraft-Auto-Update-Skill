# Preserve the player's settings / 设置保护

If present, also read the local incident notes in `references/settings-reset-gate.md` before any change. Never export private records. / 本地如有旧版设置事故记录，操作前一并核对，记录只留本机。

This is a manual verification step, not a background service. Keep a private byte backup of the original files before an authorized change; a digest is not a backup. Use a different baseline for each real instance, including TEST. The baseline contains local options, paths and potentially private values; never commit, upload or include it in a friend pack.

From the skill directory with Python 3.11+, specify a new private file in an existing directory outside the game. Example (replace the paths):

```text
python scripts/settings_guard.py snapshot /game/TEST /private/TEST-before.json
python scripts/settings_guard.py check /game/TEST /private/TEST-before.json
```

1. With the game closed, record identity and approved changes, save options/config and snapshot. Missing, empty or ambiguous options block a clean claim. Without an old baseline you cannot infer the user's original choices.
2. Check after every launch or resource reload **even on failure**, and again after clean exit. The title screen can look normal after selected resource packs and custom keys were silently reset. Do not rebaseline over a failure.
3. Exit 0: no semantic change in covered options or file digests. Exit 1: diff to inspect, not automatic damage. Exit 2: verification unavailable. Check the actual output and exit. A byte-only change may be formatting. Compare every difference against the approved scope. Check order, compatibility acknowledgments, language, video, shaders, keys and client settings together.
4. Coverage: field values in options.txt, raw binding duplicates, digests of config files, options*.txt and shaderpacks text/JSON/properties. Inspect changes to those files against the original at field level. Separately check mod-specific locations, key contexts/modifiers, actual pack presence, runtime load order and rendering. Same hashes alone cannot prove those. Run on stable files; repeat if the game was writing.
5. Unexpected differences or incomplete checks block ready-to-play and friend exports. Identify the reset trigger first. Propose only affected fields for recovery, preserve newer intentional edits and approved new bindings; resolve new conflicts on the new action. Never wholesale replace options.txt. Back up current settings before an authorized repair and repeat verification. Friends retain their own settings.

中文：启动前单独保留原件，按实例建立外部私有基线。每次启动、重载（含失败）以及退出后重查。0 仅表示覆盖范围无差异，1 有差异须核对，2 无法验收。按键、视频、资源顺序和不兼容确认、语言、光影和配置一起查；文件摘要变化需回到原件逐字段审查。不覆盖整份设置，不把个人设置带入朋友包。
