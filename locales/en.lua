Locales = Locales or {}

Locales['en'] = {
    blip_name = 'Self-Service Car Wash',
    target_label = 'Open Car Wash Terminal',
    textui_open = '[E] Open Car Wash Terminal',
    notify_title = 'Car Wash',
    no_vehicle = 'Park a vehicle closer to the wash bay first.',
    no_money = 'Insufficient funds for this wash program.',
    wash_started = 'Hold Left Click and aim at the vehicle. Walk around for faster cleaning!',
    stage_next = 'Stage complete! Switched to: %s',
    wash_done = 'Your vehicle is spotless and ready to roll!',
    wash_cancelled = 'Car wash session finished.',
    hose_too_far = 'You reached the end of the pressure hose!',

    -- Dirt status labels
    dirt_clean = 'Light Dust',
    dirt_moderate = 'Dirty',
    dirt_heavy = 'Heavy Mud',

    -- Stage names
    stage_foam = 'Active Snow Foam',
    stage_water = 'High-Pressure Rinse',
    stage_wax = 'Ceramic Wax Coat',

    -- NUI & HUD
    ui_title = 'Self-Service Car Wash',
    ui_subtitle = 'Select a wash program and payment method',
    ui_dirt_label = 'Vehicle Dirt',
    ui_cash = 'Cash',
    ui_bank = 'Bank',
    ui_close_hint = 'Press ESC to close',
    hud_stage = 'STAGE %s/%s • %s',
    hud_aiming = 'Spraying vehicle',
    hud_aim_away = 'Aim at the vehicle',
    hud_move_tip = 'Move around the car for +35% speed',
    hud_controls = '[LMB] Spray  •  [X] Finish',

    programs = {
        rinse = {
            title = 'Quick Pressure Rinse',
            description = 'Single-stage high-pressure water rinse to remove surface dust.',
            badge = '1 Stage'
        },
        foam = {
            title = 'Active Foam & Rinse',
            description = 'Coat the vehicle in thick snow foam, then blast it off with clean water.',
            badge = 'Popular'
        },
        detail = {
            title = 'Full Detailing & Ceramic Wax',
            description = 'Snow foam, pressure rinse, protective wax shine, and minor scratch buffing.',
            badge = '3 Stages'
        }
    }
}