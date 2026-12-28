## Plays short sounds, also several at the same time.
extends AudioStreamPlayer

const DIE: AudioStream = preload("res://assets/sounds/die.wav")
const FLIP: AudioStream = preload("res://assets/sounds/flip.wav")
const OOPS: AudioStream = preload("res://assets/sounds/oops.wav")
const BITE: AudioStream = preload("res://assets/sounds/bite.wav")
const SWALLOW: AudioStream = preload("res://assets/sounds/swallow.wav")
const LAUGH: AudioStream = preload("res://assets/sounds/laugh.wav")
const TOOTHACHE: AudioStream = preload("res://assets/sounds/toothache.wav")
const CHOOSE: AudioStream = preload("res://assets/sounds/choose.wav")
const COUNT: AudioStream = preload("res://assets/sounds/count.wav")
const CHEER: AudioStream = preload("res://assets/sounds/cheer.wav")
## Softer than the files themselves, in decibels: about half as loud.
const VOLUME: float = -9.0
## A cheerful scale of five notes, in half tones above the first one.
const SCALE: Array[int] = [0, 2, 4, 7, 9]


func _ready() -> void:
	var voices: AudioStreamPolyphonic = AudioStreamPolyphonic.new()
	voices.polyphony = 12
	stream = voices
	volume_db = VOLUME
	play()


func play_sound(sound: AudioStream, pitch: float = 1.0) -> void:
	if sound != null:
		(get_stream_playback() as AudioStreamPlaybackPolyphonic).play_stream(sound, 0.0, 0.0, pitch)


## Every next piece sounds a little higher.
func play_count(index: int) -> void:
	var half_tones: int = SCALE[index % SCALE.size()] + 12 * (index / SCALE.size())
	play_sound(COUNT, pow(2.0, half_tones / 12.0))
