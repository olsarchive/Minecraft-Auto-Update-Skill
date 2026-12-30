---
name: minecraft-mod-update-safety
description: "Use when auditing, testing or applying Minecraft updates, or diagnosing modpack lag, flight stalls and Distant Horizons conflicts. Covers existing worlds, scripts, resources and shaders on any launcher."
---

# Minecraft Instance Update Safety

Safely identify which updates are actually usable for a specific Minecraft instance. "Update" means every installed component that can affect the instance, not only code mods: mods and libraries, resource packs, shader packs, world datapacks, global datapacks, KubeJS/custom scripts, and their compatibility content. A launcher update arrow, a release page, or a version number is only a candidate, never compatibility proof.

## Decide before changing anything

For lag or flight stalls, start with [one workload comparison](references/performance.md), not a release scan. Return the changed input, measured effect, first new failure and untested behavior; keep raw logs local.

For upstream pack migrations use a three-way comparison (author old/new and local), not a list of latest releases. For individual updates follow this workflow. Confirm the plan and authorization first; audit-only never implies installation or cleanup.

Use the [maintenance decisions](references/maintenance.md) for upgrade value, local patch retirement, reuse of verified work and conditions for retry. For a localized request limit active testing to affected chains plus their interactions. Present a short decision and concrete reason, not a score.

Before changes or launch read [settings protection](references/settings-check.md). Run [settings_guard.py](scripts/settings_guard.py) before and after every launch/reload including failures, then recheck after exit. Missing evidence or unintended resets block delivery.

## Scope and authorization

- Locate the actual instance directory. Do not assume a launcher layout; accept any launcher or a manually assembled instance.
- Record the Minecraft version, loader family and exact loader build. Separate client-only code mods from mods required by the world/server.
- Identify the real world to test and preserve custom configs, datapacks, scripts, resource packs, shaders, launcher metadata, and their enabled/ordered state.
- Treat every updateable component below as in scope, even when a launcher groups it under a non-mod tab:
  - `mods/*.jar` and any bundled/required library jars.
  - `resourcepacks/*` including model, animation, language, and local support packs.
  - `shaderpacks/*`, shader bridges/connectors, and shader-specific configs.
  - Per-world `datapacks/*`, global datapacks, Open Loader-style content, and selected-pack ordering stored in world data.
  - KubeJS, CraftTweaker, LootJS, defaultconfigs, and other custom scripts/config content when an upstream update depends on or changes them.
- Treat local patches, manually renamed files, and files from unknown sources as first-class inventory items. They are not safe to skip merely because an update service cannot identify them.
- Treat audit, disposable-clone testing, main-instance application, and cleanup as separate authorization boundaries. Main-instance writes require explicit user approval.
- Default to `retain-for-review`. Only use `full-cycle handoff` for explicitly approved cleanup of listed temporary artifacts. "Ready to play" is not deletion permission. Removing backup material requires separate explicit approval and a verified independent recovery path.
- Never use an update-all command or a launcher bulk-update button for a modpack with existing worlds.

## 1. Discover candidates

1. Inventory the actual contents of `mods`, `resourcepacks`, `shaderpacks`, and the selected world's `datapacks`; record enabled state and load order. Do not rely only on launcher metadata or UI rows.
2. Read local logs, configs, scripts, pack metadata, world data, and mod metadata first. Include compatible add-ons and required libraries in the same dependency chain.
3. Use official project APIs or release pages for the source that owns each file. For Modrinth-identifiable jars and zip packs, optionally run [scripts/audit-modrinth-candidates.ps1](scripts/audit-modrinth-candidates.ps1). Start with `-Offline` to inventory without network access. Online lookup shares hashes with Modrinth; confirm the exact game version and loader first. Review the latest channel and compatibility rather than assuming beta or newer means preferable. No matches, lookup_error, unknown and manual items need investigation. Without -OutputPath JSON goes to stdout. Keep optional reports private, new and outside the inputs; supply -WorldPath for the selected world's datapacks. Inspect directories, configs, disabled files and other sources separately.
4. Label every result precisely:
   - `already current`: no matching newer file exists.
   - `candidate`: a newer matching release exists but has not been tested.
   - `verified target`: tested compatible version; may deliberately be below official latest.
   - `blocked`: loader, dependency, data, config, script, or gameplay conflict found.
   - `unknown source`: cannot match the current file to an authoritative release; do not guess.
   - `manual verification required`: local patch or custom content whose upstream update may change the interaction surface; preserve it and test its load order.

