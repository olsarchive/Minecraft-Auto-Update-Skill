# Modpack lag: test the reported action

Read only the matching case. Diagnosis is read-only. Keep the main guide's approval, settings, old-world and rollback gates for changes. Never start generation to investigate a rendering complaint.

## Pick one comparison

| Symptom | First comparison on an isolated copy | What would change the diagnosis? |
|---|---|---|
| Stuttering while walking | Same path, view and shader; compare frame-time spikes with integrated-server tick times. | Smooth ticks with bad frames point toward rendering; a stalled host can look like network lag even to its owner. |
| Riding stops at a frontier | Same speed on a known route and an unvisited route, then repeat the latter. Compare tick stalls, chunk requests and distant detail separately. | A warm route improving does not prove a patch worked. Compare cold runs from equivalent starting states. |
| A specific interaction freezes everyone | Match the action timestamp to the first blocking call on the server thread in an existing profile. | Compare a no-action interval. A mod name in a stack or aggregate CPU time alone is not attribution. |

Keep one evidence row per case: input fingerprint (build, relevant config, world state) · action and duration · before → after · first distinct error and count · verdict. Filter logs by phase, dimension, exception and first relevant mod frame. Reuse unchanged evidence, not a previous verdict after a relevant input changes.

## Distant Horizons and dimensions

- Check effective settings and renderer startup. **Visible LODs**, **background LOD building** and **persistent playable chunks** answer different questions. Check the installed version's generation plan and chunk mode together. Do not infer generation from a radius or a toggle.
- Include background workers for dimensions the player never entered. Sample a comparable interval after joining. Normal exit plus a passing probe still fails if a new recurring error is present.
- Counterexample: two plans (`SURFACE_ONLY`, `CHUNKS_ONLY`) with `PRE_EXISTING_ONLY` both reached the same rough-generator constructor. In `northstar:earth_orbit`, Villager News' `JavaSulfurSurfaceRules.adapt` passed an empty sequence: `Need at least 1 rule for a sequence`. Reverting background generation to the prior `DISABLED` plan stopped that loop while the renderer still initialized. This is containment for that combination, not a universal preset or a generator fix. Retry only with a changed cause or testable hypothesis.
- For pregeneration, estimate missing chunks and storage for a specific dimension, center, shape and radius first. Get explicit approval for permanent world writes and a restorable backup. A bounded job does not follow the player. Reverting a config cannot unwrite chunks.

## Check the actual fix

- **Proximity checks:** trace the getter, not just its “do not create” flag. Test a loaded target is still found and a missing one does not force a load. Check requests and timings as well as counts: ten scans with unchanged chunk count alone cannot prove smooth flight. Check mounted return, passengers and saved identity across dimensions where relevant.
- **Periodic scans:** compare typed selection with the old result in a loaded area; check opt-outs and unloading. A “ready” line is not evidence if the first tick falls back to a broad scan.
- **External checks:** separate blocking I/O from server-thread inventory changes. Test duplicate clicks, denial, timeouts, hand changes, disconnect, reconnect and shutdown between approval and grant using a fixture. Verify no duplicate or lost grant. In-memory approval is not durable. Report any uncovered window; never spend a real entitlement as a probe.

Report injection, successful action and player-perceived improvement separately. If no comparable timings exist, report the observed behavior, not an FPS gain.
