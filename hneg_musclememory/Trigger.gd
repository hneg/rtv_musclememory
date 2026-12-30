extends RefCounted
# Raises a lowered weapon with the fire button. The press that raised the weapon does
# not fire: without this an automatic weapon would start shooting on the way up.

const LOW := 1
const HIGH := 2
const SEMI := 1                  # slotData.mode

var gameData := preload("res://Resources/GameData.tres")

var _settings
var _raising := false            # the button is still down from raising the weapon
var _raised_at := 0              # milliseconds


func _init(settings) -> void:
	_settings = settings


# Called in place of the game's FireInput, every physics frame in which the weapon could
# fire. Returns true if the game should not look at the fire button in this frame.
func handle(rig) -> bool:
	var just_pressed := Input.is_action_just_pressed("fire")
	if _raising:
		if Input.is_action_pressed("fire") and not just_pressed:
			return _keep_raising(rig)
		_raising = false

	if not just_pressed or _settings.fire_button == "off" or not _is_lowered():
		return false
	gameData.weaponPosition = HIGH
	_raising = true
	_raised_at = Time.get_ticks_msec()
	return true


func _is_lowered() -> bool:
	return gameData.weaponPosition == LOW and not gameData.isAiming \
			and not gameData.isCanted and not gameData.isInspecting


func _keep_raising(rig) -> bool:
	if _settings.fire_button != "raise_fire" \
			or Time.get_ticks_msec() - _raised_at < _settings.raise_time * 1000.0:
		return true
	_raising = false
	# The player may have lowered the weapon again in the meantime.
	if _is_lowered():
		return true
	# Automatic fire only needs the button to be down, so the game handles it. For a
	# single shot it wants a new press, so do here what it does on one.
	if rig.slotData.mode == SEMI and rig.slotData.chamber and rig.slotData.state != "Jammed":
		rig.FireEvent()
		rig.fireImpulse = 0.1
		rig.fireRate = 0.1
		return true
	return false
