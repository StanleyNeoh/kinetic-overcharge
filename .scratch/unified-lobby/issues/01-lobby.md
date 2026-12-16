# Unified lobby and game modes
Status: ready-for-agent
Claimed by: Codex
Resolution: Closed

Verify local play, host authority, guest synchronization, courses and settings.

## Comments

Godot checks passed for lobby, 266 team rules, moving bot freeze, movement, trials, communications, flight effects and eight-client ENet and WebRTC on hosted and dedicated servers. Rendered class lineup via tests/suits.gd. Physical microphone and public internet sessions remain untested.
Follow-up checks cover all three home portraits with the shared suit model, plus silent armor drain and real damage feedback.
Rendered and verified bullet and blast marks and home loadouts. Verified 275 team checks, including nine pellets, 30-tick cadence, remapped abilities and decoy flight. All four eight-client transport and hosting combinations synchronized the decoy. Removed wall running and wall jump afterward. Movement passed 65 checks including gliding and free look at a wall. Host and guest builds must match the revised movement snapshot format.
Verified beacon warning on the eight-client host and both HUD states in rendered captures. All 281 team checks and 28 practice checks passed. Confirmed automatic shotgun fire on host and guest. Checked all three centered home portraits at 1280 by 720.
