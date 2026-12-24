# Doe Valley Departure

A single-player challenge for Project Zomboid Build 42. Choose one of five underground shelters, stock your pack and decide when to leave. A furnished **’85 Chevy Complete Repair Step Van** waits outside.

## Requirements

- Project Zomboid **42.22.0 or later** in the Build 42 series
- **Nomad Wheels** (`NomadWheels`) for the walkable van interior
- **’85 Chevrolet Step-Van Expanded** (`85chevyStepVanexpanded`) and its dependencies

This repository contains only the challenge. Install both required mods separately before starting a new world.

## Installation

1. Copy the [42 folder](42/) into `Zomboid/mods/DoeValleyDeparture/`. The mod file should be at `Zomboid/mods/DoeValleyDeparture/42/mod.info`.
2. Enable the required mods, then enable **Doe Valley Departure**.
3. Start a new game from **Solo → Challenges → Doe Valley Departure**.
4. Choose a shelter before creating your character.

## Find your van

| Shelter | Inside | Where to look outside |
| --- | --- | --- |
| Doe Valley | Compact fallout shelter with a kitchenette | South of the entrance |
| Riverside | Locker room, office kitchen and gym storage | Through the east doors upstairs |
| Rosewood Bakery | Bakery kitchen, ham radio and a converted break room | East of the south storefront |
| West Farmhouse | Textile workshop and separate storeroom | Parallel to the porch in the east yard |
| South Woods | Private bedroom, gear room and clay workshop | East of the surface building |

The van starts repaired, unlocked and half full of fuel. Its parking spot leaves the game’s marked vehicle bays free. Use the rear doors to enter the living quarters. If parking is blocked, the challenge tries two nearby spots and keeps checking while the area is loaded. The key appears in your inventory when the van spawns.

## Shelter supplies

You start with a charged flashlight. Each shelter has four 15 L water jugs, filled bottles, ready-to-eat food, a wood stove with fuel and fire starters, a lantern, batteries and a packed emergency bag.

The supplies are designed to last one survivor **about three weeks**. Traits, activity and sandbox settings affect how long they last. Water and electricity follow the usual shutoff rules.

Shelter setup runs once per world. Reloading or creating another character in the same world won't replenish supplies or give you a second van. Existing worlds keep their original maps and vehicles.

## Optional vehicle loadouts

During a Doe Valley Departure challenge, Guns of Marz and its SWMG dependency add loaded presets and ammunition to the Complete Repair van and Ford Transcontinental trailer. The van and right trailer locker carry the CAR-15, M24 and M1903. The left trailer locker carries the AK-74, Glock 17 and Benelli M4. Missing kits are skipped. These packs are optional.

Only the original, empty lockers receive items on first loot. Picking up a locker or reloading a world does not replenish it. Ordinary Sandbox worlds retain empty storage even when the challenge mod is enabled. Use Nomad Wheels 1.0.1 or later for this separation.

## Offline tests

Run `lua tests/shelters.lua` from the repository root with Lua 5.1 or later. The tests simulate all five starts, blocked parking, key delivery, reloads and respawns. Check vehicle entry and exit in the game.

Run `lua tests/loadouts.lua` and `lua tests/lockers.lua` for preset resolution, challenge isolation and first-fill checks. Optionally pass a file of installed full item names to the loadout test.
