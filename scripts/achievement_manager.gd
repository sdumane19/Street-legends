extends CanvasLayer

const ACHIEVEMENTS := [
	{"id":"first_job","title":"FIRST PAYDAY","detail":"Complete your first city job.","reward":100},
	{"id":"city_helper","title":"CITY HELPER","detail":"Complete all three opening story chapters.","reward":250},
	{"id":"well_connected","title":"WELL CONNECTED","detail":"Build five friendships with city residents.","reward":150}
]
var _jobs: Node
var _story: Node
var _seen: Array = []
var _notice: Label
var _notice_timer := 0.0
var _check_timer := 0.0

func _ready() -> void:
	_jobs = get_node_or_null("../CityJobs")
	_story = get_node_or_null("../StoryMissions")
	var config := ConfigFile.new()
	if config.load("user://outlaw_achievements.cfg") == OK:
		_seen = config.get_value("achievements","unlocked",[])
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_notice = Label.new()
	_notice.anchor_left = 0.5
	_notice.anchor_right = 0.5
	_notice.anchor_top = 0.12
	_notice.anchor_bottom = 0.12
	_notice.offset_left = -220
	_notice.offset_right = 220
	_notice.offset_top = 0
	_notice.offset_bottom = 58
	_notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notice.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_notice.add_theme_font_size_override("font_size",18)
	_notice.add_theme_color_override("font_color",Color(1.0,0.82,0.38))
	_notice.visible = false
	root.add_child(_notice)

func _process(delta: float) -> void:
	_notice_timer = maxf(0.0,_notice_timer-delta)
	_notice.visible = _notice_timer > 0.0
	_check_timer += delta
	if _check_timer < 2.0:
		return
	_check_timer = 0.0
	_check_achievements()

func _check_achievements() -> void:
	var completed_jobs := int(_jobs.get("completed_jobs")) if _jobs != null else 0
	var story_index := int(_story.get("_mission_index")) if _story != null else 0
	var relationships := ConfigFile.new()
	var friendship_count := 0
	if relationships.load("user://outlaw_relationships.cfg") == OK:
		var values: Variant = relationships.get_value("relationships","friendships",{})
		if values is Dictionary:
			for value in values.values():
				if int(value) >= 1:
					friendship_count += 1
	if completed_jobs >= 1:
		_unlock("first_job")
	if story_index >= 3:
		_unlock("city_helper")
	if friendship_count >= 5:
		_unlock("well_connected")

func _unlock(achievement_id: String) -> void:
	if _seen.has(achievement_id):
		return
	for achievement in ACHIEVEMENTS:
		if str(achievement["id"]) == achievement_id:
			_seen.append(achievement_id)
			var config := ConfigFile.new()
			config.set_value("achievements","unlocked",_seen)
			config.save("user://outlaw_achievements.cfg")
			if _jobs != null:
				_jobs.set("cash",int(_jobs.get("cash"))+int(achievement["reward"]))
				if _jobs.has_method("_save_profile"):
					_jobs.call("_save_profile")
			_notice.text = "ACHIEVEMENT UNLOCKED  •  " + str(achievement["title"]) + "  •  +$" + str(achievement["reward"])
			_notice_timer = 5.0
			return
