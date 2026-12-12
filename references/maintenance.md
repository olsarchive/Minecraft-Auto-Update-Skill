# Maintenance decisions / 维护决策

Use for a nontrivial candidate, custom patch or repeat failure. Work in the current approved report; do not create a user profile or append to a permanent log without permission. Keep private paths and save identifiers out of public reports.

| Feature / 玩法 | Before and target providers | Local intent / 本地意图 | Decision and reason | Evidence and next check |
|---|---|---|---|---|
| Example: machine recipe | upstream changed recipe ID, local script replaces old ID | preserve existing input costs | adapt, not bulk overwrite | verify resolved recipe, use old machine, save and reopen |

- Bind each row to the actual instance, side, loader build, world/player where relevant, old and target hashes, enabled order, dependencies, effective configs and patch revision. Unknown means investigate, not blocked or verified.
- Explain the user benefit, breakage surface, migration or performance risk, effort to maintain, and cost of waiting. Choose **recommend / adapt / defer / replace / investigate** independently of **candidate / static / TEST / MAIN / verified behavior**. No invented score. A newer release alone is not a reason to update.
- For every local customization record origin, reason, affected features, reproducible inputs and retirement condition. If upstream now appears to fix it, compare patched vs unpatched on isolated inputs, including old save semantics. Recommend retirement only after equivalent behavior; do not remove it on metadata alone.
- Reuse a prior result only for the same relevant inputs and same assertion. Recheck dependent chains and final combined behavior after changes. A failure record includes trigger, first observable difference, cause if proven, and what change would justify retrying. Avoid repeated trials on unchanged inputs.
- Report the smallest next decision, rollback assets needed and remaining unverified scope. Any persistent change, game launch, MAIN application, friend distribution or deletion stays within its own authorization.

中文：按功能记录来源、要保留的本地目的、依赖和顺序、补丁退出条件、验证范围与下一步。推荐更新／适配／暂缓／替代／待调查与实测状态分列。作者已修的补丁先在隔离样本对照，不能自动退役。仅复用输入和断言都没变的证据；不得自行长期建档。
