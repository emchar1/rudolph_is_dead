extends Node

# PROPERTIES

enum AudioKey {
	BGM_ATHLETIC_INTRO,
	BGM_ATHLETIC,
	BGM_SLIDER_INTRO,
	BGM_SLIDER,
	CLOCK_TICK,
	PUNCH,
	WHACK
}

enum Music {
	NONE, BGM_ATHLETIC, BGM_SLIDER
}

enum Type {
	SOUND, MUSIC_INTRO, MUSIC_LOOP
}

var music_map := {
	Music.BGM_ATHLETIC: {
		"intro": AudioKey.BGM_ATHLETIC_INTRO,
		"loop": AudioKey.BGM_ATHLETIC
	},
	Music.BGM_SLIDER: {
		"intro": AudioKey.BGM_SLIDER_INTRO,
		"loop": AudioKey.BGM_SLIDER
	}
}

var sounds := {
	AudioKey.BGM_ATHLETIC_INTRO: {
		"type": Type.MUSIC_INTRO,
		"stream": preload("res://assets/sounds/athletic_intro.ogg")
	},
	AudioKey.BGM_ATHLETIC: {
		"type": Type.MUSIC_LOOP,
		"stream": preload("res://assets/sounds/athletic_loop.ogg")
	},
	AudioKey.BGM_SLIDER_INTRO: {
		"type": Type.MUSIC_INTRO,
		"stream": preload("res://assets/sounds/slider_intro.ogg")
	},
	AudioKey.BGM_SLIDER: {
		"type": Type.MUSIC_LOOP,
		"stream": preload("res://assets/sounds/slider_loop.ogg")
	},
	AudioKey.CLOCK_TICK: {
		"type": Type.SOUND,
		"stream": preload("res://assets/sounds/clocktick.ogg")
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
