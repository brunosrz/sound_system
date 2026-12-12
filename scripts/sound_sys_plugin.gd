@tool
extends EditorPlugin

const PLUGIN_NAME = "SoundSys"
const AUTOLOAD_NAME = "SoundSys"
const AUTOLOAD_PATH = "res://addons/sound_system/scenes/sound_sys.tscn"
const AUTOLOAD_SETTING = "autoload/%s" % AUTOLOAD_NAME

var _registered_autoload := false


func _enter_tree():
	if ProjectSettings.has_setting(AUTOLOAD_SETTING):
		print("SoundSys Plugin: Using project autoload '%s'." % AUTOLOAD_NAME)
		return

	add_autoload_singleton(AUTOLOAD_NAME, AUTOLOAD_PATH)
	_registered_autoload = true
	print("SoundSys Plugin: Autoload '%s' added." % AUTOLOAD_NAME)


func _exit_tree():
	if not _registered_autoload:
		return

	remove_autoload_singleton(AUTOLOAD_NAME)
	_registered_autoload = false
	print("SoundSys Plugin: Autoload '%s' removed." % AUTOLOAD_NAME)
