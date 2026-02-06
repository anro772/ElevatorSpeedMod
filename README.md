# Elevator Speed Mod for Abiotic Factor

A UE4SS Lua mod that significantly increases the movement speed of elevators, rail trams, and the containment lift in Abiotic Factor.

## Speed Changes

| Transport | Default Speed | Modded Speed | Multiplier |
|---|---|---|---|
| Elevators | 250 | 1000 | 4x |
| Rail Trams | 500 | 1250 | 2.5x |
| Rail Trams (unattended) | 1500 | 3750 | 2.5x |
| Containment Lift | 75 | 600 | 8x |

The mod also fixes elevator button cooldowns so they scale properly with the faster speeds, preventing the buttons from staying locked after the elevator has already arrived.

## Requirements

- [Abiotic Factor](https://store.steampowered.com/app/427410/Abiotic_Factor/)
- [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) installed for Abiotic Factor

## Installation

1. Download the `ElevatorSpeedMod` folder.
2. Place it in your UE4SS Mods directory:
   ```
   <Game Install Folder>/AbioticFactor/Binaries/Win64/ue4ss/Mods/ElevatorSpeedMod/
   ```
3. Make sure the folder structure looks like this:
   ```
   Mods/
   └── ElevatorSpeedMod/
       └── Scripts/
           └── main.lua
   ```
4. Enable the mod in `Mods/mods.txt` by adding:
   ```
   ElevatorSpeedMod : 1
   ```
5. Launch the game.

## How It Works

- Hooks into elevator and tram blueprint classes to set speeds on spawn.
- Re-applies speeds when the player loads into a world.
- Continuously enforces speeds to prevent the game from resetting them.
- Detects when elevators stop moving and resets button cooldowns so they can be pressed again immediately.

## Customization

To change the speeds, edit the values at the top of `Scripts/main.lua`:

```lua
local SPEED = 1000.0          -- Elevator speed (default: 250)
local TRAM_SPEED = 2500.0     -- Rail tram speed (default: 500)
local LIFT_SPEED = 600.0      -- Containment lift speed (default: 75)
```

## Multiplayer

This mod only needs to be installed by the **host**. All players in the session will experience the faster speeds.

## Uninstallation

Set the mod to `0` in `mods.txt` or remove the `ElevatorSpeedMod` folder from the Mods directory.
