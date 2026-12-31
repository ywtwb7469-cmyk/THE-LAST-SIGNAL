extends Node

enum AudioChannel { MASTER, MUSIC, SFX, DIALOGUE, AMBIENCE }

signal noise_emitted(world_position: Vector3, strength: float, noise_kind: String)

var channel_volume := {
    AudioChannel.MASTER: 1.0,
    AudioChannel.MUSIC: 0.75,
    AudioChannel.SFX: 0.9,
    AudioChannel.DIALOGUE: 1.0,
    AudioChannel.AMBIENCE: 0.8
}
var _music_player: AudioStreamPlayer
var _current_music_chapter := ""
var _music_generation := 0
var _music_fade: Tween

func _ready() -> void:
    _ensure_audio_buses()
    _load_saved_channel_volumes()
    _music_player = AudioStreamPlayer.new()
    _music_player.name = "ChapterAmbientMusic"
    _music_player.bus = "Music"
    add_child(_music_player)
    _apply_music_volume()

func _ensure_audio_buses() -> void:
    # Keep the built-in Master bus and create independent routed buses once.
    for bus_name in ["Music", "SFX", "Dialogue", "Ambience"]:
        var bus_index := AudioServer.get_bus_index(bus_name)
        if bus_index == -1:
            AudioServer.add_bus()
            bus_index = AudioServer.bus_count - 1
            AudioServer.set_bus_name(bus_index, bus_name)
        AudioServer.set_bus_send(bus_index, "Master")
    AudioServer.set_bus_name(0, "Master")

func _load_saved_channel_volumes() -> void:
    if not is_instance_valid(SettingsManager):
        return
    channel_volume[AudioChannel.MASTER] = clampf(float(SettingsManager.get_setting("master_volume", 1.0)), 0.0, 1.0)
    channel_volume[AudioChannel.MUSIC] = clampf(float(SettingsManager.get_setting("music_volume", 0.75)), 0.0, 1.0)
    channel_volume[AudioChannel.SFX] = clampf(float(SettingsManager.get_setting("sfx_volume", 0.9)), 0.0, 1.0)
    channel_volume[AudioChannel.DIALOGUE] = clampf(float(SettingsManager.get_setting("dialogue_volume", 1.0)), 0.0, 1.0)
    channel_volume[AudioChannel.AMBIENCE] = clampf(float(SettingsManager.get_setting("ambience_volume", 0.8)), 0.0, 1.0)
    _apply_all_bus_volumes()

func _bus_name(channel: AudioChannel) -> String:
    match channel:
        AudioChannel.MUSIC: return "Music"
        AudioChannel.SFX: return "SFX"
        AudioChannel.DIALOGUE: return "Dialogue"
        AudioChannel.AMBIENCE: return "Ambience"
        _: return "Master"

func _apply_all_bus_volumes() -> void:
    AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), get_channel_volume(AudioChannel.MASTER))
    AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), get_channel_volume(AudioChannel.MUSIC))
    AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("SFX"), get_channel_volume(AudioChannel.SFX))
    AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Dialogue"), get_channel_volume(AudioChannel.DIALOGUE))
    AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Ambience"), get_channel_volume(AudioChannel.AMBIENCE))
    _apply_music_volume()

func _apply_music_volume() -> void:
    if _music_player != null:
        _music_player.volume_db = 0.0

func set_channel_volume(channel: AudioChannel, value: float) -> void:
    channel_volume[channel] = clampf(value, 0.0, 1.0)
    var bus_index := AudioServer.get_bus_index(_bus_name(channel))
    if bus_index >= 0:
        AudioServer.set_bus_volume_linear(bus_index, get_channel_volume(channel))
    var setting_keys := {
        AudioChannel.MASTER: "master_volume",
        AudioChannel.MUSIC: "music_volume",
        AudioChannel.SFX: "sfx_volume",
        AudioChannel.DIALOGUE: "dialogue_volume",
        AudioChannel.AMBIENCE: "ambience_volume"
    }
    if setting_keys.has(channel):
        SettingsManager.set_setting(str(setting_keys[channel]), get_channel_volume(channel))

func get_channel_volume(channel: AudioChannel) -> float:
    return float(channel_volume.get(channel, 1.0))

