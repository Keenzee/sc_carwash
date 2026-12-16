Config = {}

Config.Locale = 'en' -- 'en' or 'cs' (add more in locales/)
Config.Currency = '$'

-- Payment options shown in UI: { 'cash', 'bank' } or just { 'cash' }
Config.AllowedAccounts = { 'cash', 'bank' }
Config.DefaultAccount = 'cash'

Config.MaxVehicleDistance = 8.0 -- Max distance from station to detect a vehicle
Config.MaxSprayDistance = 6.0   -- Max effective distance to spray the vehicle
Config.EnableHose = true        -- Physical pressure hose from the unit to nozzle grip
Config.HoseLength = 9.0         -- Max hose reach from the unit

-- Native GTA V props (clean back, side hose mount, no external streaming needed)
Config.TerminalProp = `prop_gas_airunit01` -- alt: `prop_compressor_02`
Config.NozzleProp = `prop_cs_fuel_nozle`

-- Wash programs (duration = total active spraying time in seconds, targetDirt = 0.0 clean to 15.0 dirty)
Config.Programs = {
    {
        id = 'rinse',
        price = 25,
        duration = 10.0,
        targetDirt = 1.0,
        repairLight = false,
        stages = { 'water' }
    },
    {
        id = 'foam',
        price = 50,
        duration = 16.0,
        targetDirt = 0.0,
        repairLight = false,
        stages = { 'foam', 'water' }
    },
    {
        id = 'detail',
        price = 95,
        duration = 22.0,
        targetDirt = 0.0,
        repairLight = true,
        stages = { 'foam', 'water', 'wax' }
    }
}

-- Pre-configured GTA V Car Wash Bays (coords = position & heading facing out into the bay)
Config.Stations = {
    {
        coords = vec4(-702.25, -932.65, 18.01, 270.0), -- Little Seoul (LTD)
        spawnProp = true,
        blip = true
    },
    {
        coords = vec4(23.45, -1389.35, 28.33, 180.0), -- Strawberry (flush against green tiled wall)
        spawnProp = true,
        blip = true
    },
    {
        coords = vec4(-219.85, 6196.65, 30.49, 315.0), -- Paleto Bay (clean next to canopy pillar)
        spawnProp = true,
        blip = true
    },
    {
        coords = vec4(1696.45, 4916.15, 41.08, 235.0), -- Grapeseed
        spawnProp = true,
        blip = true
    }
}