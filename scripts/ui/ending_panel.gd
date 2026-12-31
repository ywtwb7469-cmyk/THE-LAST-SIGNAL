extends Control

@onready var title_label: Label = get_node_or_null("Panel/Layout/Title")
@onready var description_label: Label = get_node_or_null("Panel/Layout/Description")

var _choices_box: VBoxContainer

const DESCRIPTIONS_EN := {
	"freedom": "Parham stops the core and chooses an independent life. Sara takes her own path.",
	"reset": "The reconstruction protocol is activated. The cycle begins again.",
	"last_copy": "Parham accepts his reconstructed identity and chooses to build a new self.",
	"two_survivors": "Parham and Sara escape together. Sara later chooses an independent life.",
	"subject_three": "Parham chooses an alliance with the masked man: Subject 03.",
	"silence": "The center communications are cut. The original subject remains unknown.",
	"last_signal": "The hidden archive is unlocked. After the credits, a radio signal reveals that the project is not over."
}
const DESCRIPTIONS_FA := {
	"freedom": "پرهام هسته مرکزی را متوقف می‌کند و زندگی مستقلی را انتخاب می‌کند. سارا مسیر خودش را ادامه می‌دهد.",
	"reset": "پروتکل بازسازی فعال می‌شود و چرخه دوباره آغاز می‌شود.",
	"last_copy": "پرهام هویت بازسازی‌شده خود را می‌پذیرد و تصمیم می‌گیرد هویت تازه‌ای بسازد.",
	"two_survivors": "پرهام و سارا با هم فرار می‌کنند؛ سارا بعداً مسیر مستقل خودش را انتخاب می‌کند.",
	"subject_three": "پرهام اتحاد با مرد نقاب‌دار، یعنی سوژه ۰۳، را انتخاب می‌کند.",
	"silence": "ارتباطات مرکز قطع می‌شود و هویت سوژه اصلی همچنان ناشناخته می‌ماند.",
	"last_signal": "بایگانی مخفی باز می‌شود. پس از تیتراژ، سیگنال رادیویی نشان می‌دهد پروژه هنوز تمام نشده است."
}
const CHOICE_LABELS := {
	"freedom": ["Choose freedom", "آزادی را انتخاب کن"],
	"reset": ["Activate the reset", "بازنشانی را فعال کن"],
	"last_copy": ["Accept your identity", "هویت خودت را بپذیر"],
	"two_survivors": ["Trust Sara", "به سارا اعتماد کن"],
	"subject_three": ["Join Subject 03", "با سوژه ۰۳ متحد شو"],
	"silence": ["Cut the signal", "سیگنال را قطع کن"],
	"last_signal": ["Unlock the last signal", "آخرین سیگنال را باز کن"]
}

func _ready() -> void:
	_refresh_layout_direction(LocalizationManager.language_code)
	LocalizationManager.language_changed.connect(_refresh_layout_direction)
	hide()
	_choices_box = VBoxContainer.new()
	_choices_box.name = "EndingChoices"
	_choices_box.add_theme_constant_override("separation", 8)
	var layout := get_node_or_null("Panel/Layout")
	if layout != null:
		layout.add_child(_choices_box)
	EndingManager.final_choices_requested.connect(_on_final_choices_requested)
	EndingManager.ending_selected.connect(_on_ending_selected)
	if not GameState.ending_id.is_empty():
		_on_ending_selected(GameState.ending_id, EndingManager.get_ending_title(GameState.ending_id))

func _on_final_choices_requested(hidden_ending_unlocked: bool) -> void:
	show()
	if title_label:
		title_label.text = "THE LAST CHOICE" if LocalizationManager.language_code != "fa" else "آخرین انتخاب"
	if description_label:
		description_label.text = "Choose how the story ends." if LocalizationManager.language_code != "fa" else "پایان داستان را انتخاب کن."
	_clear_choices()
	var endings := ["freedom", "reset", "last_copy", "subject_three", "silence"]
	if GameState.sara_trust >= 75:
		endings.append("two_survivors")
	if hidden_ending_unlocked:
		endings.append("last_signal")
	for ending_id in endings:
		var labels: Array = CHOICE_LABELS[ending_id]
		var button := Button.new()
		button.text = str(labels[1] if LocalizationManager.language_code == "fa" else labels[0])
		button.custom_minimum_size = Vector2(0, 42)
		button.pressed.connect(_select_ending.bind(ending_id))
		_choices_box.add_child(button)

func _select_ending(ending_id: String) -> void:
	EndingManager.select_ending(ending_id)

func _on_ending_selected(ending_id: String, ending_title: String) -> void:
	show()
	_clear_choices()
	if title_label:
		title_label.text = ending_title
	if description_label:
		var descriptions := DESCRIPTIONS_FA if LocalizationManager.language_code == "fa" else DESCRIPTIONS_EN
		description_label.text = str(descriptions.get(ending_id, "The story has ended."))

func _clear_choices() -> void:
	if _choices_box == null:
		return
	for child in _choices_box.get_children():
		child.queue_free()

func _refresh_layout_direction(code: String) -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if code == "fa" else Control.LAYOUT_DIRECTION_LTR
