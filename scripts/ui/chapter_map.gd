extends Control
class_name ChapterMap

var _player: Node3D

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_player = get_tree().get_first_node_in_group("player") as Node3D
	set_process(true)

func _process(_delta: float) -> void:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	queue_redraw()

func _draw() -> void:
	var area := Rect2(Vector2(14, 36), size - Vector2(28, 48))
	draw_rect(area, Color(0.025, 0.04, 0.065, 0.98), true)
	draw_rect(area, Color(0.52, 0.58, 0.68, 0.85), false, 2.0)
	var title := LocalizationManager.tr_key(GameState.current_chapter)
	draw_string(get_theme_default_font(), Vector2(18, 24), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.9, 0.82, 0.62))
	var route_top := area.position + Vector2(area.size.x * 0.5, 14)
	var route_bottom := Vector2(route_top.x, area.end.y - 14)
	if GameState.current_chapter == "forgotten_city":
		var road := Rect2(route_top.x - 26, route_top.y, 52, route_bottom.y - route_top.y)
		draw_rect(road, Color(0.16, 0.18, 0.2), true)
		for i in range(6):
			var y := route_top.y + float(i + 1) * road.size.y / 7.0
			draw_line(Vector2(route_top.x, y), Vector2(route_top.x, y + 12), Color(0.7, 0.62, 0.42), 2.0)
		for i in range(5):
			var y := route_top.y + float(i) * road.size.y / 5.0
			draw_rect(Rect2(area.position.x + 12, y, 35, 22), Color(0.12, 0.15, 0.18), true)
			draw_rect(Rect2(area.end.x - 47, y + 16, 35, 22), Color(0.12, 0.15, 0.18), true)
	else:
		draw_rect(Rect2(route_top.x - 38, route_top.y, 76, route_bottom.y - route_top.y), Color(0.11, 0.14, 0.18), true)
		for i in range(5):
			var y := route_top.y + float(i + 1) * (route_bottom.y - route_top.y) / 6.0
			draw_line(Vector2(route_top.x - 38, y), Vector2(route_top.x + 38, y), Color(0.28, 0.34, 0.4), 1.0)
			draw_rect(Rect2(route_top.x - 88, y - 10, 42, 20), Color(0.09, 0.12, 0.15), true)
			draw_rect(Rect2(route_top.x + 46, y - 10, 42, 20), Color(0.09, 0.12, 0.15), true)
	var player_marker := route_top
	if is_instance_valid(_player):
		var x_ratio := clampf(_player.global_position.x / 18.0, -0.85, 0.85)
		var z_ratio := clampf((-_player.global_position.z - 2.0) / 76.0, 0.0, 1.0)
		player_marker = Vector2(route_top.x + x_ratio * area.size.x * 0.34, lerpf(route_top.y, route_bottom.y, z_ratio))
	draw_circle(player_marker, 7.0, Color(0.2, 0.85, 1.0))
	draw_arc(player_marker, 10.0, 0.0, TAU, 24, Color(0.8, 0.95, 1.0), 1.5)
	var mission: Dictionary = MissionManager.missions.get(MissionManager.active_mission_id, {})
	var objectives: Array = mission.get("objectives", [])
	var completed_count := 0
	for objective in objectives:
		if bool(objective.get("completed", false)):
			completed_count += 1
	var objective_ratio := float(completed_count + 1) / float(maxi(1, objectives.size() + 1))
	var objective_marker := Vector2(route_top.x, lerpf(route_top.y, route_bottom.y, objective_ratio))
	draw_circle(objective_marker, 5.0, Color(0.95, 0.55, 0.18))
	draw_string(get_theme_default_font(), Vector2(area.position.x + 10, area.end.y - 8), LocalizationManager.tr_key("player_location"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.7, 0.85, 0.95))
	draw_string(get_theme_default_font(), Vector2(area.position.x + 10, area.end.y - 24), LocalizationManager.tr_key("objective_marker"), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.95, 0.65, 0.3))
