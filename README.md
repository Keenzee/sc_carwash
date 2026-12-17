# sc_carwash

Interactive self-service car wash script for FiveM (**Qbox / QBCore / ESX**) featuring a custom NUI terminal, multi-stage washing (active snow foam, high-pressure rinse, ceramic wax), live spray progress HUD, and physical pressure hose physics.

## Dependencies

- [ox_lib](https://github.com/overextended/ox_lib)
- [ox_target](https://github.com/overextended/ox_target)
- Framework: `qbx_core`, `qb-core`, or `es_extended`

## Installation

1. Place the `sc_carwash` folder into your server's `resources` directory.
2. Make sure `ox_lib` and `ox_target` start **before** `sc_carwash` in your `server.cfg`:
   ```cfg
   ensure ox_lib
   ensure ox_target
   ensure sc_carwash
   ```
3. Configure prices, wash durations, currency, and language (`en` / `cs`) in `config.lua`.

---

## Adding a New Station

All car wash locations are defined inside the `Config.Stations` table in **`config.lua`**.

### Step 1: Get Coordinates (`vec4`)

1. Stand in-game at the spot where you want the car wash unit to be placed.
2. Position your character with their **back against the wall or pillar**, facing **out toward the parking bay** — the prop will spawn facing the same direction as your character.
3. Grab your current coordinates (`x, y, z`) and heading (`w`) using your server's position tool or debug menu and format them as **`vec4(x, y, z, heading)`**.

> **Tip:** Keep the terminal within **8 meters** (`Config.MaxVehicleDistance`) of the wash bay so it reliably detects vehicles parked there.

### Step 2: Add the Entry to `config.lua`

Open `config.lua`, find `Config.Stations`, and add a new block:

```lua
Config.Stations = {
    -- Existing stations...

    {
        coords = vec4(123.45, -456.78, 29.00, 180.0), -- Position (x, y, z) and facing direction (heading)
        spawnProp = true,                             -- true = spawns Config.TerminalProp | false = target zone only (for custom MLOs)
        blip = true                                   -- true = show map blip | false = hidden on map
    }
}
```

### Station Options

| Option | Type | Description |
| :--- | :--- | :--- |
| `coords` | `vector4` | Exact coordinates (`x, y, z`) and rotation (`w` / heading) of the terminal. |
| `spawnProp` | `boolean` | When `true`, spawns `Config.TerminalProp` (`prop_gas_airunit01`) on the ground and attaches `ox_target` to it. Set to `false` if your MLO already has a physical pay station prop (creates an `ox_target` sphere zone instead). |
| `blip` | `boolean` | Displays or hides the car wash icon on the minimap/map. |

### Step 3: Restart the Resource

Save `config.lua` and run in your server console or F8:

```text
restart sc_carwash
```

---

## Controls (During Wash)

- **Hold Left Click (`LMB`)** – Spray foam / water / wax
- **Move around the vehicle** – `+35%` cleaning speed bonus
- **Press `X`** – Cancel and finish the wash session early


---

## License

This resource is released under the **Free Community License** (see [LICENSE](LICENSE)). Free to use and modify on your own FiveM server(s); resale, monetization, or unauthorized redistribution is not permitted.
