Locales = Locales or {}

Locales['cs'] = {
    blip_name = 'Samoobslužná myčka',
    target_label = 'Otevřít terminál myčky',
    textui_open = '[E] Otevřít terminál myčky',
    notify_title = 'Myčka aut',
    no_vehicle = 'Přistav vozidlo blíže k mycímu boxu.',
    no_money = 'Nemáš dostatek peněz na tento program.',
    wash_started = 'Drž levé tlačítko myši a obcházej auto pro rychlejší mytí!',
    stage_next = 'Fáze hotova! Přepnuto na: %s',
    wash_done = 'Vozidlo je dokonale čisté a navoskované!',
    wash_cancelled = 'Mytí bylo ukončeno.',
    hose_too_far = 'Dosáhl jsi maximální délky tlakové hadice!',

    -- Dirt status labels
    dirt_clean = 'Mírný prach',
    dirt_moderate = 'Špinavé',
    dirt_heavy = 'Silné bláto',

    -- Stage names
    stage_foam = 'Aktivní pěna',
    stage_water = 'Tlakový oplach',
    stage_wax = 'Keramický vosk',

    -- NUI & HUD
    ui_title = 'Samoobslužná myčka',
    ui_subtitle = 'Vyber mycí program a způsob platby',
    ui_dirt_label = 'Znečištění vozu',
    ui_cash = 'Hotovost',
    ui_bank = 'Banka',
    ui_close_hint = 'Stiskni ESC pro zavření',
    hud_stage = 'FÁZE %s/%s • %s',
    hud_aiming = 'Mytí karoserie',
    hud_aim_away = 'Namiř na vozidlo',
    hud_move_tip = 'Obcházej auto pro +35 % rychlosti',
    hud_controls = '[LMB] Stříkat  •  [X] Ukončit',

    programs = {
        rinse = {
            title = 'Rychlý tlakový oplach',
            description = 'Jednofázové opláchnutí povrchového prachu tlakovou vodou.',
            badge = '1 fáze'
        },
        foam = {
            title = 'Aktivní pěna + oplach',
            description = 'Nanesení husté aktivní pěny a následné spláchnutí čistou vodou.',
            badge = 'Oblíbené'
        },
        detail = {
            title = 'Kompletní detailing & vosk',
            description = 'Aktivní pěna, tlakový oplach, ochranný vosk a rozleštění drobných škrábanců.',
            badge = '3 fáze'
        }
    }
}