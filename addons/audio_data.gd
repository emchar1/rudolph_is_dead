extends Node

# PROPERTIES

enum AudioKey {
	BGM_INTRO,
	BGM,
	PUNCH,
	WHACK
}

enum Music {
	NONE, BGM
}

enum Type {
	SOUND, MUSIC_INTRO, MUSIC_LOOP
}

var music_map := {
	Music.BGM: {
		"intro": AudioKey.BGM_INTRO,
		"loop": AudioKey.BGM
	}
}

var sounds := {
	AudioKey.BGM_INTRO: {
		"type": Type.MUSIC_INTRO,
		"stream": preload("res://assets/sounds/athletic_intro.ogg")
	},
	AudioKey.BGM: {
		"type": Type.MUSIC_LOOP,
		"stream": preload("res://assets/sounds/athletic_loop.ogg")
	},
	AudioKey.PUNCH: {
		"type": Type.SOUND,
		"stream": preload("res://assets/sounds/punchwhack1.ogg")
	},
	AudioKey.WHACK: {
		"type": Type.SOUND,
		"stream": preload("res://assets/sounds/punchwhack2.ogg")
	}
}
