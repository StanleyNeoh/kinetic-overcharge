# 1.1.0 · Training range and combat balance

Use the same v1.1.0 build on all peers. Older multiplayer clients cannot join these sessions.

## Training range

The hangar now offers **48 guided drills** across six chapters on a dedicated offline map. Learn ground movement, flight, tools and all three classes. Choose **Receive attack** in 25 drills to face a bot and practice counters in first person. Bots repeat their attacks, pursue you at close range and lead rocket shots. Practice using smoke to evade locks and scans, or deploy a beacon against a launch-and-lock combo. Katana users return upright after each combo. Progress saves locally, and every chapter is open from the start.

Use **Esc** or controller **Start** to choose a drill. On keyboard, **F** swaps sides where available, **Backspace** retries and **N** advances. See the [training guide](../../PLAY.md#training-range) for the full syllabus.

## Hacker

**Stall** now freezes a scanned enemy immediately. With the laser gun equipped, move the crosshair near a scanned enemy to see an amber box around their upper chest and head. The box shrinks with distance and scales with zoom. Tap **E** when it turns green. Keep tracking to hold the freeze. Breaking sight or leaving the scan starts a five-second recovery.

Beacon cores now have a team-colored outline visible through obstacles to all pilots and spectators. The outline stays visible with reduced effects enabled.

Placed and thrown aerial beacons now last **30 seconds**, up from 15 and 9 seconds respectively. Each core has **45 HP**. Shoot it down with one charged Autocannon hit, a direct rocket, a sniper shot or four laser hits. Damaged cores show their remaining HP.

Inside the 75 m field, hostile homing missiles lose guidance and fly at 25% speed. Smoke hides pilots from scans and resets exposure. Overlapping fields do not slow them further. Destroying a core ends its scan, damage bonus and missile slowdown. Each charge still returns after 15 seconds. Deploying a fourth beacon replaces the oldest.

The beacon owner now gets a body damage bonus immediately. Previously it took more than five seconds to earn a double damage bonus.

| Continuous time in one field | Body damage | Laser hit |
| --- | --- | --- |
| On entry | 1.5× | 18 HP |
| 5 seconds | 2× | 24 HP |
| 15 seconds | 3× | 36 HP |

Leaving resets that field’s timer. Only the strongest bonus applies. Headshots stay at 3×. The target sees a large warning showing the multiplier and a screen tint that intensifies with exposure. **Reduced flashes** disables the tint.

Tap the Autocannon to fire a **25 damage** round with no splash. Four body hits take down an unprotected 100 HP pilot. Hold for **0.4 seconds** and release for an explosive shot that deals 55 damage with a 7 m splash radius. Two direct body hits take down an unprotected pilot. Both modes use one round. The magazine now holds six rounds, up from four. You can fire up to four tap shots per second.

## Operator

The flamethrower uses a **40-unit tank** lasting four seconds, with a 1.5-second reload. Armor Overcharge requires at least 30 HP and sets you to **10 HP** with 80% resistance and no passive drain. Its blue flames arc with electricity, reach **24 m** and deal **15 damage per tick** from either weapon slot. Orange flames reach 12 m and deal 6 per tick. Both draw from the same tank. End armor to reload. Lightning grenades have been removed.

Armor Overcharge now takes **30 seconds** to recharge, up from 3 seconds. The cooldown starts when armor shuts down. Healing can still resume after 4 seconds.

Fire one rocket at a grounded enemy's feet to launch them upward, then lead their rise with a second rocket. Manually aimed rockets deal **double body damage (90)** on direct hits against any airborne pilot. Headshots keep their usual 3× multiplier and splash damage stays the same.

Homing missiles now use one round from the six-round rocket launcher. Press **E** and track for **0.2 seconds**, even during rocket recovery. A successful launch starts a **4-second cooldown**. A lost lock spends no ammo and lets you retry after 0.25 seconds.

Missiles lead moving targets, travel at 78 m/s and turn up to 210° per second. Direct hits deal **45 damage** even in midair. Splash damage falls from 30 to zero at 8 m. After losing guidance to smoke, cover or a beacon, missiles keep flying straight and explode on impact with obstacles or targets.

## Movement and flight HUD

Hold **Left Ctrl** on the ground to crouch at 4 m/s. This replaces the Caps Lock slow walk. Your camera and hitbox drop half a metre. Release to stand when clear of overhead cover. Tap **Ctrl** in the air to toggle wings. Controller players can hold the left stick button to crouch.

The blue flight-path cursor now appears only while gliding.

## Desktop builds

Windows and Linux can now export one universal macOS ZIP for Apple silicon and Intel Macs, including WebRTC. The [Mac playtest build](../../SETUP.md#macos-playtest-builds) uses ad hoc signing and has no Apple notarization.

[All versions](../../CHANGELOG.md) · [Previous version](../1.0.0/README.md)
