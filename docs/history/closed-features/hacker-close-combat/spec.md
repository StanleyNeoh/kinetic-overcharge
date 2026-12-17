# Hacker buffs for 1.2.2

Give Hacker a close-range option before a beacon is in place. Keep the laser beam, hit detection and damage unchanged.

## Autocannon

Tap for one explosive round. Charge for five instant laser shots in a tight spread reaching 180 m. Each beam matches a tap round for 25 body damage and a 3 m explosion. Try 0.8 seconds to fully charge, up from 0.4 seconds. Early release fires the explosive tap shot.

[05 – Rework Autocannon fire modes](issues/05-autocannon.md)

## Stall and aerial beacons

Try widening the initial Stall aim radius from 0.38 m to 0.50 m around the head and upper chest. Keep the existing tracking tolerance after connection. The HUD should show the wider target area.

Increase the field radius of placed and thrown beacons from 75 m to 90 m for playtesting. This extends scans, Stall eligibility, damage bonus coverage and missile jamming. Keep the physical core size and health unchanged.

Try increasing maximum throw speed from 18 to 63 m/s (3.5×). Keep short throws controllable and tap placement stationary.

[02 – Improve Stall acquisition](issues/02-stall.md) · [03 – Expand beacon coverage and speed up throws](issues/03-beacons.md)

## Beacon visibility

Give Hacker time to act on scans before the beacon gives away its position. Scans still start immediately. Never show beacon locations or coverage circles on the minimap. Keep scanned pilot contacts and the owner's countdown.

After five continuous seconds inside a field, that pilot keeps the in-world highlight for the rest of that beacon's lifetime, even outside the field. Leaving earlier resets progress. Scans and damage bonuses still end on exit. The physical core remains visible in direct sight and can be destroyed from the start.

[04 – Delay beacon highlights](issues/04-beacon-visibility.md)
