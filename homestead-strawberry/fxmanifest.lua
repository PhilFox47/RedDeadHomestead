fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
lua54 'yes'
version '0.4.0'
description 'Homestead Valentine content - A Late Wagon and The Missing Payroll'
dependencies { 'homestead-engine', 'rsg-core', 'rsg-target', 'rsg-npcdialog' }
shared_scripts {
    '@homestead-engine/shared/bootstrap.lua',
    '@homestead-engine/shared/objectives.lua',
    'config.lua', 'quests/a_late_wagon.lua', 'quests/a_missing_payroll.lua'
}
server_scripts {
    '@homestead-engine/server/storage.lua',
    '@homestead-engine/server/coop.lua',
    '@homestead-engine/server/encounters.lua',
    '@homestead-engine/server/runtime.lua',
    'server.lua'
}
client_scripts {
    '@homestead-engine/client/entities.lua',
    '@homestead-engine/client/cleanup.lua',
    '@homestead-engine/client/markers.lua',
    '@homestead-engine/client/encounters.lua',
    '@homestead-engine/client/runtime.lua',
    'client.lua'
}
