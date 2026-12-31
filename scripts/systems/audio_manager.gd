extends Node

enum AudioChannel { MASTER, MUSIC, SFX, DIALOGUE, AMBIENCE }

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
