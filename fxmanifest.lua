fx_version "cerulean"
lua54 'yes'

game "gta5"
dependency "es_extended"

ui_page 'web/build/index.html'

client_script "client/**/*"
server_scripts {
  "config.lua",
  "server/**/*",
}

files {
	'web/build/index.html',
	'web/build/**/*',
}
