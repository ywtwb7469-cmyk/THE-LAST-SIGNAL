extends Control

@onready var title_label: Label = get_node_or_null("Panel/Layout/Title")
@onready var description_label: Label = get_node_or_null("Panel/Layout/Description")

var _choices_box: VBoxContainer

const DESCRIPTIONS_EN := {
	"freedom": "Parham refuses to let the project define another life. He shuts down the core and leaves the archive behind. Sara survives, but chooses her own road rather than becoming part of his decision.",
	"reset": "Parham activates the reconstruction protocol. The facility begins another cycle, and the final recording suggests the system has learned from every previous attempt. The screen cuts before the next subject wakes.",
	"last_copy": "Parham accepts that he is a reconstruction, but refuses to live as a replacement. He takes the surviving records and begins building an identity from choices made in the present.",
	"two_survivors": "Parham and Sara escape the core together after the trust they built carries them through the final access route. Once outside, Sara makes her own decision about where to go; their survival does not erase her independence.",
	"subject_three": "Parham accepts the masked man's offer and leaves with Subject 03. Their shared memories may help expose the project, but neither knows whether the alliance is built on truth or another carefully prepared memory.",
	"silence": "Parham cuts the center's communications and stops the archive from broadcasting. The immediate signal ends, but Subject 01's location remains unknown and the fate of the wider project is left unresolved.",
	"last_signal": "Parham opens the hidden archive using evidence gathered across all five chapters. The truth is preserved beyond the core's shutdown. After the credits, a new radio transmission confirms that the project has not fully ended."
}
const DESCRIPTIONS_FA := {
	"freedom": "پرهام اجازه نمی‌دهد پروژه برای زندگی دیگری تصمیم بگیرد. هسته را خاموش می‌کند و آرشیو را پشت سر می‌گذارد. سارا زنده می‌ماند، اما مسیر خودش را انتخاب می‌کند و تصمیم پرهام را به جای او نمی‌گیرد.",
	"reset": "پرهام پروتکل بازسازی را فعال می‌کند. مرکز چرخه دیگری را آغاز می‌کند و ضبط نهایی نشان می‌دهد سامانه از تلاش‌های قبلی چیزهایی آموخته است. تصویر پیش از بیدارشدن سوژه بعدی قطع می‌شود.",
	"last_copy": "پرهام می‌پذیرد که نسخه‌ای بازسازی‌شده است، اما حاضر نیست جایگزین کسی زندگی کند. اسناد باقی‌مانده را برمی‌دارد و هویت خود را بر پایه انتخاب‌های اکنون می‌سازد.",
	"two_survivors": "پرهام و سارا با کمک اعتمادی که ساخته‌اند از مسیر دسترسی نهایی خارج می‌شوند. پس از فرار، سارا خودش تصمیم می‌گیرد کجا برود؛ زنده‌ماندن مشترک استقلال او را از بین نمی‌برد.",
	"subject_three": "پرهام پیشنهاد مرد نقاب‌دار را می‌پذیرد و همراه سوژه ۰۳ می‌رود. خاطرات مشترکشان شاید به افشای پروژه کمک کند، اما هیچ‌کدام مطمئن نیستند این اتحاد بر حقیقت بنا شده یا خاطره‌ای از پیش طراحی‌شده.",
	"silence": "پرهام ارتباطات مرکز را قطع می‌کند و پخش آرشیو را متوقف می‌سازد. سیگنال فوری خاموش می‌شود، اما مکان سوژه ۰۱ همچنان نامعلوم است و سرنوشت بخش‌های دیگر پروژه باز می‌ماند.",
	"last_signal": "پرهام با شواهدی که در هر پنج فصل جمع کرده، آرشیو مخفی را باز می‌کند. حقیقت بیرون از هسته حفظ می‌شود. پس از تیتراژ، پیام رادیویی تازه‌ای تأیید می‌کند که پروژه هنوز کاملاً پایان نیافته است."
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

func _on_final_choices_requested(_hidden_ending_unlocked: bool) -> void:
	show()
	if title_label:
		title_label.text = "THE LAST CHOICE" if LocalizationManager.language_code != "fa" else "آخرین انتخاب"
	if description_label:
		description_label.text = "Choose how the story ends." if LocalizationManager.language_code != "fa" else "پایان داستان را انتخاب کن."
	_clear_choices()
	var endings := ["freedom"]
	for ending_id in ["reset", "last_copy", "two_survivors", "subject_three", "silence", "last_signal"]:
		if EndingManager.is_ending_available(ending_id):
			endings.append(ending_id)
	for ending_id in endings:
		var labels: Array = CHOICE_LABELS[ending_id]
		var button := Button.new()
		button.text = str(labels[1] if LocalizationManager.language_code == "fa" else labels[0])
		button.custom_minimum_size = Vector2(0, 42)
		button.pressed.connect(_select_ending.bind(ending_id))
		_choices_box.add_child(button)

func _select_ending(ending_id: String) -> void:
	EndingManager.select_ending(ending_id)

func _on_ending_selected(ending_id: String, _ending_title: String) -> void:
	show()
	_clear_choices()
	if title_label:
		title_label.text = "ممنون که بازی کردید" if LocalizationManager.language_code == "fa" else "THANK YOU FOR PLAYING"
	if description_label:
		var endings := DESCRIPTIONS_FA if LocalizationManager.language_code == "fa" else DESCRIPTIONS_EN
		description_label.text = str(endings.get(ending_id, ""))
		description_label.show()

func _clear_choices() -> void:
	if _choices_box == null:
		return
	for child in _choices_box.get_children():
		child.queue_free()

func _refresh_layout_direction(code: String) -> void:
	layout_direction = Control.LAYOUT_DIRECTION_RTL if code == "fa" else Control.LAYOUT_DIRECTION_LTR
