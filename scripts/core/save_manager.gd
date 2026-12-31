extends Node
## Local offline save manager. Writes atomically through a temporary file.

const SAVE_DIR := "user://saves/"
const SLOT_COUNT := 3

func _ready() -> void:
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))

func save_slot(slot: int) -> bool:
    if slot < 1 or slot > SLOT_COUNT:
        return false
    var payload := {
        "format_version": 1,
        "saved_at": Time.get_datetime_string_from_system(true),
        "game_state": GameState.to_dictionary()
    }
    var path := SAVE_DIR + "slot_%d.json" % slot
    var temp_path := path + ".tmp"
    var file := FileAccess.open(temp_path, FileAccess.WRITE)
    if file == null:
        push_error("Could not open save temp file: " + temp_path)
        return false
    file.store_string(JSON.stringify(payload, "\t"))
    file.flush()
    file.close()
    var absolute_temp := ProjectSettings.globalize_path(temp_path)
    var absolute_path := ProjectSettings.globalize_path(path)
    var err := DirAccess.rename_absolute(absolute_temp, absolute_path)
    if err != OK:
        push_error("Could not commit save file. Error: %s" % err)
        return false
    return true

func load_slot(slot: int) -> bool:
    if slot < 1 or slot > SLOT_COUNT:
        return false
    var path := SAVE_DIR + "slot_%d.json" % slot
    if not FileAccess.file_exists(path):
        return false
    var file := FileAccess.open(path, FileAccess.READ)
    if file == null:
        return false
    var parsed = JSON.parse_string(file.get_as_text())
    file.close()
    if typeof(parsed) != TYPE_DICTIONARY:
        return false
    if not parsed.has("game_state") or typeof(parsed.game_state) != TYPE_DICTIONARY:
        return false
    GameState.from_dictionary(parsed.game_state)
    return true

func slot_exists(slot: int) -> bool:
    return slot >= 1 and slot <= SLOT_COUNT and FileAccess.file_exists(SAVE_DIR + "slot_%d.json" % slot)

func delete_slot(slot: int) -> bool:
    if slot < 1 or slot > SLOT_COUNT:
        return false
    var path := SAVE_DIR + "slot_%d.json" % slot
    if not FileAccess.file_exists(path):
        return true
    return DirAccess.remove_absolute(ProjectSettings.globalize_path(path)) == OK
