@tool
extends EditorScript

const MANIFEST_SAVE_PATH = "res://addons/sound_system/resources/audio_manifest.tres"

@export var sfx_root_path: String = "res://addons/sound_system/assets/sfx/"


func _run():
	print("Generating AudioManifest...")

	var audio_manifest = AudioManifest.new()

	_scan_and_populate_library(sfx_root_path, audio_manifest.sfx_data)

	ResourceSaver.save(audio_manifest, MANIFEST_SAVE_PATH)
	print("AudioManifest generated and saved to: %s" % MANIFEST_SAVE_PATH)


func _scan_and_populate_library(current_path: String, library: Dictionary):
	var dir = DirAccess.open(current_path)
	if not dir:
		printerr("GenerateAudioManifest: Failed to open directory: %s" % current_path)
		return

	dir.list_dir_begin()
	var file_or_dir_name = dir.get_next()
	while file_or_dir_name != "":
		if dir.current_is_dir():
			_scan_and_populate_library(current_path.path_join(file_or_dir_name), library)
		elif file_or_dir_name.ends_with(".ogg") or file_or_dir_name.ends_with(".wav"):
			var resource_path = current_path.path_join(file_or_dir_name)
			var uid = ResourceLoader.get_resource_uid(resource_path)
			print("  - Debug: Resource Path: %s, Raw UID: %s" % [resource_path, str(uid)])
			if uid != -1:
				var relative_dir_path = current_path.replace(sfx_root_path, "").trim_suffix("/")
				var final_key = ""

				if not relative_dir_path.is_empty():
					final_key = relative_dir_path.replace("/", "_").to_lower()
				else:
					final_key = file_or_dir_name.get_basename().to_lower()

				if not library.has(final_key):
					library[final_key] = []
				library[final_key].append("uid://%s" % str(uid))
				print("  - Added SFX '%s' with UID: uid://%s" % [final_key, str(uid)])
		file_or_dir_name = dir.get_next()
