extends RefCounted
class_name WeaponStats

# PROPERTIES

# Main Stats
var damage_level: int = 1
var speed_level: int = 1
var crit_rate_level: int = 1

# Lookup Tables
const COOLDOWNS := [0.5, 0.4, 0.35, 0.3, 0.25, 0.2, 0.15, 0.1]
const CRIT_RATES := [0.05, 0.08, 0.1, 0.15, 0.2, 0.25, 0.3, 0.35]
const DAMAGE_TIERS := [
	{"force": 0.1, "min": 5, "max": 8},
	{"force": 0.2, "min": 8, "max": 10},
	{"force": 0.4, "min": 10, "max": 15},
	{"force": 0.8, "min": 15, "max": 20},
	{"force": 1.6, "min": 20, "max": 25},
	{"force": 3.2, "min": 25, "max": 30},
	{"force": 5.4, "min": 30, "max": 40},
	{"force": 8.0, "min": 50, "max": 80}
]

# Lower/upper bounds of force_magnitudes by dmg level taken from sample data.
const FORCE_BOUNDS := [
	Vector2(152, 953),
	Vector2(364, 2165),
	Vector2(2127, 6174),
	Vector2(2889, 12536),
	Vector2(3788, 20637),
	Vector2(9854, 54966),
	Vector2(11617, 71533),
	Vector2(15021, 123372),
]


# LEVEL FUNCTIONS

func increment_damage(amount: int) -> void:
	damage_level = clampi(damage_level + amount, 1, DAMAGE_TIERS.size())


func increment_speed(amount: int) -> void:
	speed_level = clampi(speed_level + amount, 1, COOLDOWNS.size())


func increment_crit_rate(amount: int) -> void:
	crit_rate_level = clampi(crit_rate_level + amount, 1, CRIT_RATES.size())


# DAMAGE FUNCTIONS

func get_damage_force() -> float:
	return DAMAGE_TIERS[damage_level - 1]["force"]


func get_damage_min() -> int:
	return DAMAGE_TIERS[damage_level - 1]["min"]


func get_damage_max() -> int:
	return DAMAGE_TIERS[damage_level - 1]["max"]


## Calculates HP Damage based on force applied from the mouse input.
## normalized_intensity = log(force / low_force) / log(high_force / low_force)
## damage = lerp(min_damage, max_damage, clamp(t, 0, 1))
func calculate_damage(magnitude: float) -> float:
	var index := damage_level - 1
	var tier: Dictionary = DAMAGE_TIERS[index]
	var bounds: Vector2 = FORCE_BOUNDS[index]
	
	var normalized_intensity := (
		log(maxf(magnitude, bounds.x) / bounds.x) 
		/
		log(bounds.y / bounds.x)
	)
	
	var intensity := clampf(normalized_intensity, 0.0, 1.0)
	
	return lerpf(float(tier["min"]), float(tier["max"]), intensity)


# ATTACK SPEED FUNCTIONS

func get_hit_cooldown() -> float:
	return COOLDOWNS[speed_level - 1]


# CRIT RATE FUNCTIONS

func get_crit_rate() -> float:
	return CRIT_RATES[crit_rate_level - 1]
