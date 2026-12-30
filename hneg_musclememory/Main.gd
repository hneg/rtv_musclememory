extends Node
# Muscle Memory: small gunplay conveniences.
#   - The fire button raises a lowered weapon.
#   - Optics with a secondary sight keep the sight that was used last.
#   - Weapon lasers stay on through weapon switches and loading.
#
# Hook names must be LITERAL lowercase strings in .hook("...") calls: the mod
# loader scans the source for them to know which game methods to wrap.
#
# Files:
#   Settings.gd   settings and their MCM page
#   Trigger.gd    raising the weapon with the fire button
#   Memory.gd     sight and laser state of each weapon

const Settings := preload("./Settings.gd")
const Trigger := preload("./Trigger.gd")
const Memory := preload("./Memory.gd")

var _lib
var _settings
var _trigger
var _memory


func _ready() -> void:
	if not Engine.has_meta("RTVModLib"):
		push_warning("[hneg_musclememory] Mod loader API not available, mod disabled")
		return
	_lib = Engine.get_meta("RTVModLib")
	_settings = Settings.new()
	_settings.setup()
	_trigger = Trigger.new(_settings)
	_memory = Memory.new(_settings)

	# Only one mod can own a replace hook.
	if _lib.hook("weaponrig-fireinput", _on_fire_input) == -1:
		push_warning("[hneg_musclememory] Another mod replaces FireInput, raising with the fire button is disabled")
	_lib.hook("weaponrig-_input-post", _on_weapon_input_post)
	_lib.hook("weaponrig-resetopticposition-post", _on_reset_optic_post)
	_lib.hook("rigmanager-updaterig-post", _on_update_rig_post)
	_lib.hook("laser-_input-post", _on_laser_input_post)


# The game's method runs afterwards unless it is skipped.
func _on_fire_input() -> void:
	if _trigger.handle(_lib._caller):
		_lib.skip_super()


func _on_weapon_input_post(_event) -> void:
	if Input.is_action_just_pressed("secondary_optic"):
		_memory.store_sight(_lib._caller)


# Runs when an optic is attached or removed while inspecting. The game changes the
# active optic after this call, so wait for it.
func _on_reset_optic_post() -> void:
	_memory.restore_sight.call_deferred(_lib._caller)


func _on_update_rig_post(_animate) -> void:
	var manager: Node = _lib._caller
	if manager.get_child_count() > 0:
		_memory.on_rig_updated(manager.get_child(-1))


func _on_laser_input_post(_event) -> void:
	if Input.is_action_just_pressed("laser"):
		_memory.store_laser(_lib._caller)
