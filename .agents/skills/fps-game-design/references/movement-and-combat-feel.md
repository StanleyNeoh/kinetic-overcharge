# Movement and combat feel

Trace input event, accepted command, simulation result, visible response, audio and recovery. Identify the first mismatch before changing movement constants. Record device, frame cadence, physics tick rate, display scale and host or guest role.

| Symptom | Isolate first |
|---|---|
| Aim changes after resize | Replay the same unscaled mouse distance at two resolutions. Compare yaw at equal sensitivity, FOV and zoom. For sticks compare equal deflection over equal time. |
| Missed jump or Wall run | Sweep input one tick at a time across contact and release. Record buffer expiry, contact normal, attachment and grace period. |
| Boost feels weak | Compare open air and near terrain, initial velocity, thrust direction, HP change and feedback when looking away from the pulse. |
| Glide feels unpredictable | Repeat a dive, fold, recovery and Backwards glide. Compare trajectory and indicated travel while turning the view. |
| Shot feels late | Separate trigger response, projectile travel, authoritative hit and confirmation. Check repeated fire at different render rates. |

Compare the same route with effects reduced and normal. On a guest, inspect correction and repeated cues separately. Measure an actual display or recording before claiming end-to-end latency. Use fps-shooter for weapon timing, damage and recoil calculations.
