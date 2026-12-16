# Two questions a player needs to answer

## When should the echo move?

In Closing Time, a switch to the left closes a field on the right. The field stands at x = 631. The runner has to cross it before their own recording arrives on A. A deliberate pause is a useful action, so S starts a recording while the runner is standing still.

| Recording | Replay observation | Outcome |
|---|---|---|
| Move left immediately | At 7.00 s the runner is still at x = 614. A is active. | The field blocks the route. |
| Wait 1.40 s, then move left | At 0.99 s the runner is at x = 682.8 and A is off. At 2.20 s A is on. | The runner is safely across when the field closes. |

These are simulation samples from the [paired regression](evidence/qa/closing-time.txt). The [test](../tests/run.gd) checks both the crossing and the later activation. Exit-only checks would miss an inversion that made the field permanently passable.

Keep the minus sign visible over this field. Keep the room-specific hint about recording a wait. The player can predict the direction of the effect and still needs to work out the timing.

## Can I record another route?

The loop number includes the current runner. A player on loop 2 has one saved route. The original small marks encoded both the number of saved recordings and room capacity. A separate label now states both explicitly. This costs a little horizontal space while keeping the switch letters unobstructed in the center.

| Window | Original | Updated |
|---|---|---|
| 1152 × 648 | [Before](evidence/ui/before-01-normal.png) | [After](evidence/ui/after-01-normal.png) |
| 768 × 432 | [Before](evidence/ui/before-01-small.png) | [After](evidence/ui/after-01-small.png) |

In [First Trace](evidence/ui/full-01.png), **1/1 SAVED** means undo will free a slot. In [Afterglow](evidence/ui/no-slots-07.png), **NO SLOTS** means the player has to race the pulse. In [Last Signal](evidence/ui/final-16.png), the count fits beside all four switch indicators. The value comes directly from the active room and saved routes, so it updates after a retry or undo.

The evidence above comes from scripted runs and screen captures. A useful playtest question is whether a first-time player can explain these two states without opening the controls.
