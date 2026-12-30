# h- Stuff: Muscle Memory

Small gunplay fixes for things your hands should just know. The fire button raises a lowered gun, and your sight and laser stay the way you left them.

## Features

- **Fire button raises the gun:** press fire with the gun lowered and it comes up. That press doesn't shoot, the next one does.
- **Remembers your sight:** if you use the small red dot on an HMR, you're still on it after switching guns or loading a map. You can also choose to always start with the primary or the secondary sight.
- **Remembers your laser:** an OZ5 or AN-15 left on stays on through gun switches and map loads.
- **Per weapon:** each type of weapon has its own memory, and it survives quitting the game.

## Settings (Mod Configuration Menu)

| Setting | Default | |
|---|---|---|
| Fire button on a lowered weapon | Raise | Does nothing / Raise / Raise, then fire if held |
| Raise time | 0.3 s | For "Raise, then fire if held": how long to hold before it shoots |
| Sight to start with | Last used | Last used / Primary / Secondary |
| Remember laser | On | |

## Requirements

- Metro Mod Loader 3.5.0 or later
- Mod Configuration Menu (optional; without it the defaults are used)

## Install

Drop `hneg_musclememory.vmz` into `<Steam>\steamapps\common\Road to Vostok\mods\`.

It can be added or removed at any time. Your saves are not touched.

## Tech talk

- Uses Metro hooks only, no replaced game scripts. `WeaponRig.FireInput` uses a replace hook, which only one mod can own. If another mod has it, only the fire button feature is disabled.
- The game builds the held weapon anew on every switch and load, which resets the sight and laser. The mod stores them in `user://hneg_musclememory.cfg` by weapon type, so two guns of the same type share their memory.
- Modded optics work if they use the game's own secondary sight fields, and modded lasers if they are built like the game's.
