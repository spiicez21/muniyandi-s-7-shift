extends Node
## Persists high score, stars, endings and settings to user://save.json.

const PATH: String = "user://save.json"

var data: Dictionary = {
	"high_score": 0, "best_stars": 0, "endings_seen": [], "endless_unlocked": false, "volume": 0.7, "tutorial_done": false,
}


func _ready() -> void:
	load_data()


func load_data() -> void:
	if not FileAccess.file_exists(PATH):
		return
	var f: FileAccess = FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if parsed is Dictionary:
		for key: String in data.keys():
			if parsed.has(key):
				data[key] = parsed[key]


func save() -> void:
	var f: FileAccess = FileAccess.open(PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data))


func record_ending(ending: String, stars: int) -> void:
	var seen: Array = data.endings_seen
	if not seen.has(ending):
		seen.append(ending)
	data.best_stars = maxi(int(data.best_stars), stars)
	data.endless_unlocked = true
	save()


## Returns true when this is a new high score.
func record_endless(score: int) -> bool:
	var is_new: bool = score > int(data.high_score)
	if is_new:
		data.high_score = score
	save()
	return is_new


func set_volume(v: float) -> void:
	data.volume = clampf(v, 0.0, 1.0)
	save()
