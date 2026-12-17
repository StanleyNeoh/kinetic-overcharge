# Team voice results

The stock game/tests/communications.gd fixture sends generated samples. It checks the ally playback stream after 12 physics frames. No microphone recording was used.

| Run | Ally stream at first check | After 60 more frames | After 30 frames of repeated sends |
| --- | --- | --- | --- |
| Stock initial | Assertion at line 44, timeout | — | — |
| Stock retry 1 | Pass | — | — |
| Stock retry 2 | Assertion at line 44 | — | — |
| Logged copies 1–3 | Absent in all three | — | — |
| Extended 1 | Present | Present | Present |
| Extended 2 | Absent | Absent | Present |
| Extended 3 | Present | Present | Present |

The [logged copy](voice.gd) shows the host included the ally in recipients and the ally had a team. No enemy or viewer stream appeared in those checks. The [extended copy](burst.gd) prints the stream counts instead of asserting the first delivery. All three ended with one ally stream and zero enemy and spectator streams. Earlier frame-capped exploratory runs ended before the burst and are excluded.

These checks count stream creation. They cannot establish audible sound quality or distinguish unreliable packet loss from a game bug. A failed assertion can leave the simulation running. Use a timeout and check for SCRIPT ERROR even when the exit code is zero.
