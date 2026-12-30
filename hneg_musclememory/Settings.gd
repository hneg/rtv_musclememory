extends RefCounted
# Settings with their defaults, and the Mod Configuration Menu (MCM) page.
# MCM is optional: without it the defaults below are used.

const MOD_ID := "hneg_musclememory"
const MCM_CONFIG := "res://ModConfigurationMenu/Scripts/MCM_Config.gd"

var fire_button := "raise"       # off, raise, raise_fire
var raise_time := 0.3            # seconds
var sight := "last"              # last, primary, secondary
var remember_laser := true


func setup() -> void:
	if not ResourceLoader.exists(MCM_CONFIG):
		print("[hneg_musclememory] MCM not found, using default settings")
		return

	var mcm = load(MCM_CONFIG).new(MOD_ID, "h- Stuff: Muscle Memory",
			"Raise the weapon with the fire button, and keep your sight and laser the way you left them.", _on_saved)

	mcm.CreateDropdownValue("fire_button", "Fire button on a lowered weapon", "Raise: the first press only raises the weapon, press again to shoot. Raise, then fire: also shoots if the button is still held once the weapon is up.", fire_button, {
				"off": "Does nothing",
				"raise": "Raise",
				"raise_fire": "Raise, then fire if held",
			}).setCategory("Weapon").setMenuPos(1)
	mcm.CreateFloatValue("raise_time", "Raise time (s)", "Only for \"Raise, then fire if held\": how long the button must be held before the weapon fires. With less than about 0.3 the weapon is not fully up yet.", raise_time) \
			.setMinRange(0.1).setMaxRange(1.0).setStep(0.05) \
			.setCategory("Weapon").setMenuPos(2)
	mcm.CreateDropdownValue("sight", "Sight to start with", "For optics with a secondary sight, like the HMR. Applies when a weapon is drawn, a map is loaded or the optic is attached. You can still switch sights as usual.", sight, {
				"last": "Last used",
				"primary": "Primary",
				"secondary": "Secondary",
			}).setCategory("Attachments").setMenuPos(3)
	mcm.CreateBoolValue("remember_laser", "Remember laser", "A laser left on is on again after switching weapons, loading a map or restarting the game. Remembered for each type of weapon.", remember_laser) \
			.setCategory("Attachments").setMenuPos(4)
	mcm.RegisterMod()

	# MCM only calls back when the player saves, so read the stored values now.
	var config := ConfigFile.new()
	config.load("user://MCM/%s/%s.ini" % [MOD_ID, mcm.McmHelpers.CurrentModLoaderProfile])
	_on_saved(config)


# Every setting is stored under its variable name, in a section named after its type.
func _on_saved(config: ConfigFile) -> void:
	for section in ["Bool", "Float", "Dropdown"]:
		if not config.has_section(section):
			continue
		for key in config.get_section_keys(section):
			var entry = config.get_value(section, key)
			if key in self and entry is Dictionary and entry.has("value"):
				set(key, entry["value"])
