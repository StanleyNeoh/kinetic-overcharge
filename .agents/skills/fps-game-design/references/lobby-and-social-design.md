# Lobby and social design

Design the smallest room that can start the selected mode. Sketch a host view and a guest view of the same roster. Keep the objective, map, population, roles and next action visible together.

| State | Host action | Guest feedback |
|---|---|---|
| Locally playable | Launch solo where valid, add bots or invite | Show joinability only after a usable code exists |
| Missing opponent | Put the reason and remedy beside Start | Offer the eligible team or show who can fill it |
| Ready | Show the chosen rules and a single start action | Explain whether to ready up or wait for host |
| Countdown | Lock incompatible edits or cancel explicitly | Show time and the reason for any interruption |
| Returning | Preserve compatible choices and invite path | Show changes since the previous match |

Use team columns for team modes, a participant list for individual trials and paired roles for Pursuit. Label host, bot difficulty, spectators and connection state independently of team color. Keep identity stable while people move between teams. Include individual mute where voice exists.

For coordinated starts decide whether explicit readiness is worth the delay. Define which rule or roster changes invalidate it. A bot should never require a human ready input. For drop-in play prefer clear join state and spawn timing.

Try adding a bot to the wrong side, moving the only opponent to spectator, swapping to a two-player mode with extra pilots, and losing a guest at countdown zero. Check that both peers see the same remedy and only one match starts.
