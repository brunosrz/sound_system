@tool
extends Node

signal play_sfx_requested(sfx_key: String, bus: String, manager_node: Node)
signal volume_changed(bus_name: String, linear_volume: float)
signal request_audio_start

const SFX_BUS_NAME := "SFX"

@export var audio_manifest: AudioManifest
@export var sfx_player_count := 15

var _sfx_library: Dictionary = {}
var _sfx_players: Array[AudioStreamPlayer] = []


func _ready() -> void:
	play_sfx_requested.connect(_on_play_sfx_requested)
	request_audio_start.connect(_on_request_audio_start)


func _on_request_audio_start() -> void:
	_setup_audio_bus()
	_load_sfx_from_manifest()


func _setup_audio_bus() -> void:
	if AudioServer.get_bus_index(SFX_BUS_NAME) >= 0:
		return
	AudioServer.add_bus(AudioServer.get_bus_count())
	var index := AudioServer.get_bus_count() - 1
	AudioServer.set_bus_name(index, SFX_BUS_NAME)
	AudioServer.set_bus_send(index, "Master")


func _load_sfx_from_manifest() -> void:
	if audio_manifest == null:
		push_warning("SoundSys: audio manifest is missing.")
		return
	_sfx_library = audio_manifest.sfx_data
	var players := get_node_or_null("SFXPlayer")
	if players != null:
		for child in players.get_children():
			if child is AudioStreamPlayer:
				_add_player(child)
	else:
		for index in range(sfx_player_count):
			var player := AudioStreamPlayer.new()
			player.name = "SFXPlayer_%02d" % index
			add_child(player)
			_add_player(player)


func _add_player(player: AudioStreamPlayer) -> void:
	player.bus = SFX_BUS_NAME
	player.finished.connect(_on_sfx_player_finished.bind(player))
	_sfx_players.append(player)


func _on_play_sfx_requested(
	sfx_key: String, bus: String = SFX_BUS_NAME, _manager_node: Node = self
) -> void:
	if not _sfx_library.has(sfx_key):
		push_warning("SoundSys: SFX key not found: %s" % sfx_key)
		return
	var sound_ids: Array = _sfx_library[sfx_key]
	if sound_ids.is_empty():
		return
	var sound_reference := str(sound_ids.pick_random())
	var resource_path := sound_reference
	if not sound_reference.begins_with("res://"):
		resource_path = ResourceUID.get_id_path(ResourceUID.text_to_id(sound_reference))
	if resource_path.is_empty():
		push_warning("SoundSys: SFX resource is missing: %s" % sound_reference)
		return
	var stream := load(resource_path) as AudioStream
	if stream == null:
		return
	for player in _sfx_players:
		if not player.playing:
			player.stream = stream
			player.bus = bus
			player.play()
			return


func _on_sfx_player_finished(player: AudioStreamPlayer) -> void:
	player.stream = null


func apply_volume_to_bus(bus_name: String, linear_volume: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		return
	AudioServer.set_bus_volume_db(
		bus_index, linear_to_db(linear_volume) if linear_volume > 0.0 else -80.0
	)
	volume_changed.emit(bus_name, linear_volume)
