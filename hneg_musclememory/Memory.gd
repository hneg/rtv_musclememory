extends RefCounted
# Remembers the sight in use and whether the laser is on, for each type of weapon.
#
# The game builds the held weapon anew on every weapon switch and every load, which
# resets both. They are kept in a file of their own, so saved games are not touched.

const SAVE_FILE := "user://hneg_musclememory.cfg"
const SIGHT := "secondary_sight" # sections of the file, with weapon names as keys
const LASER := "laser"

var gameData := preload("res://Resources/GameData.tres")

var _settings
var _file := ConfigFile.new()
var _rig_id := 0                 # the weapon and optic handled last
var _optic_id := 0


func _init(settings) -> void:
	_settings = settings
	_file.load(SAVE_FILE)        # stays empty if there is no file yet


# The game calls this for a new weapon, but also after many inventory actions with the
# same one. Only a new weapon or optic gets its state restored.
func on_rig_updated(rig: Node) -> void:
	if not rig is WeaponRig or rig.slotData == null:
		return
	var is_new := rig.get_instance_id() != _rig_id
	_rig_id = rig.get_instance_id()
	if is_new or _id_of(rig.activeOptic) != _optic_id:
		restore_sight(rig)
	if is_new:
		_restore_laser(rig)


func store_sight(rig) -> void:
	if _has_secondary(rig.activeOptic):
		_store(SIGHT, rig, gameData.secondaryOptic)


func restore_sight(rig) -> void:
	if not is_instance_valid(rig) or not rig.is_inside_tree():
		return
	_optic_id = _id_of(rig.activeOptic)
	if not _has_secondary(rig.activeOptic):
		return
	var secondary: bool = _settings.sight == "secondary"
	if _settings.sight == "last":
		secondary = _recall(SIGHT, rig)
	if gameData.secondaryOptic != secondary:
		gameData.secondaryOptic = secondary
		rig.UpdateAimOffset()


# A weapon holds a node for every laser it can mount, only the attached one is visible.
func store_laser(laser) -> void:
	if laser.visible and laser.owner is WeaponRig:
		_store(LASER, laser.owner, laser.active)


func _restore_laser(rig) -> void:
	if not _settings.remember_laser or not _recall(LASER, rig):
		return
	# The new weapon's bones have to be in place before positions can be copied.
	var tree: SceneTree = rig.get_tree()
	await tree.physics_frame
	await tree.physics_frame
	if not is_instance_valid(rig) or not rig.is_inside_tree():
		return
	var laser := _find_laser(rig)
	if laser == null or laser.active:
		return
	# The same as the game does when the laser is switched on, but without the click.
	laser.active = true
	laser.raycast.global_position = rig.raycast.global_position
	laser.laser.show()
	# Other mods watch the laser's input method to learn that it was switched. An event
	# without a key press lets them know, and does nothing in the game itself.
	if not Input.is_action_just_pressed("laser"):
		laser._input(InputEventMouseMotion.new())


func _find_laser(rig) -> Node:
	if rig.attachments == null:
		return null
	for attachment in rig.attachments.get_children():
		if attachment.visible and "active" in attachment and "raycast" in attachment \
				and "laser" in attachment:
			return attachment
	return null


func _has_secondary(optic) -> bool:
	return optic != null and optic.attachmentData.secondary and optic.secondary != null


func _id_of(node) -> int:
	return node.get_instance_id() if node != null else 0


func _recall(section: String, rig) -> bool:
	return _file.get_value(section, rig.slotData.itemData.file, false) == true


func _store(section: String, rig, value: bool) -> void:
	if _recall(section, rig) == value:
		return
	_file.set_value(section, rig.slotData.itemData.file, value)
	_file.save(SAVE_FILE)
