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


# ATTACK SPEED FUNCTIONS

func get_hit_cooldown() -> float:
	return COOLDOWNS[speed_level - 1]


# CRIT RATE FUNCTIONS

func get_crit_rate() -> float:
	return CRIT_RATES[crit_rate_level - 1]
