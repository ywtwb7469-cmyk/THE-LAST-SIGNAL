extends Node
## Local offline save manager. Writes atomically through a temporary file.

const SAVE_DIR := "user://saves/"
const SLOT_COUNT := 3

func _ready() -> void:
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(SAVE_DIR))
    _recover_interrupted_saves()

func _recover_interrupted_saves() -> void:
    for slot in range(1, SLOT_COUNT + 1):
        var path := SAVE_DIR + "slot_%d.json" % slot
        var backup_path := path + ".bak"
        var temp_path := path + ".tmp"
        var absolute_path := ProjectSettings.globalize_path(path)
        var absolute_backup := ProjectSettings.globalize_path(backup_path)
        var absolute_temp := ProjectSettings.globalize_path(temp_path)
        var main_valid := _is_valid_save_file(path)
        var backup_valid := _is_valid_save_file(backup_path)
        var temp_valid := _is_valid_save_file(temp_path)

        if main_valid:
            if FileAccess.file_exists(backup_path):
                DirAccess.remove_absolute(absolute_backup)
            if FileAccess.file_exists(temp_path):
                DirAccess.remove_absolute(absolute_temp)
            continue

        if backup_valid:
            if FileAccess.file_exists(path):
                DirAccess.remove_absolute(absolute_path)
            var restore_error := DirAccess.rename_absolute(absolute_backup, absolute_path)
            if restore_error != OK:
                push_warning("Could not restore backup save for slot %d. Error: %s" % [slot, restore_error])
            if FileAccess.file_exists(temp_path):
                DirAccess.remove_absolute(absolute_temp)
            continue

        if temp_valid:
            if FileAccess.file_exists(path):
                DirAccess.remove_absolute(absolute_path)
            var recover_error := DirAccess.rename_absolute(absolute_temp, absolute_path)
            if recover_error != OK:
                push_warning("Could not recover temporary save for slot %d. Error: %s" % [slot, recover_error])
            continue

        if FileAccess.file_exists(path):
            DirAccess.remove_absolute(absolute_path)
        if FileAccess.file_exists(backup_path):
            DirAccess.remove_absolute(absolute_backup)
        if FileAccess.file_exists(temp_path):
            DirAccess.remove_absolute(absolute_temp)

func _is_valid_save_file(path: String) -> bool:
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
    var version := int(parsed.get("format_version", 1))
    return version >= 1 and version <= 1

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
    var backup_path := path + ".bak"
    var absolute_backup := ProjectSettings.globalize_path(backup_path)

    # Preserve the previous slot while replacing it. This also allows recovery
    # if the app is interrupted between the two rename operations.
    if FileAccess.file_exists(path):
        if FileAccess.file_exists(backup_path):
            DirAccess.remove_absolute(absolute_backup)
        var backup_error := DirAccess.rename_absolute(absolute_path, absolute_backup)
        if backup_error != OK:
            DirAccess.remove_absolute(absolute_temp)
            push_error("Could not preserve the previous save. Error: %s" % backup_error)
            return false

    var err := DirAccess.rename_absolute(absolute_temp, absolute_path)
    if err != OK:
        if FileAccess.file_exists(backup_path):
            DirAccess.rename_absolute(absolute_backup, absolute_path)
        if FileAccess.file_exists(temp_path):
            DirAccess.remove_absolute(absolute_temp)
        push_error("Could not commit save file. Error: %s" % err)
        return false

    if FileAccess.file_exists(backup_path):
        DirAccess.remove_absolute(absolute_backup)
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
    var version := int(parsed.get("format_version", 1))
    if version < 1 or version > 1:
        push_warning("Unsupported save format version: %d" % version)
        return false
    GameState.from_dictionary(parsed.game_state)
    return true

func get_latest_slot() -> int:
    var latest_slot := 0
    var latest_timestamp := ""
    for slot in range(1, SLOT_COUNT + 1):
        var path := SAVE_DIR + "slot_%d.json" % slot
        if not _is_valid_save_file(path):
            continue
        var file := FileAccess.open(path, FileAccess.READ)
        if file == null:
            continue
        var parsed = JSON.parse_string(file.get_as_text())
        file.close()
        if typeof(parsed) != TYPE_DICTIONARY:
            continue
        var timestamp := str(parsed.get("saved_at", ""))
        if latest_slot == 0 or timestamp > latest_timestamp:
            latest_slot = slot
            latest_timestamp = timestamp
    return latest_slot

func slot_exists(slot: int) -> bool:
    return slot >= 1 and slot <= SLOT_COUNT and FileAccess.file_exists(SAVE_DIR + "slot_%d.json" % slot)

func delete_slot(slot: int) -> bool:
    if slot < 1 or slot > SLOT_COUNT:
        return false
    var path := SAVE_DIR + "slot_%d.json" % slot
    var paths := [path, path + ".bak", path + ".tmp"]
    var all_removed := true
    for candidate in paths:
        if not FileAccess.file_exists(candidate):
            continue
        var remove_error := DirAccess.remove_absolute(ProjectSettings.globalize_path(candidate))
        if remove_error != OK:
            all_removed = false
            push_warning("Could not remove save file %s. Error: %s" % [candidate, remove_error])
    return all_removed
