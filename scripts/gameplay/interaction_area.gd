extends Area3D
class_name InteractionArea

@export var interaction_id := ""
@export var prompt_text := "Interact"
@export var one_shot := false
var already_used := false

signal interacted(actor: Node3D)

func interact(actor: Node3D) -> bool:
    if already_used and one_shot:
        return false
    already_used = true
    interacted.emit(actor)
    return true
