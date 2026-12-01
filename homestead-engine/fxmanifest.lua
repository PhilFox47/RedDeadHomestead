fx_version 'cerulean'
game 'rdr3'
rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'
version '0.1.3'
description 'Homestead Engine - reusable Lua modules loaded into content resources'
files { 'shared/*.lua', 'client/*.lua' }
client_script 'client/devtools.lua'

dependency 'rsg-core'
server_script 'server/posse.lua'
client_script 'client/posse.lua'
