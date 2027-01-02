# Modpack lag: test the reported action

Read only the matching case. Diagnosis is read-only. Keep the main guide's approval, settings, old-world and rollback gates for changes. Never start generation to investigate a rendering complaint.

## Pick one comparison

| Symptom | First comparison on an isolated copy | What would change the diagnosis? |
|---|---|---|
| Stuttering while walking | Same path, view and shader; compare frame-time spikes with integrated-server tick times. | Smooth ticks with bad frames point toward rendering; a stalled host can look like network lag even to its owner. |
| Riding stops at a frontier | Same speed on a known route and an unvisited route, then repeat the latter. Compare tick stalls, chunk requests and distant detail separately. | A warm route improving does not prove a patch worked. Compare cold runs from equivalent starting states. |
| A specific interaction freezes everyone | Match the action timestamp to the first blocking call on the server thread in an existing profile. | Compare a no-action interval. A mod name in a stack or aggregate CPU time alone is not attribution. |

Keep one evidence row per case: input fingerprint (build, relevant config, world state) · action and duration · before → after · first distinct error and count · verdict. Filter logs by phase, dimension, exception and first relevant mod frame. Reuse unchanged evidence, not a previous verdict after a relevant input changes.

## When a mounted flight is the benchmark

1. Freeze the seed, untouched route, build, settings and shader. Restore the same starting copy for each variant. Separate loading and icon rebuilds, first flight and repeat. Run an unchanged control, not just two candidates.
2. Use the actual rider and input path. Check control, mount identity on both sides, sustained displacement, altitude and achieved speed. A held key, a mounted flag or scripted position changes do not demonstrate fast flight. Compare the same speed band and distance for each mount and dimension.
3. Sample a point ahead of the mount, separately from the view edge. Count server-ready, sendable (including missing neighbours), client-present and actually visible independently. Record the denominator and missed observations. A server-ready chunk may still be unsendable. Never bypass readiness checks to reduce misses.
4. Record frame times and tick times separately. Verify display activity and OS foreground ownership during the run, not just game focus. If they disagree, reject the FPS comparison, finish saving and restore the fixture. Don't infer another machine's FPS. Diagnose presentation waits separately from terrain generation.
5. On turns, dismount, dimension changes and exit, verify temporary requests drain, unrelated work progresses and saves complete. Compare repeated control terrain samples before attributing a difference. A warm pass, successful launch or normal exit cannot override a cold failure.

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
