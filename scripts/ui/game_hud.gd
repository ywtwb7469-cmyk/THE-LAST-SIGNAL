extends Control

@onready var health_label: Label = get_node_or_null("TopLeft/HealthLabel")
@onready var ammo_label: Label = get_node_or_null("TopLeft/AmmoLabel")
@onready var battery_label: Label = get_node_or_null("TopLeft/BatteryLabel")
@onready var objective_label: Label = get_node_or_null("TopCenter/ObjectiveLabel")
@onready var trust_label: Label = get_node_or_null("TopRight/TrustLabel")

func _ready() -> void:
    _refresh_layout_direction(LocalizationManager.language_code)
    LocalizationManager.language_changed.connect(_refresh_layout_direction)
    GameState.trust_changed.connect(_refresh_trust)
    LocalizationManager.language_changed.connect(_refresh_labels)
    MissionManager.mission_started.connect(_on_mission_started)
    MissionManager.objective_updated.connect(_on_objective_updated)
    MissionManager.mission_finished.connect(_on_mission_finished)
    _refresh_trust(GameState.sara_trust)
    if not MissionManager.active_mission_id.is_empty():
        _refresh_current_objective()
    var player := get_tree().get_first_node_in_group("player")
    if player != null:
        var combat := player.get_node_or_null("CombatComponent")
        if combat != null:
            combat.health_changed.connect(set_health)
            combat.ammo_changed.connect(_on_ammo_changed)
            set_health(combat.health, combat.max_health)
            _on_ammo_changed(combat.ammo, combat.max_ammo)
        var flashlight := player.get_node_or_null("CameraPivot/Flashlight")
        if flashlight != null:
            flashlight.battery_changed.connect(set_battery)
            set_battery(flashlight.battery, flashlight.max_battery)

func _on_mission_started(_mission_id: String, _title: String) -> void:
    _refresh_current_objective()

func _on_objective_updated(_mission_id: String, _objective_id: String) -> void:
    _refresh_current_objective()

func _on_mission_finished(_mission_id: String) -> void:
    set_objective("mission_complete")

func _on_ammo_changed(current: int, _maximum: int) -> void:
    var player := get_tree().get_first_node_in_group("player")
    var reserve := int(player.get("reserve_ammo")) if player != null else 0
    set_ammo(current, reserve)

func set_health(current: float, maximum: float) -> void:
    if health_label:
        var safe_maximum := maxf(1.0, maximum)
        var safe_current := clampf(current, 0.0, safe_maximum)
        health_label.text = LocalizationManager.tr_key("health") + "  " + str(roundi(safe_current)) + " / " + str(roundi(safe_maximum))

func set_ammo(current: int, reserve: int) -> void:
    if ammo_label:
        ammo_label.text = LocalizationManager.tr_key("ammo") + "  " + str(maxi(0, current)) + " / " + str(maxi(0, reserve))

func set_battery(current: float, maximum: float) -> void:
    if battery_label:
        var percent := roundi(clampf(current / maxf(1.0, maximum) * 100.0, 0.0, 100.0))
        battery_label.text = LocalizationManager.tr_key("battery") + "  " + str(percent) + "%"

func set_objective(value: String) -> void:
    if objective_label:
        objective_label.text = LocalizationManager.tr_key(value)

func _refresh_trust(value: int) -> void:
    if trust_label:
        trust_label.text = LocalizationManager.tr_key("trust") + "  " + str(value)

func _refresh_current_objective() -> void:
    if MissionManager.active_mission_id.is_empty():
        set_objective("objective")
        return
    var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
    for objective in mission.get("objectives", []):
        if not bool(objective.get("completed", false)):
            set_objective(str(objective.get("id", "objective")))
            return
    set_objective(str(mission.get("title", "objective")))

func _refresh_labels(_code: String) -> void:
    if trust_label:
        trust_label.text = LocalizationManager.tr_key("trust") + "  " + str(GameState.sara_trust)
    var player := get_tree().get_first_node_in_group("player")
    if player != null:
        var combat := player.get_node_or_null("CombatComponent")
        if combat != null:
            set_health(combat.health, combat.max_health)
            _on_ammo_changed(combat.ammo, combat.max_ammo)
    if battery_label:
        var flashlight := player.get_node_or_null("CameraPivot/Flashlight") if player != null else null
        if flashlight != null:
            set_battery(flashlight.battery, flashlight.max_battery)
    _refresh_current_objective()

func _refresh_layout_direction(code: String) -> void:
    layout_direction = Control.LAYOUT_DIRECTION_RTL if code == "fa" else Control.LAYOUT_DIRECTION_LTR
