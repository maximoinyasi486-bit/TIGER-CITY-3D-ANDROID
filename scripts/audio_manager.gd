extends Node
## Original procedural sound effects for TIGER CITY 3D. No external audio assets required.

const SAMPLE_RATE := 22050
const MAX_PLAYERS := 6
var players: Array[AudioStreamPlayer] = []
var streams: Dictionary = {}
var next_player := 0
var sound_enabled := true
var master_db := -7.0

func _ready() -> void:
	for index in MAX_PLAYERS:
		var player := AudioStreamPlayer.new()
		player.name = "SFXPlayer%d" % index
		player.volume_db = master_db
		add_child(player)
		players.append(player)
	streams["ui"] = _make_tone([660.0], 0.075, 0.22, 0.0)
	streams["build"] = _make_tone([440.0, 554.0, 659.0], 0.24, 0.28, 0.025)
	streams["save"] = _make_tone([523.0, 659.0, 784.0], 0.32, 0.24, 0.035)
	streams["error"] = _make_tone([180.0, 130.0], 0.22, 0.28, 0.015)
	streams["demolish"] = _make_tone([330.0, 220.0, 145.0], 0.28, 0.3, 0.018)

func play_sfx(kind: String) -> void:
	if not sound_enabled or not streams.has(kind) or players.is_empty():
		return
	var player := players[next_player]
	next_player = (next_player + 1) % players.size()
	player.stop()
	player.stream = streams[kind]
	player.play()

func set_sound_enabled(enabled: bool) -> void:
	sound_enabled = enabled
	if not enabled:
		for player in players:
			player.stop()

func _make_tone(frequencies: Array[float], duration: float, amplitude: float, gap: float) -> AudioStreamWAV:
	var frames_per_tone := int(SAMPLE_RATE * duration / float(frequencies.size()))
	var gap_frames := int(SAMPLE_RATE * gap)
	var total_frames := frames_per_tone * frequencies.size() + gap_frames * (frequencies.size() - 1)
	var bytes := PackedByteArray()
	bytes.resize(total_frames * 2)
	var frame := 0
	for tone_index in frequencies.size():
		var frequency := frequencies[tone_index]
		for local_frame in frames_per_tone:
			var t := float(local_frame) / SAMPLE_RATE
			var progress := float(local_frame) / maxf(1.0, float(frames_per_tone))
			var envelope := minf(1.0, minf(progress * 18.0, (1.0 - progress) * 12.0))
			var sample := clampf((sin(TAU * frequency * t) + sin(TAU * frequency * 2.0 * t) * 0.12) * amplitude * envelope, -1.0, 1.0)
			bytes.encode_s16(frame * 2, int(sample * 32767.0))
			frame += 1
		if tone_index < frequencies.size() - 1:
			for gap_index in gap_frames:
				bytes.encode_s16(frame * 2, 0)
				frame += 1
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = bytes
	return stream
