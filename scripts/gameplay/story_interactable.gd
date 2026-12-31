extends Area3D
class_name StoryInteractable

@export var item_id := ""
@export var clue_id := ""
@export var objective_id := ""
@export var one_shot := true
@export_multiline var message := "You found something."

var used := false

func interact(_actor: Node3D) -> bool:
    if used and one_shot:
        return false
    used = true
    if not item_id.is_empty():
        GameState.add_item(item_id)
    if not clue_id.is_empty():
        GameState.add_clue(clue_id)
    if not objective_id.is_empty():
        MissionManager.complete_objective(objective_id)
    else:
        MissionManager.complete_next_objective()
    AudioManager.play_sfx("pickup", global_position)
    return true