func play_at_player(stream: AudioStream, world_position: Vector3, channel: AudioChannel = AudioChannel.SFX) -> AudioStreamPlayer3D:
    if stream == null:
        return null
    var player := AudioStreamPlayer3D.new()
    player.stream = stream
    player.bus = _bus_name(channel)
    player.finished.connect(player.queue_free)
    var scene := get_tree().current_scene
    if scene == null:
        player.free()
        return null
    scene.add_child(player)
    player.global_position = world_position
    player.play()
    return player

func play_sfx(kind: String, world_position: Vector3 = Vector3.ZERO, volume_scale: float = 1.0, emit_noise: bool = true) -> void:
    var frequency := 440.0
    var duration := 0.12
    var volume := 0.18
    match kind:
        "shot":
            frequency = 115.0
            duration = 0.19
            volume = 0.32
        "reload":
            frequency = 620.0
            duration = 0.09
            volume = 0.16
        "interact":
            frequency = 760.0
            duration = 0.07
        "pickup":
            frequency = 880.0
            duration = 0.16
        "damage":
            frequency = 82.0
            duration = 0.22
            volume = 0.25
        "flashlight":
            frequency = 520.0
            duration = 0.045
        "enemy_down":
            frequency = 180.0
            duration = 0.28
        "terminal":
            frequency = 1040.0
            duration = 0.14
            volume = 0.13
        "footstep":
            frequency = 95.0
            duration = 0.055
            volume = 0.08
        "footstep_wet":
            frequency = 82.0
            duration = 0.07
            volume = 0.09
        "footstep_tile":
            frequency = 175.0
            duration = 0.065
            volume = 0.08
        "footstep_gravel":
            frequency = 125.0
            duration = 0.09
            volume = 0.1
        "footstep_metal":
            frequency = 235.0
            duration = 0.075
            volume = 0.11
        "footstep_stone":
            frequency = 145.0
            duration = 0.07
            volume = 0.09
        "door":
            frequency = 150.0
            duration = 0.24
            volume = 0.2
        _:
            frequency = 440.0
    var stream := _load_sfx_stream(kind)
    if stream == null:
        stream = _make_tone(frequency, duration, volume, kind == "shot" or kind == "damage" or kind in ["footstep_wet", "footstep_gravel", "footstep_metal"])
    var player := AudioStreamPlayer3D.new()
    player.stream = stream
    player.volume_db = linear_to_db(maxf(0.001, clampf(volume_scale, 0.0, 1.0)))
    player.bus = "SFX"
    player.finished.connect(player.queue_free)
    var scene := get_tree().current_scene
    if scene == null:
        player.free()
        return
    scene.add_child(player)
    player.global_position = world_position
    player.play()
    if emit_noise and kind in ["footstep", "footstep_wet", "footstep_tile", "footstep_gravel", "footstep_metal", "footstep_stone", "shot", "reload", "interact", "door"]:
        noise_emitted.emit(world_position, clampf(volume_scale, 0.0, 1.0), kind)

func _load_sfx_stream(kind: String) -> AudioStreamWAV:
    var sfx_paths := {
        "pickup": "res://assets/audio/sfx/pickup.wav",
        "terminal": "res://assets/audio/sfx/terminal.wav",
        "interact": "res://assets/audio/sfx/terminal.wav",
        "flashlight": "res://assets/audio/sfx/flashlight.wav",
        "door": "res://assets/audio/sfx/door.wav",
        "footstep": "res://assets/audio/sfx/footstep_concrete.wav",
        "footstep_tile": "res://assets/audio/sfx/footstep_concrete.wav",
        "footstep_stone": "res://assets/audio/sfx/footstep_concrete.wav",
        "footstep_gravel": "res://assets/audio/sfx/footstep_concrete.wav",
        "footstep_wet": "res://assets/audio/sfx/footstep_wet.wav",
        "footstep_metal": "res://assets/audio/sfx/footstep_metal.wav",
        "radio_static": "res://assets/audio/sfx/radio_static.wav"
    }
    var path := str(sfx_paths.get(kind, ""))
    if path.is_empty() or not ResourceLoader.exists(path):
        return null
    return load(path) as AudioStreamWAV