Do not conflate official latest with verified target. State both versions whenever they differ.

## 2. Build a disposable test

- Confirm the main game is closed before copying it. Do not terminate unknown Java processes; identify the command line and target instance first.
- Create a clearly named disposable clone outside the main instance. Copy the required `mods`, `config`, `resourcepacks`, `shaderpacks`, selected world including datapacks, scripts, and needed launcher files. Never mirror a clone back to production.
- Test one dependency chain or content surface at a time. Update tightly coupled mods together only when compatibility metadata or release notes require it. Test a resource pack with its current local support packs and order; test a shader pack with its actual renderer/bridge and shader settings; test datapacks against the real old world.
- Preserve evidence: current/new file names and hashes, pack order, log excerpts, config or data writes, old-world login result, and a targeted visual/gameplay check for the updated content.

## 3. Test the real world

- Launch the clone into the selected existing world. A menu launch or a clean new world is insufficient.
- Passing requires all of the following: no fatal loading error; a completed player login in the log; no unintended config reset/migration; no unintended semantic loss or migration of world/player data; no missing registry, recipe, datapack, or required feature errors in the updated group.
- For resource packs: retain intended selection/order, check the affected models, animations, textures, fonts, and language entries. For shader packs: retain intended selection/settings and check world rendering, UI, water/transparency, and affected mod renderers. For datapacks/scripts: run reload only where the content supports it, then verify recipes, loot, spawning, and world behavior that the pack owns.
- Treat warnings according to impact. Known non-fatal rendering warnings can be reported, but functional degradation, automatic schema migration, missing content, or unresolved errors block a stability-first update.
- If a candidate fails, reset the clone from the untouched main instance before testing another group.

## 4. Apply to the main instance

Only run this phase after explicit user approval.

1. Confirm no game process is using the main instance.
2. Recheck the approved input hashes and stop on drift. Create a private timestamped rollback copy outside the instance covering replaced files and any affected world/player data and a manifest with `old -> new` mappings, file hashes, original directories, and resource/shader pack order where relevant.
3. Confirm every candidate source exists and every installed target resolves to exactly one file before any rename or copy.
4. Disable or move aside only the replaced files using a non-loadable suffix or the timestamped backup. Copy only the tested replacements. Do not alter unrelated configs, worlds, datapacks, resource packs, shaders, launcher settings, or mods.
5. Verify expected counts by content type: new files, inactive old files, backup files, manifest rows, and preserved pack order. Report the backup path.

## 5. Verify, clean up, and hand off

- Launch the **main** instance and verify it loads the new component versions and enters the selected old world without a fatal/error state caused by the update. Repeat the targeted visual/gameplay check for every non-code content item updated.
- `retain-for-review`: retain the clone and rollback backup after reporting a successful main-world verification.
- `full-cycle handoff`: clean only the explicitly authorized subset. First confirm the main instance entered the selected old world, remains healthy long enough for the targeted checks, and no game process is using the disposable clone. Then enumerate and resolve every deletion target to an absolute path.
- In `full-cycle handoff`, remove only run-specific artifacts created by this workflow: the disposable clone, run-specific staging/download directory, and run-specific disabled-old-file directory. Do not delete the main instance, its world, user-created disabled mods, shared launcher files, unrelated instances, or a previously existing backup.
- Verify each target no longer exists, calculate reclaimed space, and report it. Keep the final report's exact version mappings in the conversation; preserve recovery manifests with their backups.
- Hand off a playable state: do not leave a stale launcher process record, a running clone, or a pending migration dialog. If the user asked to play immediately, launch the main instance once cleanup is complete and confirm the normal launch reaches the intended menu or old-world login.

## Report format

Lead with the decision and unresolved risk. Group the supporting evidence into four sections:

1. **Verified target versions**: component type, installed safe version, whether or not newest.
2. **Officially newer but blocked**: component type, exact newer version, and exact reason.
3. **Already current / false UI update rows**: component type and no real update required.
4. **Unknown, manual, or untested**: component type, source/patch status, and what is missing before a decision.

State the completion mode, whether the main instance changed, whether main-world verification passed, the exact cleanup targets, reclaimed space, and whether the final main instance is ready to play. For friend synchronization, provide a small patch zip or exact version list, not a full pack export unless requested.
