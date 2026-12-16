# Echo Protocol verification

Game revision [b4aeb42](https://github.com/ErmishinS/echo-protocol/commit/b4aeb42f20acaa6f2530427b9d36a29223886d8f) ran on macOS with Godot 4.8 Standard on 17 December 2026. [Reproduction steps](QA.md) and [test output](evidence/qa/checks.txt) are included.

| Check | Observed result |
|---|---|
| Campaign | 16 of 16 scripted routes reached their exits. |
| Optional detours | All 16 shard routes collected the item and cleared the room. |
| Scene and input | 23 checks passed, including menu locks, saving, retry, undo, hints, focus, timing assist and profile readback. |
| Inverse field | [Immediate and delayed replays](evidence/qa/closing-time.txt) produced the expected opposite outcomes. |
| Negative control | With the 1.4 second wait temporarily removed from the paired test, both crossing assertions failed. Restoring the delay returned the suite to zero failures. |
| Shard persistence | Using a fresh temporary profile, the shard was provisional until clear, survived retry and was present on disk after the clear. |
| Interface | [Comparison captures](design-decisions.md) show both window sizes. The full count stays after retry, zero capacity has a distinct label, and four signals fit in the final chamber. |
| Visual replay | Both graphical runs cleared the last chamber at 1152 × 648 and 768 × 432. |

## Scope

These checks use scripted inputs and temporary profiles. The focus test calls the focus-loss handler directly. The visual test opens chambers in an isolated session. Human playtests, physical controller checks and a native Windows launch remain unverified.

The sandboxed macOS run also reported a system certificate lookup diagnostic during engine startup. The offline test suites completed and returned success.