func _make_tone(frequency: float, duration: float, volume: float, rough: bool) -> AudioStreamWAV:
    var sample_rate := 22050
    var frame_count := maxi(1, int(sample_rate * duration))
    var bytes := PackedByteArray()
    bytes.resize(frame_count * 2)
    for i in range(frame_count):
        var t := float(i) / float(sample_rate)
        var envelope := 1.0 - float(i) / float(frame_count)
        var wave := sin(TAU * frequency * t)
        if rough:
            wave = wave * 0.65 + sin(TAU * frequency * 2.73 * t) * 0.2 + sin(TAU * frequency * 4.1 * t) * 0.15
        var sample := int(clampf(wave * envelope * volume, -1.0, 1.0) * 32767.0)
        bytes.encode_s16(i * 2, sample)
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = sample_rate
    stream.stereo = false
    stream.data = bytes
    return stream

func play_chapter_music(chapter_id: String) -> void:
    if _music_player == null or _current_music_chapter == chapter_id:
        return
    var frequencies := Vector3(43.0, 64.5, 86.0)
    match chapter_id:
        "silent_hospital":
            frequencies = Vector3(48.0, 72.0, 96.0)
        "forgotten_city":
            frequencies = Vector3(55.0, 82.5, 110.0)
        "last_signal_project":
            frequencies = Vector3(39.0, 58.5, 78.0)
        "truth":
            frequencies = Vector3(36.0, 54.0, 72.0)
    _current_music_chapter = chapter_id
    _music_generation += 1
    var token := _music_generation
    var next_stream := _load_chapter_music(chapter_id, frequencies)
    if _music_fade != null and _music_fade.is_running():
        _music_fade.kill()
    _music_fade = create_tween()
    if _music_player.playing:
        _music_fade.tween_property(_music_player, "volume_db", -36.0, 0.65)
        _music_fade.tween_callback(_replace_music_stream.bind(next_stream, token))
    else:
        _music_player.volume_db = -36.0
        _replace_music_stream(next_stream, token)

func _load_chapter_music(chapter_id: String, fallback_frequencies: Vector3) -> AudioStreamWAV:
    var music_paths := {
        "awakening": "res://assets/audio/music/chapter_01_awakening.wav",
        "silent_hospital": "res://assets/audio/music/chapter_02_silent_hospital.wav",
        "forgotten_city": "res://assets/audio/music/chapter_03_forgotten_city.wav",
        "last_signal_project": "res://assets/audio/music/chapter_04_last_signal_project.wav",
        "truth": "res://assets/audio/music/chapter_05_truth.wav"
    }
    var path := str(music_paths.get(chapter_id, ""))
    if path.is_empty() or not ResourceLoader.exists(path):
        return _make_ambient_stream(fallback_frequencies)
    var stream := load(path) as AudioStreamWAV
    if stream == null or stream.data.is_empty():
        return _make_ambient_stream(fallback_frequencies)
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin = 0
    stream.loop_end = stream.data.size() / 2
    return stream

func _replace_music_stream(next_stream: AudioStream, token: int) -> void:
    if token != _music_generation or not is_instance_valid(_music_player):
        return
    _music_player.stream = next_stream
    _music_player.bus = "Music"
    _music_player.play()
    _music_fade = create_tween()
    _music_fade.tween_property(_music_player, "volume_db", 0.0, 1.1)

func _make_ambient_stream(frequencies: Vector3) -> AudioStreamWAV:
    var sample_rate := 22050
    var frame_count := sample_rate * 4
    var bytes := PackedByteArray()
    bytes.resize(frame_count * 2)
    for i in range(frame_count):
        var t := float(i) / float(sample_rate)
        var slow_breath := 0.68 + 0.32 * sin(TAU * 0.25 * t)
        var wave := sin(TAU * frequencies.x * t) * 0.46
        wave += sin(TAU * frequencies.y * t) * 0.30
        wave += sin(TAU * frequencies.z * t) * 0.16
        var sample := int(clampf(wave * slow_breath * 0.11, -1.0, 1.0) * 32767.0)
        bytes.encode_s16(i * 2, sample)
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = sample_rate
    stream.stereo = false
    stream.data = bytes
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin = 0
    stream.loop_end = frame_count
    return stream
