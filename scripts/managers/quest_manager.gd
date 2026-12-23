extends Node
## Autoload QuestManager: mengelola objektif dan alur misi cerita tanpa mengganggu narasi.

signal objective_changed(title: String, detail: String)

var current_id: String = ""
var current_title: String = ""
var current_detail: String = ""
var completed_ids: Array[String] = []

func set_objective(quest_id: String, title: String, detail: String) -> void:
	current_id = quest_id
	current_title = title
	current_detail = detail
	objective_changed.emit(title, detail)

func complete_objective(quest_id: String) -> void:
	if not completed_ids.has(quest_id):
		completed_ids.append(quest_id)
	if current_id == quest_id:
		current_id = ""
		current_title = ""
		current_detail = ""
		objective_changed.emit("", "")

func clear() -> void:
	current_id = ""
	current_title = ""
	current_detail = ""
	completed_ids.clear()
	objective_changed.emit("", "")

func to_dict() -> Dictionary:
	return {
		"current_id": current_id,
		"current_title": current_title,
		"current_detail": current_detail,
		"completed_ids": completed_ids.duplicate(),
	}

func from_dict(d: Dictionary) -> void:
	current_id = String(d.get("current_id", ""))
	current_title = String(d.get("current_title", ""))
	current_detail = String(d.get("current_detail", ""))
	completed_ids.clear()
	for x in d.get("completed_ids", []):
		completed_ids.append(String(x))
	objective_changed.emit(current_title, current_detail)
