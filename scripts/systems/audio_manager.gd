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

func set_channel_volume(channel: AudioChannel, value: float) -> void:
    channel_volume[channel] = clampf(value, 0.0, 1.0)

func get_channel_volume(channel: AudioChannel) -> float:
    return float(channel_volume.get(channel, 1.0))

func play_at_player(stream: AudioStream, world_position: Vector3, channel: AudioChannel = AudioChannel.SFX) -> AudioStreamPlayer3D:
    if stream == null:
        return null
    var player := AudioStreamPlayer3D.new()
    player.stream = stream
    player.volume_db = linear_to_db(maxf(0.001, get_channel_volume(channel) * get_channel_volume(AudioChannel.MASTER)))
    player.global_position = world_position
    player.finished.connect(player.queue_free)
    get_tree().current_scene.add_child(player)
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
        "door":
            frequency = 150.0
            duration = 0.24
            volume = 0.2
        _:
            frequency = 440.0
    var stream := _make_tone(frequency, duration, volume * clampf(volume_scale, 0.0, 1.0), kind == "shot" or kind == "damage")
    var player := AudioStreamPlayer3D.new()
    player.stream = stream
    player.volume_db = linear_to_db(maxf(0.001, get_channel_volume(AudioChannel.SFX) * get_channel_volume(AudioChannel.MASTER)))
    player.global_position = world_position
    player.finished.connect(player.queue_free)
    get_tree().current_scene.add_child(player)
    player.play()
    if emit_noise and kind in ["footstep", "shot", "reload", "interact", "door"]:
        noise_emitted.emit(world_position, clampf(volume_scale, 0.0, 1.0), kind)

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
