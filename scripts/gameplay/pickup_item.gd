extends Area3D
class_name PickupItem

@export var item_id := "unknown_item"
@export var display_name := "Unknown Item"
@export_multiline var description := ""

var collected := false

func collect() -> bool:
    if collected:
        return false
    collected = true
    GameState.add_item(item_id)
    queue_free()
    return true
