fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'Samuel'
description 'Interactive Self-Service Car Wash with Multi-Stage Foam & Rinse (Qbox / QBCore / ESX)'
version '2.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'locales/*.lua'
}

client_scripts {
    'client/main.lua'
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua'
}

ui_page 'web/index.html'

files {
    'web/index.html',
    'web/style.css',
    'web/script.js'
}

dependencies {
    'ox_lib',
    'ox_target'
}