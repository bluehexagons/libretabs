# SPDX-License-Identifier: Apache-2.0
extends Control

var interface_id: String = "classic"
var interface_provider: PracticeInterface = PracticeInterface.new()
var presentation: PracticePresentation = PracticePresentation.new()
var interface_choices: Dictionary = {}
var interface_button: Button
var interface_navigation: VBoxContainer
var workspace_inspector: PanelContainer
var workspace_scroll: TouchScrollContainer
var workspace_tools: VBoxContainer
var dock_shell: VBoxContainer
var console_primary: HBoxContainer

var page_swipe_start: Vector2
var capture_view: CaptureView
var capture_active: bool = false
var capture_toolbar: PanelContainer
var capture_actions: HFlowContainer
var capture_play: Button
var capture_back: Button
var capture_settings: Button
var capture_clean: Button
var tv_active: bool = false
var tv_tucked: bool = false
var tv_was_playing: bool = false
var tv_controls_layer: BoxContainer
var tv_controls_tween: Tween
var tv_tuck_timer: Timer
var tv_edge_row: BoxContainer
var effective_control_position: String = "bottom"
var tv_edge: PanelContainer
var tv_edge_fullscreen: Button
var tv_inline_zoom: BoxContainer
var tv_edge_pause: Button
var status_toast: StatusToast
var last_status: String = ""
var tv_zoom: float = 0.65
var tv_zoom_controls: Array[HSlider] = []
var tv_zoom_captions: Array[Label] = []
var tv_reading: Dictionary = {}
var theater_keep_controls: bool = false
var theater_keep_check: CheckButton
var theater_toggle: Button
var tv_button: Button
var menu_fullscreen_button: Button
var fullscreen_button: Button

var backdrop: ThemeBackdrop
var capture_choices: Dictionary = {}
var page_swipe_active: bool = false
var motion_mode: String = "system"
var reduced_motion: bool = false
var motion_check: CheckButton
var motion_note: Label
var shape_cues: bool = false
var shape_cue_check: CheckButton
var font_style: String = "rounded"
var font_picker: OptionButton
var control_position: String = "bottom"
var control_position_picker: OptionButton
var handedness: String = "right"
var handedness_picker: OptionButton
var control_layout_note: Label
var menu_tween: Tween
var page_tween: Tween
var help_text: Label
var print_notation: OptionButton
var print_paper: OptionButton
var print_first: SpinBox
var print_last: SpinBox
var print_status: Label
var print_prepare: Button
var print_cancel: Button
var print_save: Button
var printer: PrintRenderer
var print_html: String = ""
var host: HostAdapter
var audio: PracticeAudio
var song: SongDocument
var projection: TabProjection = TabProjection.new()
var importer: MidiImport
var score: ScoreView
var score_frame: ScoreFrame
var fitting_layout: bool = false
var fit_pending: bool = false
var tight_controls: bool = false
var fit_hide_cue: bool = false
var fit_hide_seek: bool = false
var startup_help_enabled: bool = true
var startup_help_pending: bool = true
var startup_help_check: CheckBox
var welcome_storage: Label
var welcome_half_speed: Button
var welcome_practice: Button
var welcome_read: Label
var welcome_repeat: Button
var status: Label
var summary: Label
var cue: Label
var warning: Label
var arrangement_picker: OptionButton
var arrangement_caption: Label
var arrangement_help: Label
var offline: Label
var play_button: Button
var count_badge: CountPulse
var play_control_key: String = ""
var part_picker: OptionButton
var demo_picker: OptionButton
var library_song_buttons: Dictionary = {}
var library_preview_buttons: Dictionary = {}
var library_song_titles: Dictionary = {}
var library_current_marks: Dictionary = {}
var library_learned_checks: Dictionary = {}
var learning: LearningProgress = LearningProgress.new()
var current_learning_id: String = ""
var current_learning_check: CheckBox
var learning_notice: Label
var learning_settings_notice: Label
var learning_summary: Label
var catalog_learned_count: Label
var catalog_learning: OptionButton
var progress_saved: bool = true
var preview_audio: PracticeAudio
var preview_importer: MidiImport
var preview_index: int = -1
var preview_document: SongDocument
var preview_status: Label
var more_song_grid: GridContainer
var catalog_filter_grid: GridContainer
var catalog_search: LineEdit
var catalog_filter_toggle: Button
var catalog_filter_panel: VBoxContainer
var catalog_level: OptionButton
var catalog_duration: OptionButton
var catalog_tempo: OptionButton
var catalog_instrument: OptionButton
var catalog_sort: OptionButton
var catalog_count: Label
var active_demo: int = -1
var pending_demo: int = -1
var active_library: int = -1
var pending_library: int = -1
var library_title: Label
var song_shelf: SongShelf
var songs_pin_check: CheckButton
var pause_navigation_check: CheckButton
var note_style_controls: Dictionary = {}
var note_ripples_check: CheckButton
var score_playhead_check: CheckButton
var songs_button: Button
var import_button: Button
var speed_picker: OptionButton
var scale_picker: OptionButton
var seek: HSlider
var seek_label: Label
var seek_dragging: bool = false
var seek_resume_playback: bool = false
var loop_from: SpinBox
var loop_to: SpinBox
var loop_check: CheckButton
var loop_button: Button
var repeat_current_button: Button
var repeat_target: int = 1
var repeat_off_button: Button
var loop_summary: Label
var loop_toggle: Button
var count_length: SpinBox
var speed_dragging: bool = false
var speed_readout: SpeedDragReadout
var speed_range_picker: OptionButton
var speed_range_limit: SpinBox
var speed_range_custom: VBoxContainer
var speed_range_caption: Label
const SPEED_RANGE_LIMITS: Array[float] = [0, 100, 150, 200, 400, 999]
var panel_speed: RelativeSpeedSlider
var speed_input: SpinBox
var main_speed: RelativeSpeedSlider
var speed_control: PanelContainer
var speed_unit_layout: BoxContainer
var keyboard: KeyboardNotes = KeyboardNotes.new()
var live: LivePlaying
var input_epoch: int = 0
var input_show: CheckButton
var input_feedback: CheckButton
var reading_view: String = "auto"
var playing_devices: PlayingDevices
var listening: ListeningControls
var audio_commands: AudioCommandControls
var reverb_check: CheckButton
var reverb_amount: HSlider
var reverb_caption: Label
var chorus_check: CheckButton
var instrument_picker: OptionButton
var keyboard_picker: OptionButton
var octave_picker: SpinBox
var keyboard_help: Label
var settings_notice: Label
var persist_preferences: bool = true
var preferences_ready: bool = false
var count_check: CheckButton
var metro_check: CheckButton
var mute_check: CheckButton
var hear_part_check: CheckButton
var part_audio_button: Button
var backing_box: HFlowContainer
var panel: VBoxContainer
var cancel_button: Button
var part: int = 0
var source_tick: float = 0.0
var state: String = "STATE_READY"
var speed: float = 1.0
# Session reference tempo; zero follows the unmodified song tempo map.
var bpm_override: float = 0.0
var source_bpm_button: Button
var song_details: SongDetails
var muted: Array[int] = []
var updating: bool = false
var title: String = ""
var import_name: String = ""
var max_import_usec: int = 0
var started_msec: int = 0
var paused_in_count: bool = false
const SPEEDS: Array[float] = [0.1, 0.125, 0.25, 0.4, 0.5, 0.6, 0.75, 0.8, 0.9, 1.0, 1.1, 1.25, 1.5, 1.75, 2.0]
var bpm_input: SpinBox
var tempo_caption: Label
var song_title: Label
var brand_label: Label
var notice_button: Button
var tempo_button: Button
var metro_button: Button
var stop_button: Button
var layout_button: Button
var preset_choice_buttons: Dictionary = {}
var active_preset: String = "guitar"
var quick_row: HFlowContainer
var slower_button: Button
var faster_button: Button
var original_button: Button
var menu_overlay: Control
var picker_overlay: Control
var picker_panel: PanelContainer
var picker_scroll: ScrollContainer
var picker_choices: VBoxContainer
var picker_source: OptionButton
var picker_close: Button
var menu_button: Button
var reading_help_button: Button
var tuner_button: Button
var quick_tuner: Button
var quick_mute: Button
var menu_scroll: ScrollContainer
var page_label: Label
var page_navigation: HBoxContainer
var page_previous: Button
var page_next: Button
var page_follow: Button
var seek_navigation: HBoxContainer
var view_picker: OptionButton
var music_layout_controls: Dictionary = {}
var quick_music_layout: Array[OptionButton] = []
var music_layout: Dictionary = {"lines": 1, "spacing": 100, "staff": 150}
var tv_music_layout: Dictionary = {"lines": 6, "spacing": 80, "staff": 150}
const MUSIC_LAYOUT_VALUES: Dictionary = {"lines": [1, 2, 3, 4, 5, 6], "spacing": [50, 65, 80, 100, 125, 150], "staff": [100, 150, 200, 250]}
var notation_picker: OptionButton
var notation_rows: Array[Dictionary] = NotationRows.defaults()
var notation_rows_box: VBoxContainer
var notation_rows_notice: Label
var notation_rows_load_status: String = "ok"
var drawer: PanelContainer
var drawer_column: VBoxContainer
var drawer_body: VBoxContainer
var drawer_title: Label
var menu_close: Button
var drawers: Dictionary = {}
var opened_drawer: String = ""
var scroll: ScrollContainer
var appearance_mode: String = "system"
var dark_mode: bool = false
var appearance_picker: OptionButton
var background_style: String = "ribbon"
var background_picker: OptionButton
var paper: PanelContainer
var theater_context: HBoxContainer
var reading_tools: HFlowContainer
var color_legend: HFlowContainer
var color_legend_swatches: Array[ColorRect] = []
var color_legend_captions: Array[Label] = []
var color_legend_tokens: Array[String] = ["note_open", "note_first", "note_move", "rest", "warning"]
var drawer_history: Array[Dictionary] = []
var drawer_navigation: int = 0
var menu_back: Button
var options_menu: OptionsMenu
var previous_focus: Control
var header: BoxContainer
var header_scroll: TouchScrollContainer
var header_margin: MarginContainer
var header_actions: HFlowContainer
var dock_panel: PanelContainer
var dock_margin: MarginContainer
var transport_row: HFlowContainer
var content_margin: MarginContainer
var view_button: Button
var landscape: bool = false
var controls_on_side: bool = false
var compact: bool = false
var status_key: String = "START_HINT"
var root_box: BoxContainer
var dock: BoxContainer
var idle_timer: Timer
var position_updates: int = 0
var instrument_slider: HSlider
var click_slider: HSlider
var fixtures: Array[String] = ["first_melody", "changing_tempo", "format0", "held_notes", "dense_chord"]
const BUILT_IN_LIBRARY: Array[Dictionary] = [
	{"file": "ode_to_joy", "title_key": "LIBRARY_ODE_TO_JOY", "level": 1, "seconds": 38, "bpm": 100, "views": ["guitar", "piano"]},
	{"file": "fur_elise", "title_key": "LIBRARY_FUR_ELISE", "level": 2, "seconds": 29, "bpm": 72, "views": ["guitar", "piano"]},
	{"file": "spring", "title_key": "LIBRARY_SPRING", "level": 1, "seconds": 34, "bpm": 100, "views": ["guitar", "piano"]},
	{"file": "canon_in_d", "title_key": "LIBRARY_CANON_IN_D", "level": 1, "seconds": 51, "bpm": 80, "views": ["guitar", "piano"]},
	{"file": "twinkle", "title_key": "LIBRARY_TWINKLE", "level": 0, "seconds": 29, "bpm": 100, "views": ["guitar", "piano"]},
	{"file": "the_entertainer", "title_key": "LIBRARY_THE_ENTERTAINER", "level": 2, "seconds": 26, "bpm": 80, "views": ["guitar", "piano"]},
	{"file": "mary_had_a_little_lamb", "title_key": "LIBRARY_MARY_HAD_A_LITTLE_LAMB", "level": 0, "seconds": 38, "bpm": 100, "views": ["guitar", "piano"]},
	{"file": "frere_jacques", "title_key": "LIBRARY_FRERE_JACQUES", "level": 0, "seconds": 38, "bpm": 100, "views": ["guitar", "piano"]},
	{"file": "auld_lang_syne", "title_key": "LIBRARY_AULD_LANG_SYNE", "level": 1, "seconds": 46, "bpm": 88, "views": ["guitar", "piano"]},
	{"file": "yankee_doodle", "title_key": "LIBRARY_YANKEE_DOODLE", "level": 2, "seconds": 38, "bpm": 100, "views": ["guitar", "piano"]},
	{"file": "brahms_lullaby", "title_key": "LIBRARY_BRAHMS_LULLABY", "level": 1, "seconds": 36, "bpm": 84, "views": ["guitar", "piano"]},
	{"file": "minuet_in_g", "title_key": "LIBRARY_MINUET_IN_G", "level": 2, "seconds": 58, "bpm": 100, "views": ["guitar", "piano"]},
	{"file": "row_your_boat", "title_key": "LIBRARY_ROW_YOUR_BOAT", "level": 0, "seconds": 40, "bpm": 96, "views": ["guitar", "piano"]},
	{"file": "jingle_bells", "title_key": "LIBRARY_JINGLE_BELLS", "level": 1, "seconds": 66, "bpm": 116, "views": ["guitar", "piano"]},
	{"file": "greensleeves", "title_key": "LIBRARY_GREENSLEEVES", "level": 2, "seconds": 66, "bpm": 90, "views": ["guitar", "piano"]},
	{"file": "amazing_grace", "title_key": "LIBRARY_AMAZING_GRACE", "level": 1, "seconds": 38, "bpm": 80, "views": ["guitar", "piano"]},
	{"file": "london_bridge", "title_key": "LIBRARY_LONDON_BRIDGE", "level": 0, "seconds": 24, "bpm": 80, "views": ["guitar", "piano"]},
	{"file": "old_macdonald", "title_key": "LIBRARY_OLD_MACDONALD", "level": 0, "seconds": 40, "bpm": 96, "views": ["guitar", "piano"]},
	{"file": "when_the_saints", "title_key": "LIBRARY_WHEN_THE_SAINTS", "level": 0, "seconds": 38, "bpm": 100, "views": ["guitar", "piano"]},
	{"file": "aura_lee", "title_key": "LIBRARY_AURA_LEE", "level": 1, "seconds": 44, "bpm": 88, "views": ["guitar", "piano"]},
	{"file": "silent_night", "title_key": "LIBRARY_SILENT_NIGHT", "level": 1, "seconds": 60, "bpm": 72, "views": ["guitar", "piano"]},
	{"file": "camptown_races", "title_key": "LIBRARY_CAMPTOWN_RACES", "level": 1, "seconds": 31, "bpm": 96, "views": ["guitar", "piano"]},
	{"file": "au_clair_de_la_lune", "title_key": "LIBRARY_AU_CLAIR_DE_LA_LUNE", "level": 0, "seconds": 44, "bpm": 88, "views": ["guitar", "piano"]},
	{"file": "hot_cross_buns", "title_key": "LIBRARY_HOT_CROSS_BUNS", "level": 0, "seconds": 36, "bpm": 80, "views": ["guitar", "piano"]},
	{"file": "simple_gifts", "title_key": "LIBRARY_SIMPLE_GIFTS", "level": 1, "seconds": 46, "bpm": 88, "views": ["guitar", "piano"]},
	{"file": "sakura_sakura", "title_key": "LIBRARY_SAKURA_SAKURA", "level": 1, "seconds": 42, "bpm": 80, "views": ["guitar", "piano"]},
	{"file": "pop_goes_the_weasel", "title_key": "LIBRARY_POP_GOES_THE_WEASEL", "level": 1, "seconds": 32, "bpm": 90, "views": ["guitar", "piano"]},
	{"file": "home_on_the_range", "title_key": "LIBRARY_HOME_ON_THE_RANGE", "level": 1, "seconds": 71, "bpm": 84, "views": ["guitar", "piano"]},
	{"file": "oh_susanna", "title_key": "LIBRARY_OH_SUSANNA", "level": 1, "seconds": 60, "bpm": 100, "views": ["guitar", "piano"]},
	{"file": "row_your_boat_compound", "title_key": "LIBRARY_ROW_YOUR_BOAT_COMPOUND", "level": 1, "seconds": 36, "bpm": 80, "views": ["guitar", "piano"]},
	{"file": "skye_boat_song", "title_key": "LIBRARY_SKYE_BOAT_SONG", "level": 2, "seconds": 54, "bpm": 80, "views": ["guitar", "piano"]},
	{"file": "long_long_ago", "title_key": "LIBRARY_LONG_LONG_AGO", "level": 1, "seconds": 44, "bpm": 88, "views": ["guitar", "piano"]},
	{"file": "daisy_bell", "title_key": "LIBRARY_DAISY_BELL", "level": 1, "seconds": 120, "bpm": 96, "views": ["guitar", "piano"]},
	{"file": "londonderry_air", "title_key": "LIBRARY_LONDONDERRY_AIR", "level": 2, "seconds": 57, "bpm": 72, "views": ["guitar", "piano"]},
	{"file": "piano_study", "title_key": "LIBRARY_PIANO_STUDY", "level": 1, "seconds": 22, "bpm": 88, "views": ["piano"]},
]
const PRACTICE_PRESETS: Array[Dictionary] = [
	{"id": "guitar", "key": "PRESET_GUITAR", "rows": [{"type": "staff", "height": 144}, {"type": "tab", "height": 176}], "style": 0},
	{"id": "electric_bass", "key": "PRESET_ELECTRIC_BASS", "rows": [{"type": "bass", "height": 160}, {"type": "bass_tab", "height": 144}], "style": 0},
	{"id": "piano", "key": "PRESET_PIANO", "rows": [{"type": "treble", "height": 176}, {"type": "bass", "height": 176}], "style": 0},
	{"id": "piano_keys", "key": "PRESET_PIANO_KEYS", "rows": [{"type": "treble", "height": 176}, {"type": "bass", "height": 176}], "style": 0, "keyboard": true},
	{"id": "bass", "key": "PRESET_BASS", "rows": [{"type": "bass", "height": 240}], "style": 0},
	{"id": "pick", "key": "PRESET_PICK", "rows": [{"type": "staff", "height": 144}, {"type": "tab", "height": 176}], "style": 1},
	{"id": "finger", "key": "PRESET_FINGER", "rows": [{"type": "staff", "height": 144}, {"type": "tab", "height": 176}], "style": 2},
	{"id": "treble_focus", "key": "PRESET_TREBLE_FOCUS", "rows": [{"type": "treble", "height": 240}, {"type": "mini_bass", "height": 112}], "style": 0},
	{"id": "bass_focus", "key": "PRESET_BASS_FOCUS", "rows": [{"type": "bass", "height": 240}, {"type": "mini_treble", "height": 112}], "style": 0},
]

func _ready() -> void:
	HoverHelp.reset()
	if host == null: host = HostAdapter.new()
	add_child(host)
	host.picked.connect(_file_picked)
	host.hidden.connect(_suspended)
	host.touch_cancelled.connect(func(index: int) -> void:
		for slider: RelativeSpeedSlider in [main_speed, panel_speed]:
			if is_instance_valid(slider) and slider.pointer_active and slider.pointer_index == index: slider.cancel_pointer()
		if is_instance_valid(score_frame): score_frame.cancel_pointers()
		page_swipe_active = false
		var focused: Control = get_viewport().gui_get_focus_owner()
		if focused is FriendlyButton and focused.pointer_down: focused.cancel_pointer_action())
	host.focus_lost.connect(func() -> void:
		if is_instance_valid(main_speed): main_speed.cancel_pointer()
		if is_instance_valid(panel_speed): panel_speed.cancel_pointer()
		cancel_seek_drag()
		HoverHelp.pointer_down = false
		release_playing_inputs()
		# A permission prompt may temporarily take focus while connecting. Every
		# established capture, including one with no signal, must stop on blur.
		if listening != null and listening.listener.capture.enabled and listening.listener.capture.status != "INPUT_MIC_CONNECTING": listening.suspend_capture())
	host.fullscreen_changed.connect(update_fullscreen)
	host.fullscreen_failed.connect(func() -> void: set_status("FULLSCREEN_UNAVAILABLE"))
	var progress_result: Dictionary = host.load_learning_progress() if persist_preferences else {"ids": [], "status": "ok"}
	learning = LearningProgress.new(progress_result.ids)
	progress_saved = progress_result.status == "ok"
	if persist_preferences:
		motion_mode = host.load_display_choice("motion", ["system", "reduced", "full"], "system")
		shape_cues = host.load_display_choice("shape_cues", ["off", "on"], "off") == "on"
		font_style = host.load_display_choice("font", ["rounded", "simple"], "rounded")
		control_position = host.load_display_choice("control_position", ["left", "top", "right", "bottom"], "bottom")
		handedness = host.load_display_choice("handedness", ["left", "right"], "right")
	if persist_preferences: interface_id = host.load_display_choice("interface", PracticeInterfaces.IDS, default_interface())
	interface_provider = PracticeInterfaces.create(interface_id)
	startup_help_enabled = host.load_display_choice("startup_help", ["show", "hide"], "show") == "show" if persist_preferences else true
	var notation_result: Dictionary = host.load_notation_rows() if persist_preferences else {"rows": NotationRows.defaults(), "status": "ok"}
	notation_rows.assign(notation_result.rows)
	notation_rows_load_status = str(notation_result.status)
	sync_preset_marker()
	startup_help_pending = startup_help_enabled
	host.motion_changed.connect(apply_motion)
	host.exported.connect(func(success: bool) -> void: print_status.text = tr("PRINT_SAVED" if success else "PRINT_FAILED"))
	host.export_cancelled.connect(func() -> void: print_status.text = tr("CANCELLED"))
	audio = PracticeAudio.new()
	add_child(audio)
	preview_audio = PracticeAudio.new()
	add_child(preview_audio)
	for prefix: String in ["music_", "tv_music_"]:
		var profile: Dictionary = music_layout if prefix == "music_" else tv_music_layout
		for key: String in MUSIC_LAYOUT_VALUES:
			var allowed: Array[String] = []
			for value: int in MUSIC_LAYOUT_VALUES[key]: allowed.append(str(value))
			var storage_key: String = prefix + key
			if persist_preferences: profile[key] = int(host.load_display_choice(storage_key, allowed, str(profile[key])))
	var zoom_choices: Array[String] = []
	for zoom: int in range(20, 401, 5): zoom_choices.append(str(zoom))
	if persist_preferences: tv_zoom = float(host.load_display_choice("tv_zoom", zoom_choices, "65")) / 100.0
	if persist_preferences: theater_keep_controls = host.load_display_choice("theater_controls", ["auto", "keep"], "auto") == "keep"
	build_ui()
	build_picker_overlay()
	build_tv_edge()
	status_toast = StatusToast.new()
	add_child(status_toast)
	apply_music_layout()
	capture_view = CaptureView.new()
	add_child(capture_view)
	build_capture_toolbar()
	resized.connect(responsive)
	appearance_mode = host.load_appearance() if persist_preferences else "system"
	background_style = host.load_display_choice("background_style", ThemeBackdrop.STYLES, "ribbon") if persist_preferences else "ribbon"
	host.appearance_changed.connect(apply_appearance)
	apply_appearance()
	apply_motion()
	apply_scale(host.load_scale() if persist_preferences else 1.0)
	load_preferences()
	host.configure_activity(false)
	idle_timer = Timer.new()
	idle_timer.wait_time = 1.0
	idle_timer.timeout.connect(report_state)
	add_child(idle_timer)
	idle_timer.start()
	pass_scroll_input(root_box)
	pass_scroll_input(drawer)
	content_margin.minimum_size_changed.connect(update_main_scroll)
	for container: Control in [header_margin, dock_margin]:
		container.minimum_size_changed.connect(func() -> void:
			if not tv_active: update_main_scroll())
	load_library_item(0)

func pass_scroll_input(node: Node) -> void:
	if node is OptionButton:
		node.clip_text = true
		node.add_child(OptionMenuFit.new())
	if node is Control and not node is ScrollContainer and not node is Range and not node is LineEdit:
		if node.mouse_filter == Control.MOUSE_FILTER_STOP: node.mouse_filter = Control.MOUSE_FILTER_PASS
	for child: Node in node.get_children(): pass_scroll_input(child)

func build_picker_overlay() -> void:
	picker_overlay = Control.new()
	picker_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	picker_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(picker_overlay)
	var shade: ColorRect = ColorRect.new()
	shade.color = Color(0.08, 0.12, 0.22, 0.65)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed: close_choice_picker())
	picker_overlay.add_child(shade)
	picker_panel = PanelContainer.new()
	picker_panel.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 12))
	picker_overlay.add_child(picker_panel)
	var column: VBoxContainer = VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	picker_panel.add_child(column)
	picker_close = button("CLOSE", close_choice_picker)
	column.add_child(picker_close)
	picker_scroll = TouchScrollContainer.new()
	picker_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	picker_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(picker_scroll)
	picker_choices = VBoxContainer.new()
	picker_choices.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	picker_choices.add_theme_constant_override("separation", 8)
	picker_scroll.add_child(picker_choices)
	picker_overlay.hide()
	resized.connect(place_choice_picker)

func open_choice_picker(picker: OptionButton) -> void:
	if picker == null or picker.disabled or picker.item_count == 0: return
	picker_source = picker
	for child: Node in picker_choices.get_children():
		picker_choices.remove_child(child)
		child.queue_free()
	for index: int in range(picker.item_count):
		var item_index: int = index
		var choice: Button = button("PICKER_CHOICE", func() -> void: choose_picker_item(item_index))
		choice.text = tr("PICKER_CURRENT") % picker.get_item_text(index) if picker.selected == index else picker.get_item_text(index)
		choice.tooltip_text = picker.get_item_text(index)
		choice.icon = picker.get_item_icon(index)
		choice.disabled = picker.is_item_disabled(index)
		choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if picker.selected == index:
			choice.icon = UIIcons.get_icon("CHOICE_CHECK")
			choice.set_meta("color_role", "reading")
			UIAppearance.apply_roles(choice, dark_mode, appearance_mode == "midnight")
		picker_choices.add_child(choice)
	picker_overlay.show()
	place_choice_picker()
	picker_scroll.scroll_vertical = 0
	for choice: Button in picker_choices.get_children():
		if not choice.disabled:
			choice.grab_focus()
			break

func place_choice_picker() -> void:
	if picker_overlay == null or not picker_overlay.visible or not is_instance_valid(picker_source): return
	var box_size: Vector2 = Vector2(minf(size.x - 16, 560), minf(size.y - 16, minf(720, 76 + picker_source.item_count * 72)))
	picker_panel.size = box_size
	picker_panel.position = (size - box_size) / 2

func choose_picker_item(index: int) -> void:
	var selected: OptionButton = picker_source
	close_choice_picker()
	if not is_instance_valid(selected) or selected.disabled or index < 0 or index >= selected.item_count or selected.is_item_disabled(index): return
	selected.select(index)
	selected.item_selected.emit(index)

func close_choice_picker() -> void:
	picker_overlay.hide()
	OptionMenuFit.focus_target(picker_source)
	picker_source = null

func set_status(key: String) -> void:
	if key in ["STORAGE_SESSION", "SETTINGS_RECOVERY"] and settings_notice != null:
		settings_notice.text = tr("SETTINGS_RECOVERY")
		settings_notice.show()
	status_key = key
	status.text = tr(key)
	var show_play_hint: bool = key == "WELCOME_TAP_PLAY"
	if status.visible != show_play_hint:
		status.visible = show_play_hint
		update_main_scroll.call_deferred()
	if show_play_hint: return
	if key in ["START_HINT", "STATE_PAUSED", "FOLLOW_HINT", "COUNTING", "STATE_COMPLETE"]:
		if key == "START_HINT" and last_status == "IMPORTING" and status_toast != null:
			status_toast.hide()
			status_toast.timer.stop()
			last_status = ""
		return
	last_status = key
	if status_toast != null:
		status_toast.reduced_motion = reduced_motion
		status_toast.show_message(tr(key))
		place_status()

func place_status() -> void:
	if status_toast == null: return
	status_toast.size = Vector2(minf(720, size.x - 32), 0)
	status_toast.position = Vector2((size.x - status_toast.size.x) / 2, 16)

func build_tv_edge() -> void:
	tv_controls_layer = BoxContainer.new()
	tv_controls_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tv_controls_layer)
	move_child(tv_controls_layer, menu_overlay.get_index())
	tv_controls_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tv_controls_space: Control = Control.new()
	tv_controls_space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv_controls_space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tv_controls_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tv_controls_layer.add_child(tv_controls_space)
	tv_tuck_timer = Timer.new()
	tv_tuck_timer.one_shot = true
	tv_tuck_timer.timeout.connect(tuck_tv_controls)
	add_child(tv_tuck_timer)
	tv_edge = PanelContainer.new()
	add_child(tv_edge)
	tv_edge_row = BoxContainer.new()
	tv_edge_row.add_theme_constant_override("separation", 4)
	tv_edge.add_child(tv_edge_row)
	tv_edge_pause = button("PAUSE", activate_play_control)
	tv_edge_pause.theme_type_variation = "PrimaryAction"
	tv_edge_pause.text = ""
	tv_edge_pause.custom_minimum_size = Vector2(72, 72)
	tv_edge_pause.add_theme_font_size_override("font_size", 28)
	tv_edge_row.add_child(tv_edge_pause)
	var reveal: Button = button("SHOW_CONTROLS", reveal_tv_controls)
	reveal.text = ""
	reveal.icon = UIIcons.get_icon("MENU")
	reveal.tooltip_text = tr("THEATER_REVEAL_TIP")
	tv_edge_row.add_child(reveal)
	tv_edge_fullscreen = button("EXIT_FULLSCREEN", toggle_fullscreen)
	var fullscreen: Button = tv_edge_fullscreen
	fullscreen.text = ""
	fullscreen.icon = UIIcons.get_icon("FULLSCREEN")
	fullscreen.tooltip_text = tr("FULLSCREEN")
	tv_edge_row.add_child(fullscreen)
	tv_edge.hide()

func tuck_tv_controls(immediate: bool = false) -> void:
	if not tv_active or theater_keep_controls or not audio.playing_practice or menu_overlay.visible or capture_active: return
	if not immediate and (main_speed.pointer_active or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or get_viewport().gui_get_focus_owner() is LineEdit):
		tv_tuck_timer.start(3)
		return
	for picker: OptionButton in quick_music_layout:
		if picker.get_popup().visible:
			tv_tuck_timer.start(3)
			return
	set_tv_tucked(true)
	tv_edge_pause.grab_focus()

func reveal_tv_controls() -> void:
	set_tv_tucked(false)
	play_button.grab_focus()
	if tv_active and not theater_keep_controls and audio.playing_practice: tv_tuck_timer.start(8)

func update_tv_playback() -> void:
	if tv_tuck_timer == null: return
	var playing: bool = tv_active and not theater_keep_controls and audio.playing_practice and not menu_overlay.visible and not capture_active
	if not playing:
		tv_tuck_timer.stop()
		set_tv_tucked(false)
	var just_started: bool = playing and not tv_was_playing
	tv_was_playing = playing
	if just_started: tuck_tv_controls(true)

func set_tv_tucked(tucked: bool) -> void:
	if tv_tucked == tucked: return
	var focus: Control = get_viewport().gui_get_focus_owner()
	var restore_focus: bool = not tucked and focus != null and tv_edge.is_ancestor_of(focus)
	tv_tucked = tucked
	if tv_controls_tween != null: tv_controls_tween.kill()
	var controls: Array[Control] = [header_margin]
	if dock_margin.get_parent() != header: controls.append(dock_margin)
	else:
		dock_margin.show()
		dock_margin.modulate.a = 1.0
		dock_margin.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_INHERITED
		dock_margin.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_INHERITED
	tv_edge.visible = tucked and not menu_overlay.visible
	for control: Control in controls:
		control.show()
		# Ignore the fading controls immediately, including keyboard focus.
		control.mouse_behavior_recursive = Control.MOUSE_BEHAVIOR_DISABLED if tucked else Control.MOUSE_BEHAVIOR_INHERITED
		control.focus_behavior_recursive = Control.FOCUS_BEHAVIOR_DISABLED if tucked else Control.FOCUS_BEHAVIOR_INHERITED
	if restore_focus: play_button.grab_focus()
	if reduced_motion:
		for control: Control in controls:
			control.modulate.a = 0.0 if tucked else 1.0
		return
	tv_controls_tween = create_tween().set_parallel(true)
	for control: Control in controls:
		tv_controls_tween.tween_property(control, "modulate:a", 0.0 if tucked else 1.0, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# Transparent controls retain their container sizes. Their reserved margins
	# and the score geometry therefore stay identical throughout either fade.

func fit_theater_margins() -> void:
	if not tv_active: return
	if controls_on_side:
		content_margin.add_theme_constant_override("margin_" + effective_control_position, ceili(maxf(header_margin.size.x, tv_edge.get_combined_minimum_size().x) + 8))
	else:
		var dock_height: int = ceili(maxf(dock_margin.size.y, tv_edge.get_combined_minimum_size().y + 16))
		var header_height: int = ceili(header_margin.size.y) + tv_controls_layer.get_theme_constant("separation")
		content_margin.add_theme_constant_override("margin_top", header_height + (dock_height if effective_control_position == "top" else 0))
		content_margin.add_theme_constant_override("margin_bottom", dock_height if effective_control_position == "bottom" else 0)

func place_tv_edge() -> void:
	if tv_edge == null: return
	tv_edge.size = tv_edge.get_combined_minimum_size()
	if controls_on_side:
		tv_edge.position = Vector2(8 if effective_control_position == "left" else size.x - tv_edge.size.x - 8, maxf(8, size.y - tv_edge.size.y - 8))
	else:
		tv_edge.position = Vector2((size.x - tv_edge.size.x) / 2, header_margin.size.y + 8 if effective_control_position == "top" else size.y - tv_edge.size.y - 8)

func theater_pointer_options(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_RIGHT:
		toggle_drawer("TV_VIEW")
		tv_button.accept_event()

func set_theater_controls(keep: bool) -> void:
	theater_keep_controls = keep
	theater_keep_check.set_pressed_no_signal(keep)
	update_tv_playback()
	if persist_preferences and not host.save_display_choice("theater_controls", "keep" if keep else "auto"): set_status("STORAGE_SESSION")

func build_tv_zoom(parent: Control) -> void:
	var caption: Label = label("TV_ZOOM", 18)
	caption.text = tr("TV_ZOOM") % roundi(tv_zoom * 100)
	caption.autowrap_mode = TextServer.AUTOWRAP_OFF if parent == tv_inline_zoom else TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(caption)
	tv_zoom_captions.append(caption)
	var slider: HSlider = CaptionSlider.new()
	slider.scrollable = false
	slider.min_value = 20
	slider.max_value = 400
	slider.step = 5
	slider.value = tv_zoom * 100
	slider.custom_minimum_size = Vector2(160, 48)
	slider.tooltip_text = tr("TV_ZOOM_HELP")
	slider.value_changed.connect(change_tv_zoom)
	slider.drag_started.connect(func() -> void: tv_tuck_timer.stop())
	slider.drag_ended.connect(func(_changed: bool) -> void:
		if tv_active and not theater_keep_controls and audio.playing_practice: tv_tuck_timer.start(8))
	parent.add_child(slider)
	tv_zoom_controls.append(slider)

func change_tv_zoom(value: float) -> void:
	if tv_active and not theater_keep_controls and audio.playing_practice: tv_tuck_timer.start(8)
	tv_zoom = clampf(value, 20, 400) / 100.0
	for slider: HSlider in tv_zoom_controls: slider.set_value_no_signal(tv_zoom * 100)
	for caption: Label in tv_zoom_captions: caption.text = tr("TV_ZOOM") % roundi(tv_zoom * 100)
	if score_frame != null:
		score_frame.zoom = tv_zoom
		score_frame.arrange()
	report_state.call_deferred()
	if persist_preferences and not host.save_display_choice("tv_zoom", str(roundi(tv_zoom * 100))): set_status("STORAGE_SESSION")

func label(key: String, font_size: int = 20) -> Label:
	var item: Label = CaptionLabel.new()
	item.text = tr(key)
	item.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.add_theme_font_size_override("font_size", font_size)
	item.set_meta("base_font_size", font_size)
	item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return item

func button(key: String, action: Callable) -> Button:
	var item: FriendlyButton = FriendlyButton.new()
	item.reduced_motion = reduced_motion
	item.text = tr(key)
	item.set_meta("hover_caption", tr(key))
	item.icon = UIIcons.get_icon(key)
	if UIAppearance.BUTTON_ROLES.has(key): item.set_meta("color_role", UIAppearance.BUTTON_ROLES[key])
	item.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	item.tooltip_text = tr("TIP_" + key) if TranslationServer.translate("TIP_" + key) != "TIP_" + key else tr(key)
	item.custom_minimum_size.y = 56
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	item.mouse_filter = Control.MOUSE_FILTER_PASS
	item.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	item.pressed.connect(func() -> void:
		if not item.suppress_action: action.call())
	item.help_requested.connect(show_control_help)
	return item

func check(key: String, checked: bool) -> CheckButton:
	var item: CheckButton = CheckButton.new()
	item.text = tr(key)
	item.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	item.mouse_filter = Control.MOUSE_FILTER_PASS
	item.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	item.button_pressed = checked
	item.custom_minimum_size.y = 56
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return item

func number_field(parent: Node, field: SpinBox, key: String) -> void:
	var row: NumberStepper = NumberStepper.new()
	var less: Button = button("NUMBER_LESS", func() -> void: row.change_by(-1))
	var more: Button = button("NUMBER_MORE", func() -> void: row.change_by(1))
	for item: Button in [less, more]:
		item.text = ""
		item.custom_minimum_size.x = 56
		item.tooltip_text = tr("NUMBER_DECREASE" if item == less else "NUMBER_INCREASE") % tr(key)
	parent.add_child(row)
	row.configure(field, less, more)

func menu_fields(parent: Node, minimum_ems: float = 5.5) -> MenuGrid:
	var fields: MenuGrid = MenuGrid.new()
	fields.max_columns = 2
	fields.minimum_ems = minimum_ems
	parent.add_child(fields)
	return fields

func menu_field(parent: Node, key: String) -> VBoxContainer:
	var field: VBoxContainer = VBoxContainer.new()
	field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	field.add_theme_constant_override("separation", 2)
	field.add_child(label(key, 16))
	parent.add_child(field)
	return field

func menu_link(parent: Node, key: String) -> void:
	var action: Button = button(key, func() -> void: toggle_drawer(key))
	action.custom_minimum_size.y = 48
	action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(action)

func flow(parent: Node) -> HFlowContainer:
	var row: HFlowContainer = HFlowContainer.new()
	row.add_theme_constant_override("h_separation", 8)
	row.add_theme_constant_override("v_separation", 8)
	parent.add_child(row)
	return row

func set_songs_pinned(enabled: bool) -> void:
	songs_pin_check.set_pressed_no_signal(enabled)
	song_shelf.visible = enabled
	if enabled:
		song_shelf.arrange()
		close_menu()
	update_main_scroll()
	save_preferences()

func build_note_styles(parent: VBoxContainer) -> void:
	var styles: MenuGrid = menu_fields(parent)
	for key: String in ["current", "next"]:
		var field: VBoxContainer = menu_field(styles, "NOTE_STYLE_CURRENT" if key == "current" else "NOTE_STYLE_NEXT")
		var picker: OptionButton = CaptionOption.new()
		picker.fit_to_longest_item = false
		picker.custom_minimum_size.y = 48
		var choices: Array = ["emphasis", "outline", "underline", "off"] if key == "current" else ["underline", "outline", "off"]
		for style: String in choices:
			picker.add_item(tr("NOTE_STYLE_" + style.to_upper()))
			picker.set_item_metadata(picker.item_count - 1, style)
		picker.item_selected.connect(func(_index: int) -> void: update_note_styles(); save_preferences())
		note_style_controls[key] = picker
		field.add_child(picker)
	note_ripples_check = check("NOTE_RIPPLES", true)
	score_playhead_check = check("SCORE_PLAYHEAD", true)
	for toggle: CheckButton in [note_ripples_check, score_playhead_check]:
		parent.add_child(toggle)
		toggle.toggled.connect(func(_value: bool) -> void: update_note_styles(); save_preferences())
	parent.add_child(button("NOTE_STYLES_PLAIN", func() -> void:
		for key: String in note_style_controls:
			var picker: OptionButton = note_style_controls[key]
			picker.select(picker.item_count - 1)
		note_ripples_check.set_pressed_no_signal(false)
		score_playhead_check.set_pressed_no_signal(false)
		update_note_styles()
		save_preferences()))

func update_note_styles() -> void:
	if score == null: return
	score.current_note_style = note_style_controls.current.get_item_metadata(note_style_controls.current.selected)
	score.next_note_style = note_style_controls.next.get_item_metadata(note_style_controls.next.selected)
	score.note_ripples = note_ripples_check.button_pressed
	score.score_playhead = score_playhead_check.button_pressed
	score.cursor.queue_redraw()
	score_frame.update_overview()
	if capture_view != null: capture_view.score.copy_note_styles(score)

func build_song_grid(parent: VBoxContainer) -> GridContainer:
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	parent.add_child(grid)
	return grid

func learned_check(key: String, font_size: int = 20) -> CheckBox:
	var item: CheckBox = CheckBox.new()
	item.text = tr(key)
	item.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	item.add_theme_font_size_override("font_size", font_size)
	item.set_meta("base_font_size", font_size)
	item.custom_minimum_size.y = 48
	item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return item

func add_song_button(grid: GridContainer, index: int) -> void:
	var key: String = str(BUILT_IN_LIBRARY[index].title_key)
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 8, appearance_mode == "midnight"))
	card.add_to_group("catalog_card")
	grid.add_child(card)
	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 4)
	card.add_child(content)
	var title_label: Button = button(key + "_NAME", func() -> void: load_library_item(index))
	title_label.alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_label.add_theme_font_size_override("font_size", 20)
	title_label.set_meta("base_font_size", 20)
	title_label.add_theme_font_override("font", UIAppearance.ui_font(font_style, true))
	title_label.add_to_group("catalog_heading")
	title_label.tooltip_text = tr("SONG_TRY_HELP") % tr(key)
	content.add_child(title_label)
	library_song_titles[index] = title_label
	library_song_buttons[index] = title_label
	var entry: Dictionary = BUILT_IN_LIBRARY[index]
	var marking: HFlowContainer = flow(content)
	marking.add_theme_constant_override("h_separation", 8)
	var level_key: String = ["SONG_LEVEL_FIRST", "SONG_LEVEL_GROWING_SHORT", "SONG_LEVEL_CHALLENGE"][int(entry.level)]
	var level: Label = label(level_key, 15)
	level.autowrap_mode = TextServer.AUTOWRAP_OFF
	level.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	marking.add_child(level)
	var marker: Label = label("SONG_CURRENT_BADGE", 14)
	marker.autowrap_mode = TextServer.AUTOWRAP_OFF
	marker.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	marking.add_child(marker)
	library_current_marks[index] = marker
	var actions: HFlowContainer = flow(content)
	actions.set_meta("input_actions", true)
	actions.add_theme_constant_override("h_separation", 4)
	var learned: CheckBox = learned_check("LEARNING_LEARNED", 15)
	learned.autowrap_mode = TextServer.AUTOWRAP_OFF
	learned.toggled.connect(func(enabled: bool) -> void: mark_learned("song:" + str(BUILT_IN_LIBRARY[index].file), enabled))
	actions.add_child(learned)
	library_learned_checks[index] = learned
	var about: Button = button("SONG_ABOUT", func() -> void: show_song_details(index))
	about.add_theme_font_size_override("font_size", 15)
	about.set_meta("base_font_size", 15)
	about.custom_minimum_size.y = 48
	about.autowrap_mode = TextServer.AUTOWRAP_OFF
	actions.add_child(about)
	var preview: Button = button("SONG_PREVIEW", func() -> void: toggle_song_preview(index))
	preview.custom_minimum_size = Vector2(48, 48)
	preview.set_meta("compact_preview", true)
	actions.add_child(preview)
	library_preview_buttons[index] = preview
	UIAppearance.apply_roles(card, dark_mode, appearance_mode == "midnight")
	update_song_button(index)

func catalog_choice(parent: VBoxContainer, title_key: String, keys: Array[String]) -> OptionButton:
	parent.add_child(label(title_key, 18))
	var choice: OptionButton = CaptionOption.new()
	choice.fit_to_longest_item = false
	choice.custom_minimum_size.y = 56
	for key: String in keys: choice.add_item(tr(key))
	choice.item_selected.connect(func(_index: int) -> void: refresh_song_catalog())
	parent.add_child(choice)
	return choice

func catalog_indices() -> Array[int]:
	var result: Array[int] = []
	var query: String = catalog_search.text.strip_edges().to_lower()
	for index: int in range(BUILT_IN_LIBRARY.size()):
		var entry: Dictionary = BUILT_IN_LIBRARY[index]
		var learned: bool = learning.has("song:" + str(entry.file))
		if catalog_learning.selected == 1 and learned: continue
		if catalog_learning.selected == 2 and not learned: continue
		var searchable: String = tr(str(entry.title_key)).to_lower() + " " + str(entry.file).replace("_", " ")
		if not query.is_empty() and not searchable.contains(query): continue
		if catalog_level.selected > 0 and int(entry.level) != catalog_level.selected - 1: continue
		var seconds: int = int(entry.seconds)
		if catalog_duration.selected == 1 and seconds >= 30: continue
		if catalog_duration.selected == 2 and (seconds < 30 or seconds >= 45): continue
		if catalog_duration.selected == 3 and seconds < 45: continue
		var bpm: int = int(entry.bpm)
		if catalog_tempo.selected == 1 and bpm >= 90: continue
		if catalog_tempo.selected == 2 and (bpm < 90 or bpm > 105): continue
		if catalog_tempo.selected == 3 and bpm <= 105: continue
		if catalog_instrument.selected == 1 and not entry.views.has("guitar"): continue
		if catalog_instrument.selected == 2 and not entry.views.has("piano"): continue
		result.append(index)
	result.sort_custom(func(a: int, b: int) -> bool:
		var first: Dictionary = BUILT_IN_LIBRARY[a]
		var second: Dictionary = BUILT_IN_LIBRARY[b]
		var field: String = ["level", "title", "seconds", "bpm"][catalog_sort.selected]
		var left: Variant = tr(str(first.title_key)).to_lower() if field == "title" else first[field]
		var right: Variant = tr(str(second.title_key)).to_lower() if field == "title" else second[field]
		if left == right: return tr(str(first.title_key)).nocasecmp_to(tr(str(second.title_key))) < 0
		return left < right)
	return result

func refresh_song_catalog() -> void:
	if more_song_grid == null: return
	stop_song_preview()
	for child: Node in more_song_grid.get_children():
		more_song_grid.remove_child(child)
		child.queue_free()
	library_song_buttons.clear()
	library_preview_buttons.clear()
	library_song_titles.clear()
	library_current_marks.clear()
	library_learned_checks.clear()
	var indices: Array[int] = catalog_indices()
	for index: int in indices: add_song_button(more_song_grid, index)
	catalog_count.text = tr("SONG_CATALOG_COUNT") % [indices.size(), BUILT_IN_LIBRARY.size()]
	if indices.is_empty(): catalog_count.text = tr("SONG_CATALOG_EMPTY")
	catalog_count.visible = indices.size() < BUILT_IN_LIBRARY.size()
	# Rebuilt cards need sizing at the current text scale without a window resize.
	adapt_flow.call_deferred(more_song_grid)

func update_song_button(index: int) -> void:
	if not library_song_buttons.has(index): return
	var item: Button = library_song_buttons[index]
	var entry: Dictionary = BUILT_IN_LIBRARY[index]
	var title_text: String = tr(str(entry.title_key))
	library_song_titles[index].text = tr(str(entry.title_key) + "_NAME")
	library_current_marks[index].text = tr("SONG_CURRENT_BADGE") if index == active_library else " "
	library_current_marks[index].visible = index == active_library
	library_learned_checks[index].set_pressed_no_signal(learning.has("song:" + str(entry.file)))
	library_learned_checks[index].tooltip_text = tr("LEARNING_MARK_HELP") % title_text
	item.tooltip_text = tr("SONG_TRY_HELP") % title_text
	var preview: Button = library_preview_buttons[index]
	var playing: bool = index == preview_index and preview_audio != null and preview_audio.playing_practice
	preview.text = "" if preview.get_meta("compact_preview", false) else tr("SONG_PREVIEW_STOP" if playing else "SONG_PREVIEW")
	preview.set_meta("hover_caption", tr("SONG_PREVIEW_STOP_HELP" if playing else "SONG_PREVIEW_HELP") % title_text)
	preview.icon = UIIcons.get_icon("SONG_PREVIEW_STOP" if playing else "SONG_PREVIEW")
	preview.tooltip_text = tr("SONG_PREVIEW_STOP_HELP" if playing else "SONG_PREVIEW_HELP") % title_text

func build_color_legend(parent: Control) -> void:
	color_legend = HFlowContainer.new()
	color_legend.add_theme_constant_override("h_separation", 10)
	color_legend.add_theme_constant_override("v_separation", 4)
	color_legend.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(color_legend)
	var title: Label = label("COLOR_KEY", 14)
	title.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	title.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	color_legend.add_child(title)
	for index: int in range(color_legend_tokens.size()):
		var chip: HBoxContainer = HBoxContainer.new()
		chip.add_theme_constant_override("separation", 4)
		chip.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		var swatch: ColorRect = ColorRect.new()
		swatch.custom_minimum_size = Vector2(14, 14)
		swatch.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		color_legend_swatches.append(swatch)
		chip.add_child(swatch)
		var caption: Label = label(["COLOR_OPEN", "COLOR_FIRST", "COLOR_MOVE", "COLOR_REST", "COLOR_UNPLACED"][index], 14)
		caption.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		caption.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		color_legend_captions.append(caption)
		chip.add_child(caption)
		color_legend.add_child(chip)
	update_color_legend()

func update_color_legend() -> void:
	if color_legend_swatches.is_empty(): return
	for index: int in range(color_legend_swatches.size()):
		color_legend_swatches[index].color = get_theme_color(color_legend_tokens[index], "LibreTabs")
	var keys: Array[String] = ["COLOR_OPEN", "COLOR_FIRST", "COLOR_MOVE", "COLOR_REST", "COLOR_UNPLACED"]
	if shape_cues:
		keys = ["COLOR_OPEN_SHAPE", "COLOR_FIRST_SHAPE", "COLOR_MOVE_SHAPE", "COLOR_REST", "COLOR_UNPLACED"]
	for index: int in range(mini(color_legend_captions.size(), keys.size())):
		color_legend_captions[index].text = tr(keys[index])

func surface(color: String, padding: int = 16) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = Color(color)
	box.set_corner_radius_all(16)
	box.content_margin_left = padding
	box.content_margin_right = padding
	box.content_margin_top = padding
	box.content_margin_bottom = padding
	return box

func build_ui() -> void:
	speed_readout = SpeedDragReadout.new()
	add_child(speed_readout)
	PracticeSurface.build(self)

func default_interface() -> String:
	var viewport_size: Vector2 = get_viewport_rect().size
	return "touch" if minf(viewport_size.x, viewport_size.y) < 600 and host.prefers_touch_controls() else "classic"

func change_interface(id: String) -> void:
	if id not in PracticeInterfaces.IDS or id == interface_id: return
	interface_id = id
	interface_provider = PracticeInterfaces.create(id)
	for choice: String in interface_choices:
		(interface_choices[choice] as Button).set_pressed_no_signal(choice == id)
		(interface_choices[choice] as Button).icon = UIIcons.get_icon("INTERFACE_SELECTED" if choice == id else PracticeInterfaces.LABELS[choice])
	responsive()
	if persist_preferences and not host.save_display_choice("interface", id): set_status("STORAGE_SESSION")

func build_interface_menu() -> void:
	var choices: VBoxContainer = section("INTERFACE")
	var cards: MenuGrid = menu_fields(choices)
	for id: String in PracticeInterfaces.IDS:
		var card: VBoxContainer = VBoxContainer.new()
		card.add_theme_constant_override("separation", 2)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cards.add_child(card)
		var action: Button = button(PracticeInterfaces.LABELS[id], func() -> void: change_interface(id))
		action.toggle_mode = true
		action.alignment = HORIZONTAL_ALIGNMENT_LEFT
		action.tooltip_text = tr(PracticeInterfaces.HELP[id])
		action.set_pressed_no_signal(interface_id == id)
		action.icon = UIIcons.get_icon("INTERFACE_SELECTED" if interface_id == id else PracticeInterfaces.LABELS[id])
		# The active choice is still a choice, not an off switch.
		action.pressed.connect(func() -> void: action.set_pressed_no_signal(interface_id == id))
		card.add_child(action)
		interface_choices[id] = action
		card.add_child(label(PracticeInterfaces.LABELS[id] + "_SUMMARY", 16))
	choices.add_child(button("LAYOUT_DONE", close_menu))

func section(key: String) -> VBoxContainer:
	var content: VBoxContainer = VBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	drawer_body.add_child(content)
	drawers[key] = content
	content.hide()
	return content

func build_welcome_menu() -> void:
	var welcome: VBoxContainer = section("WELCOME")
	welcome.add_theme_constant_override("separation", 4)
	welcome.minimum_size_changed.connect(func() -> void: fit_welcome_height.call_deferred())
	var begin_practice: Callable = func() -> void:
		close_menu()
		play_button.grab_focus()
	welcome_practice = button("WELCOME_PRACTICE", begin_practice)
	welcome_half_speed = button("WELCOME_HALF_SPEED", func() -> void:
		set_speed(0.5)
		begin_practice.call()
		if not audio.playing_practice and not score.manual_pan: set_status("WELCOME_TAP_PLAY"))
	welcome_half_speed.theme_type_variation = "PrimaryAction"
	welcome.add_child(welcome_half_speed)
	welcome_practice.custom_minimum_size.y = 48
	welcome.add_child(welcome_practice)
	var instruction: PanelContainer = PanelContainer.new()
	instruction.theme_type_variation = "QuickStartCue"
	welcome.add_child(instruction)
	welcome_read = label("WELCOME_READ_ODE", 18)
	instruction.add_child(welcome_read)
	welcome_repeat = button("REPEAT_MEASURE", func() -> void:
		if importer != null: return
		repeat_measure()
		begin_practice.call())
	welcome_repeat.custom_minimum_size.y = 48
	welcome.add_child(welcome_repeat)
	var actions: MenuGrid = menu_fields(welcome, 5)
	menu_link(actions, "LAYOUTS")
	menu_link(actions, "HELP")
	startup_help_check = CheckBox.new()
	startup_help_check.text = tr("WELCOME_STARTUP")
	startup_help_check.tooltip_text = tr("WELCOME_STARTUP_HELP")
	startup_help_check.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	startup_help_check.custom_minimum_size.y = 48
	startup_help_check.set_pressed_no_signal(startup_help_enabled)
	startup_help_check.toggled.connect(set_startup_help)
	welcome.add_child(startup_help_check)
	welcome_storage = label("STORAGE_SESSION", 18)
	welcome_storage.hide()
	welcome.add_child(welcome_storage)

func update_welcome() -> void:
	var notation: String = score.drawing_notation()
	var shows_tab: bool = notation in ["both", "tab"] or score.drawing_rows().any(
		func(row: Dictionary) -> bool: return NotationRows.is_tab(str(row.type)))
	var key: String = "WELCOME_READ_BODY"
	if not shows_tab:
		key = "WELCOME_READ_STAFF"
	elif not projection.bass and current_learning_id == "song:ode_to_joy" and part == 0 and projection.style == TabProjection.BASIC and is_zero_approx(source_tick) and not score.manual_pan:
		key = "WELCOME_READ_ODE"
	welcome_read.text = tr(key)
	welcome_repeat.disabled = song == null or importer != null

func build_preset_grid(parent: VBoxContainer, targets: Dictionary) -> GridContainer:
	var grid: MenuGrid = menu_fields(parent)
	for preset: Dictionary in PRACTICE_PRESETS:
		var id: String = str(preset.id)
		var choice: Button = button(str(preset.key), func() -> void: apply_preset(id))
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice.toggle_mode = true
		grid.add_child(choice)
		targets[id] = choice
	update_preset_buttons()
	return grid

func update_preset_buttons() -> void:
	for id: String in preset_choice_buttons:
		var choice: Button = preset_choice_buttons[id]
		var selected: bool = id == active_preset
		choice.set_pressed_no_signal(selected)
		choice.icon = UIIcons.get_icon("INTERFACE_SELECTED") if selected else null

func sync_preset_marker() -> void:
	active_preset = ""
	var style: int = arrangement_picker.selected if arrangement_picker != null else 0
	for preset: Dictionary in PRACTICE_PRESETS:
		if notation_rows == preset.rows and style == int(preset.style) and bool(preset.get("keyboard", false)) == (input_show != null and input_show.button_pressed):
			active_preset = str(preset.id)
			break
	update_preset_buttons()

func apply_preset(id: String) -> void:
	for preset: Dictionary in PRACTICE_PRESETS:
		if preset.id != id: continue
		var was_playing: bool = audio.playing_practice
		if was_playing: pause()
		active_preset = id
		notation_rows.assign((preset.rows as Array).duplicate(true))
		arrangement_picker.select(int(preset.style))
		apply_notation_rows(false)
		rebuild_notation_rows_editor()
		if id == "electric_bass": listening.select_profile(PitchListener.Profile.BASS)
		if song != null:
			var focus: int = preset_focus_part(id, part)
			if focus != part:
				var keep_tick: float = source_tick
				part_picker.select(focus)
				select_part(focus)
				source_tick = keep_tick
			else: update_arrangement()
		update_position()
		input_show.button_pressed = bool(preset.get("keyboard", false))
		update_preset_buttons()
		if was_playing: start(false)
		return

func preset_focus_part(id: String, fallback: int) -> int:
	if song == null: return fallback
	var pair: Array[int] = song.staff_pair()
	if pair.size() != 2: return fallback
	if id in ["electric_bass", "bass", "bass_focus"]: return pair[1]
	if id in ["treble_focus", "guitar", "pick", "finger"]: return pair[0]
	return fallback

func open_piano_example() -> void:
	apply_preset("piano")
	load_library_item(BUILT_IN_LIBRARY.size() - 1)

func set_startup_help(enabled: bool) -> void:
	startup_help_enabled = enabled
	if persist_preferences:
		welcome_storage.visible = not host.save_display_choice("startup_help", "show" if enabled else "hide")

func show_song_details(index: int) -> void:
	if index < 0 or index >= BUILT_IN_LIBRARY.size(): return
	# The pinned browser lives outside the drawer. Remember that origin so
	# Back closes details and restores the existing shelf's focus and scroll.
	if not menu_overlay.visible and song_shelf.visible:
		drawer_history.append({"key": ""})
	song_details.show_song(index)
	UIAppearance.apply_roles(song_details, dark_mode, appearance_mode == "midnight")
	scale_labels(song_details, theme.default_font_size / 20.0)
	toggle_drawer("SONG_DETAILS")

func build_drawers() -> void:
	var song_about: VBoxContainer = section("SONG_DETAILS")
	song_details = SongDetails.new()
	song_about.add_child(song_details)
	song_details.configure(self)
	var menu_index: VBoxContainer = section("MENU")
	drawers["SETTINGS"] = menu_index
	options_menu = OptionsMenu.new()
	menu_index.add_child(options_menu)
	options_menu.configure(self)
	build_interface_menu()
	build_welcome_menu()
	var control_help: VBoxContainer = section("CONTROL_HELP")
	help_text = label("TOUCH_HELP")
	control_help.add_child(help_text)
	build_print_menu()
	build_capture_menu()
	build_tv_menu()
	var presets: VBoxContainer = section("LAYOUTS")
	build_preset_grid(presets, preset_choice_buttons)
	presets.add_child(button("PRESET_PIANO_EXAMPLE", open_piano_example))
	presets.add_child(button("LAYOUT_DONE", close_menu))
	var views: VBoxContainer = section("SCORE_VIEW")
	var view_fields: MenuGrid = menu_fields(views)
	view_picker = CaptionOption.new()
	view_picker.tooltip_text = tr("VIEW_HELP")
	view_picker.custom_minimum_size.y = 56
	view_picker.fit_to_longest_item = false
	for key: String in ["SCORE_MODE_SCROLL", "SCORE_MODE_PAGES", "SCORE_MODE_FOLLOW"]:
		view_picker.add_item(tr(key))
	view_picker.item_selected.connect(func(_index: int) -> void: change_view())
	menu_field(view_fields, "SCORE_SCROLL_MODE").add_child(view_picker)
	build_music_layout_controls(view_fields, false)
	var score_links: MenuGrid = menu_fields(views)
	for key: String in ["LAYOUTS", "SCORE_ROWS", "NOTE_STYLES", "PRINT"]:
		menu_link(score_links, key)
	var rows: VBoxContainer = section("SCORE_ROWS")
	notation_picker = CaptionOption.new()
	notation_picker.custom_minimum_size.y = 56
	notation_picker.fit_to_longest_item = false
	for key: String in ["NOTATION_BOTH", "NOTATION_TAB", "NOTATION_STAFF"]: notation_picker.add_item(tr(key))
	OptionMenuFit.set_disabled(notation_picker, true)
	notation_picker.hide()
	notation_picker.item_selected.connect(func(_index: int) -> void: change_view())
	rows.add_child(notation_picker)
	notation_rows_box = VBoxContainer.new()
	notation_rows_box.add_theme_constant_override("separation", 8)
	rows.add_child(notation_rows_box)
	var add_row: OptionButton = CaptionOption.new()
	add_row.fit_to_longest_item = false
	add_row.custom_minimum_size.y = 48
	add_row.accessibility_name = tr("ADD_SCORE_ROW")
	for key: String in ["ADD_STAFF_ROW", "ADD_TAB_ROW", "ADD_PIANO_ROW", "ADD_MINI_TREBLE_ROW", "ADD_MINI_BASS_ROW", "ADD_BASS_TAB_ROW"]:
		add_row.add_item(tr(key))
	add_row.select(-1)
	add_row.text = tr("ADD_SCORE_ROW")
	add_row.item_selected.connect(func(index: int) -> void:
		add_notation_row(["staff", "tab", "piano", "mini_treble", "mini_bass", "bass_tab"][index])
		add_row.select(-1)
		add_row.text = tr("ADD_SCORE_ROW"))
	rows.add_child(add_row)
	rows.move_child(add_row, notation_rows_box.get_index())
	rows.add_child(button("RESTORE_NOTATION_ROWS", restore_notation_rows))
	notation_rows_notice = label("NOTATION_ROWS_RECOVERED", 16)
	notation_rows_notice.visible = notation_rows_load_status != "ok"
	rows.add_child(notation_rows_notice)
	rebuild_notation_rows_editor()
	build_note_styles(section("NOTE_STYLES"))
	var library: VBoxContainer = section("SONG_MENU")
	songs_pin_check = check("SONGS_PIN", false)
	songs_pin_check.tooltip_text = tr("SONGS_PIN_HELP")
	songs_pin_check.toggled.connect(set_songs_pinned)
	catalog_filter_panel = VBoxContainer.new()
	catalog_filter_panel.add_theme_constant_override("separation", 10)
	catalog_filter_panel.hide()
	catalog_filter_panel.add_child(songs_pin_check)
	library_title = label("SONG_CURRENT_ITEM", 18)
	library_title.max_lines_visible = 1
	library_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	catalog_filter_panel.add_child(library_title)
	current_learning_check = learned_check("LEARNING_CURRENT")
	current_learning_check.custom_minimum_size.y = 48
	current_learning_check.toggled.connect(func(enabled: bool) -> void: mark_learned(current_learning_id, enabled))
	catalog_filter_panel.add_child(current_learning_check)
	catalog_search = LineEdit.new()
	catalog_search.clear_button_enabled = true
	catalog_search.max_length = 128
	catalog_search.right_icon = UIIcons.get_tinted_icon("SONG_SEARCH", UIAppearance.color("ink", dark_mode, appearance_mode == "midnight"))
	catalog_search.add_theme_color_override("font_placeholder_color", UIAppearance.color("muted", dark_mode, appearance_mode == "midnight"))
	catalog_search.placeholder_text = tr("SONG_CATALOG_SEARCH_PLACEHOLDER")
	catalog_search.custom_minimum_size.y = 56
	catalog_search.text_changed.connect(func(_value: String) -> void: refresh_song_catalog())
	catalog_search.text_submitted.connect(func(_query: String) -> void:
		var matches: Array[int] = catalog_indices()
		if not matches.is_empty(): load_library_item(matches[0]))
	library.add_child(catalog_search)
	catalog_filter_toggle = button("SONG_LIBRARY_TOOLS", func() -> void:
		catalog_filter_panel.visible = not catalog_filter_panel.visible
		catalog_filter_toggle.set_pressed_no_signal(catalog_filter_panel.visible))
	catalog_filter_toggle.toggle_mode = true
	catalog_filter_toggle.icon = UIIcons.get_icon("SONG_FILTERS_SHOW")
	catalog_filter_toggle.custom_minimum_size.y = 48
	library.add_child(catalog_filter_toggle)
	library.add_child(catalog_filter_panel)
	menu_link(catalog_filter_panel, "MIDI_FILES")
	catalog_learning = CaptionOption.new()
	catalog_learning.custom_minimum_size.y = 48
	catalog_learning.fit_to_longest_item = false
	catalog_learning.tooltip_text = tr("LEARNING_FILTER_HELP")
	for key: String in ["LEARNING_ALL", "LEARNING_TO_LEARN", "LEARNING_LEARNED"]: catalog_learning.add_item(tr(key))
	catalog_learning.item_selected.connect(func(_index: int) -> void: refresh_song_catalog())
	catalog_filter_panel.add_child(catalog_learning)
	catalog_learned_count = label("LEARNING_LIBRARY_COUNT", 16)
	catalog_filter_panel.add_child(catalog_learned_count)
	learning_notice = label("LEARNING_RECOVERY", 16)
	library.add_child(learning_notice)
	catalog_filter_grid = GridContainer.new()
	catalog_filter_grid.columns = 2
	catalog_filter_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	catalog_filter_panel.add_child(catalog_filter_grid)
	var filters: Array[Array] = [
		["SONG_CATALOG_LEVEL", ["SONG_FILTER_ALL", "SONG_LEVEL_FIRST", "SONG_LEVEL_GROWING", "SONG_LEVEL_CHALLENGE"]],
		["SONG_CATALOG_DURATION", ["SONG_FILTER_ALL", "SONG_DURATION_SHORT", "SONG_DURATION_MEDIUM", "SONG_DURATION_LONG"]],
		["SONG_CATALOG_TEMPO", ["SONG_FILTER_ALL", "SONG_TEMPO_SLOW", "SONG_TEMPO_MIDDLE", "SONG_TEMPO_FAST"]],
		["SONG_CATALOG_INSTRUMENT", ["SONG_FILTER_ALL", "SONG_VIEW_GUITAR", "SONG_VIEW_PIANO"]],
	]
	var filter_choices: Array[OptionButton] = []
	for spec: Array in filters:
		var group: VBoxContainer = VBoxContainer.new()
		group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		catalog_filter_grid.add_child(group)
		var keys: Array[String] = []
		for key: String in spec[1]: keys.append(key)
		filter_choices.append(catalog_choice(group, str(spec[0]), keys))
	catalog_level = filter_choices[0]
	catalog_duration = filter_choices[1]
	catalog_tempo = filter_choices[2]
	catalog_instrument = filter_choices[3]
	catalog_sort = catalog_choice(catalog_filter_panel, "SONG_CATALOG_SORT", ["SONG_SORT_LEVEL", "SONG_SORT_TITLE", "SONG_SORT_DURATION", "SONG_SORT_BPM"])
	catalog_sort.item_selected.connect(func(_index: int) -> void: save_preferences())
	catalog_filter_panel.add_child(label("SONG_LEVEL_HELP", 16))
	catalog_count = label("SONG_CATALOG_COUNT", 18)
	library.add_child(catalog_count)
	preview_status = label("SONG_PREVIEW_READY", 16)
	library.add_child(preview_status)
	preview_status.hide()
	more_song_grid = build_song_grid(library)
	refresh_song_catalog()
	var files: VBoxContainer = section("MIDI_FILES")
	files.add_child(button("IMPORT_MIDI", open_midi))
	files.add_child(label("DEMOS", 18))
	demo_picker = CaptionOption.new()
	demo_picker.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	demo_picker.fit_to_longest_item = false
	demo_picker.clip_text = true
	demo_picker.custom_minimum_size.y = 56
	for index: int in range(fixtures.size()): demo_picker.add_item(tr("DEMO_%d" % index))
	demo_picker.item_selected.connect(load_demo)
	files.add_child(demo_picker)
	cancel_button = button("CANCEL", cancel_import)
	cancel_button.hide()
	files.add_child(cancel_button)
	files.add_child(label("PART_PICKER", 18))
	part_picker = CaptionOption.new()
	part_picker.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	part_picker.fit_to_longest_item = false
	part_picker.clip_text = true
	part_picker.custom_minimum_size.y = 56
	part_picker.item_selected.connect(select_part)
	files.add_child(part_picker)
	menu_link(files, "DETAILS")

	var tempo_primary: VBoxContainer = section("TEMPO")
	var tempo_secondary: VBoxContainer = section("PLAYBACK_TIMING")
	var speed_settings: VBoxContainer = section("SPEED_SETTINGS")
	tempo_caption = label("PLAYBACK_RATE", 18)
	tempo_primary.add_child(tempo_caption)
	panel_speed = RelativeSpeedSlider.new()
	panel_speed.min_value = 0
	panel_speed.max_value = 1
	panel_speed.step = 0.000001
	panel_speed.scrollable = false
	panel_speed.theme_type_variation = "TempoSlider"
	panel_speed.custom_minimum_size = Vector2(120, 56)
	panel_speed.set_percentage(100)
	bind_speed_slider(panel_speed)
	tempo_primary.add_child(panel_speed)
	hear_part_check = check("HEAR_MY_PART", true)
	hear_part_check.tooltip_text = tr("TIP_HEAR_MY_PART")
	hear_part_check.toggled.connect(func(enabled: bool) -> void: set_part_enabled(part, enabled))
	tempo_primary.add_child(hear_part_check)
	var exact: VBoxContainer = menu_field(tempo_primary, "SPEED_EXACT")
	speed_input = SpinBox.new()
	speed_input.min_value = RelativeSpeedSlider.MIN_PERCENT
	speed_input.max_value = 999
	speed_input.step = 0.01
	speed_input.suffix = "%"
	speed_input.custom_minimum_size.y = 56
	speed_input.value_changed.connect(func(percent: float) -> void: set_speed(percent / 100))
	number_field(exact, speed_input, "SPEED_EXACT")
	var speed_steps: MenuGrid = menu_fields(tempo_primary, 3.2)
	speed_steps.max_columns = 3
	slower_button = button("SLOWER", func() -> void: step_speed(-1))
	faster_button = button("FASTER", func() -> void: step_speed(1))
	original_button = button("ORIGINAL_SPEED", func() -> void: set_speed(1.0))
	slower_button.accessibility_name = tr("TIP_SLOWER")
	faster_button.accessibility_name = tr("TIP_FASTER")
	original_button.accessibility_name = tr("TIP_ORIGINAL_SPEED")
	for item: Button in [slower_button, faster_button, original_button]:
		item.custom_minimum_size.y = 48
		item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		speed_steps.add_child(item)
	var transport_actions: MenuGrid = menu_fields(tempo_secondary)
	for action: Button in [button("STOP", func() -> void: stop_practice(); close_menu()),
			button("RESTART", func() -> void: close_menu(); restart_song())]:
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		transport_actions.add_child(action)
	tempo_primary.move_child(speed_steps, hear_part_check.get_index() + 1)
	var presets_field: VBoxContainer = menu_field(tempo_primary, "SPEED_PRESETS")
	speed_picker = CaptionOption.new()
	speed_picker.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	speed_picker.fit_to_longest_item = false
	speed_picker.clip_text = true
	speed_picker.custom_minimum_size.y = 56
	for multiplier: float in SPEEDS: speed_picker.add_item(RelativeSpeedSlider.speed_caption(multiplier * 100, true))
	speed_picker.add_item(tr("SPEED_CUSTOM"))
	speed_picker.select(SPEEDS.find(1.0))
	speed_picker.item_selected.connect(change_speed)
	presets_field.add_child(speed_picker)

	var playback_links: MenuGrid = menu_fields(tempo_primary)
	menu_link(playback_links, "PLAYBACK_TIMING")
	menu_link(playback_links, "SPEED_SETTINGS")
	speed_settings.add_child(label("SPEED_RANGE", 18))
	speed_range_picker = CaptionOption.new()
	speed_range_picker.custom_minimum_size.y = 56
	speed_range_picker.fit_to_longest_item = false
	speed_range_picker.clip_text = true
	speed_range_picker.tooltip_text = tr("SPEED_RANGE_HELP")
	speed_range_picker.add_item(tr("SPEED_RANGE_AUTO"))
	for limit: float in SPEED_RANGE_LIMITS.slice(1):
		speed_range_picker.add_item(tr("SPEED_RANGE_VALUE") % RelativeSpeedSlider.percentage_text(limit))
	speed_range_picker.add_item(tr("SPEED_RANGE_CUSTOM"))
	speed_range_picker.item_selected.connect(change_speed_range)
	speed_settings.add_child(speed_range_picker)
	speed_range_custom = VBoxContainer.new()
	speed_settings.add_child(speed_range_custom)
	speed_range_custom.add_child(label("SPEED_RANGE_MAX", 18))
	speed_range_limit = SpinBox.new()
	speed_range_limit.min_value = RelativeSpeedSlider.MIN_PERCENT + 1
	speed_range_limit.max_value = 999
	speed_range_limit.step = 1
	speed_range_limit.value = 150
	speed_range_limit.suffix = "%"
	speed_range_limit.value_changed.connect(func(_limit: float) -> void: apply_speed_range())
	number_field(speed_range_custom, speed_range_limit, "SPEED_RANGE_MAX")
	speed_range_custom.hide()
	speed_range_caption = label("SPEED_RANGE", 18)
	speed_settings.add_child(speed_range_caption)

	metro_check = check("METRONOME", true)
	metro_check.tooltip_text = tr("CLICK_HELP")
	metro_check.toggled.connect(set_metronome)
	tempo_secondary.add_child(metro_check)
	count_check = check("COUNT_IN", true)
	count_check.tooltip_text = tr("COUNT_HELP")
	tempo_secondary.add_child(count_check)
	count_check.toggled.connect(func(_enabled: bool) -> void: save_preferences())
	pause_navigation_check = check("PAUSE_NAVIGATION", true)
	pause_navigation_check.tooltip_text = tr("PAUSE_NAVIGATION_HELP")
	pause_navigation_check.toggled.connect(func(_enabled: bool) -> void: save_preferences())
	tempo_secondary.add_child(pause_navigation_check)
	var count_field: VBoxContainer = menu_field(tempo_secondary, "COUNT_LENGTH")
	count_length = SpinBox.new()
	count_length.min_value = 1
	count_length.max_value = 4
	count_length.step = 1
	count_length.custom_minimum_size.y = 56
	count_length.value_changed.connect(func(_value: float) -> void: save_preferences())
	number_field(count_field, count_length, "COUNT_LENGTH")

	speed_settings.add_child(label("BPM_LABEL", 18))
	bpm_input = SpinBox.new()
	bpm_input.min_value = 10
	bpm_input.max_value = 400
	bpm_input.step = 1
	bpm_input.custom_minimum_size.y = 56
	bpm_input.value_changed.connect(change_bpm)
	number_field(speed_settings, bpm_input, "BPM_LABEL")
	source_bpm_button = button("BPM_USE_SONG", restore_song_bpm)
	speed_settings.add_child(source_bpm_button)
	bpm_input.tooltip_text = tr("TEMPO_HELP")

	var sound: VBoxContainer = section("SOUND")
	var parts: VBoxContainer = section("PLAYBACK_PARTS")
	mute_check = check("MUTE_MY_PART", false)
	parts.add_child(mute_check)
	parts.add_child(label("BACKING", 18))
	backing_box = flow(parts)
	mute_check.toggled.connect(func(pressed: bool) -> void: set_part_enabled(part, not pressed))
	sound.add_child(label("PRACTICE_INSTRUMENT"))
	instrument_picker = CaptionOption.new()
	instrument_picker.custom_minimum_size.y = 56
	instrument_picker.fit_to_longest_item = false
	instrument_picker.tooltip_text = tr("PRACTICE_INSTRUMENT_HELP")
	for key: String in PracticeSynth.LABELS: instrument_picker.add_item(tr(key))
	instrument_picker.item_selected.connect(func(index: int) -> void:
		audio.set_instrument(PracticeSynth.INSTRUMENTS[index])
		save_preferences())
	sound.add_child(instrument_picker)
	var sound_links: MenuGrid = menu_fields(sound)
	menu_link(sound_links, "PLAYBACK_PARTS")
	menu_link(sound_links, "SOUND_EFFECTS")
	instrument_slider = volume_control(sound, "INSTRUMENT_VOLUME", 85, true)
	click_slider = volume_control(sound, "CLICK_VOLUME", 35, false)

	var effects: VBoxContainer = section("SOUND_EFFECTS")
	reverb_check = check("ROOM_REVERB", true)
	reverb_check.tooltip_text = tr("REVERB_HELP")
	effects.add_child(reverb_check)
	reverb_caption = label("REVERB_AMOUNT", 18)
	effects.add_child(reverb_caption)
	reverb_amount = CaptionSlider.new()
	reverb_amount.min_value = 0
	reverb_amount.max_value = PracticeEffects.MAX_AMOUNT
	reverb_amount.step = 1
	reverb_amount.value = PracticeEffects.DEFAULT_AMOUNT
	reverb_amount.custom_minimum_size.y = 44
	reverb_amount.scrollable = false
	effects.add_child(reverb_amount)
	chorus_check = check("SOFT_CHORUS", false)
	chorus_check.tooltip_text = tr("CHORUS_HELP")
	effects.add_child(chorus_check)
	effects.add_child(button("EFFECTS_DRY", func() -> void:
		reverb_check.set_pressed_no_signal(false)
		chorus_check.set_pressed_no_signal(false)
		update_effects()))
	reverb_check.toggled.connect(func(_value: bool) -> void: update_effects())
	chorus_check.toggled.connect(func(_value: bool) -> void: update_effects())
	reverb_amount.value_changed.connect(func(_value: float) -> void: update_effects())

	var repeat: VBoxContainer = section("LOOP_TOOL")
	loop_summary = label("LOOP_OFF", 20)
	repeat.add_child(loop_summary)
	repeat_current_button = button("REPEAT_MEASURE", func() -> void: repeat_measure(repeat_target); close_menu())
	repeat.add_child(repeat_current_button)
	repeat.add_child(button("LOOP_RANGE_EDITOR", func() -> void: toggle_drawer("LOOP_RANGE_EDITOR")))
	repeat_off_button = button("DISABLE_LOOP", func() -> void:
		loop_check.button_pressed = false
		close_menu())
	repeat.add_child(repeat_off_button)
	repeat_current_button.tooltip_text = tr("REPEAT_MEASURE_HELP")

	var loops: VBoxContainer = section("LOOP_RANGE_EDITOR")
	var loop_actions: MenuGrid = menu_fields(loops, 5)
	loop_toggle = button("ENABLE_LOOP", func() -> void: loop_check.button_pressed = not loop_check.button_pressed)
	for action: Button in [loop_toggle, button("PLAY_SECTION", play_section)]:
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		loop_actions.add_child(action)
	loop_check = check("LOOP", false)
	loops.add_child(loop_check)
	# The named action above is also available to touch-and-hold help.
	loop_check.hide()
	loop_from = SpinBox.new()
	loop_to = SpinBox.new()
	for item: SpinBox in [loop_from, loop_to]:
		var field: VBoxContainer = menu_field(loops, "FROM" if item == loop_from else "THROUGH")
		item.min_value = 1
		item.max_value = 4
		item.value = 1 if item == loop_from else 2
		item.custom_minimum_size.y = 56
		item.tooltip_text = tr("LOOP_RANGE")
		item.value_changed.connect(func(_value: float) -> void: loop_changed(item == loop_to))
		number_field(field, item, "LOOP_FIRST" if item == loop_from else "LOOP_LAST")
	loop_check.toggled.connect(func(_pressed: bool) -> void: loop_changed())
	var endpoints: MenuGrid = menu_fields(loops, 5)
	for action: Button in [button("LOOP_START_HERE", func() -> void: set_loop_boundary(true)),
			button("LOOP_END_HERE", func() -> void: set_loop_boundary(false))]:
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		endpoints.add_child(action)
	loops.add_child(button("REPEAT_SONG", func() -> void: repeat_song(); close_menu()))

	var details: VBoxContainer = section("DETAILS")
	arrangement_caption = label("ARRANGEMENT_STYLE", 18)
	details.add_child(arrangement_caption)
	arrangement_picker = CaptionOption.new()
	arrangement_picker.custom_minimum_size.y = 56
	arrangement_picker.fit_to_longest_item = false
	for key: String in ["ARRANGEMENT_BASIC", "ARRANGEMENT_STRUM", "ARRANGEMENT_FINGER"]: arrangement_picker.add_item(tr(key))
	arrangement_picker.item_selected.connect(set_arrangement_style)
	details.add_child(arrangement_picker)
	arrangement_help = label("BASIC_ARRANGEMENT_HELP", 18)
	details.add_child(arrangement_help)
	summary = label("ARRANGEMENT")
	details.add_child(summary)
	warning = label("PROTOTYPE_LIMIT", 18)
	details.add_child(warning)
	settings_notice = label("SETTINGS_SAVED", 16)
	settings_notice.hide()
	menu_index.add_child(settings_notice)
	var reset_section: VBoxContainer = section("RESET_SETTINGS")
	reset_section.add_child(label("RESET_SETTINGS_CONFIRM", 18))
	reset_section.add_child(button("RESET_SETTINGS_DO", reset_preferences))
	reset_section.add_child(button("SETTINGS_CANCEL", go_back))
	var progress_section: VBoxContainer = section("LEARNING_PROGRESS")
	learning_summary = label("LEARNING_COUNTS", 20)
	progress_section.add_child(learning_summary)
	learning_settings_notice = label("LEARNING_RECOVERY", 16)
	learning_settings_notice.hide()
	progress_section.add_child(learning_settings_notice)
	progress_section.add_child(button("SONG_MENU", func() -> void: toggle_drawer("SONG_MENU")))
	progress_section.add_child(button("LEARNING_CLEAR", func() -> void: toggle_drawer("LEARNING_CLEAR")))
	var clear_section: VBoxContainer = section("LEARNING_CLEAR")
	clear_section.add_child(label("LEARNING_CLEAR_CONFIRM", 18))
	clear_section.add_child(button("LEARNING_CLEAR_DO", clear_learning_progress))
	clear_section.add_child(button("SETTINGS_CANCEL", go_back))
	var inputs: VBoxContainer = section("INPUTS")
	input_show = check("INPUT_SHOW", false)
	input_show.text = tr("INPUT_SHOW")
	input_show.custom_minimum_size.y = 48
	input_show.toggled.connect(func(enabled: bool) -> void:
		live.set_keyboard_visible(enabled)
		sync_preset_marker()
		save_preferences())
	inputs.add_child(input_show)
	var feedback_check: CheckButton = check("INPUT_FEEDBACK", true)
	input_feedback = feedback_check
	feedback_check.text = tr("INPUT_FEEDBACK")
	feedback_check.tooltip_text = tr("INPUT_FEEDBACK_HELP")
	feedback_check.button_pressed = true
	feedback_check.toggled.connect(func(enabled: bool) -> void:
		live.set_feedback_enabled(enabled)
		save_preferences())
	inputs.add_child(feedback_check)
	inputs.add_child(button("INPUT_PANIC", release_playing_inputs))
	var input_links: MenuGrid = menu_fields(inputs)
	for key: String in ["MIDI_DEVICES", "KEYBOARD", "TUNER"]:
		menu_link(input_links, key)
	var midi: VBoxContainer = section("MIDI_DEVICES")
	playing_devices = PlayingDevices.new()
	playing_devices.allow_notes = func() -> bool: return not menu_overlay.visible and importer == null
	playing_devices.show_keyboard.connect(func() -> void: input_show.button_pressed = true)
	midi.add_child(playing_devices)
	var tuner_section: VBoxContainer = section("TUNER")
	listening = ListeningControls.new()
	listening.allow_notes = func() -> bool: return not menu_overlay.visible and importer == null
	listening.stop_playback.connect(pause)
	tuner_section.add_child(listening)
	listening.preference_changed.connect(save_preferences)
	quick_tuner = button("INPUT_TUNER_ENABLED", func() -> void: pass)
	quick_tuner.toggle_mode = true
	quick_mute = button("INPUT_PLAYBACK_MUTE", func() -> void: pass)
	quick_mute.toggle_mode = true
	quick_tuner.toggled.connect(func(enabled: bool) -> void:
		if (quick_tuner as FriendlyButton).suppress_action: update_quick_listening()
		else: listening.tuner_check.button_pressed = enabled)
	quick_mute.toggled.connect(func(muted_audio: bool) -> void:
		if (quick_mute as FriendlyButton).suppress_action: update_quick_listening()
		else: listening.playback_mute.button_pressed = muted_audio)
	listening.playback_mute_changed.connect(func(muted_audio: bool) -> void:
		audio.set_instrument_muted(muted_audio)
		preview_audio.set_instrument_muted(muted_audio))
	listening.quick_controls_changed.connect(update_quick_listening)
	update_quick_listening()
	listening.commands_requested.connect(func() -> void: toggle_drawer("AUDIO_COMMANDS"))
	var command_section: VBoxContainer = section("AUDIO_COMMANDS")
	audio_commands = AudioCommandControls.new()
	audio_commands.available = audio_commands_available
	audio_commands.activated.connect(func() -> void: toggle_drawer("AUDIO_COMMANDS"))
	audio_commands.command_requested.connect(run_audio_command)
	audio_commands.preference_changed.connect(save_preferences)
	audio_commands.status_changed.connect(func() -> void:
		listening.command_status.visible = audio_commands.enabled
		listening.command_status.text = audio_commands.status_label.text)
	command_section.add_child(audio_commands)
	var command_help: VBoxContainer = section("AUDIO_COMMANDS_GUIDE")
	for key: String in ["AUDIO_COMMANDS_WAKE", "AUDIO_COMMANDS_HELP", "AUDIO_COMMANDS_LIMIT"]:
		command_help.add_child(label(key, 18))
	menu_link(command_section, "AUDIO_COMMANDS_GUIDE")
	menu_link(command_section, "TUNER")
	listening.listener.observation.connect(audio_commands.observe)
	var keys: VBoxContainer = section("KEYBOARD")
	keys.add_child(label("KEYBOARD_LAYOUT"))
	keyboard_picker = CaptionOption.new()
	keyboard_picker.custom_minimum_size.y = 56
	keyboard_picker.fit_to_longest_item = false
	for key: String in ["KEYBOARD_LOWER", "KEYBOARD_HOME"]: keyboard_picker.add_item(tr(key))
	keyboard_picker.item_selected.connect(func(index: int) -> void:
		release_playing_inputs()
		keyboard.layout = ["lower", "home"][index]
		update_keyboard_help()
		save_preferences())
	keys.add_child(keyboard_picker)
	keys.add_child(label("KEYBOARD_OCTAVE"))
	octave_picker = SpinBox.new()
	octave_picker.min_value = 2
	octave_picker.max_value = 5
	octave_picker.step = 1
	octave_picker.custom_minimum_size.y = 56
	octave_picker.value_changed.connect(func(value: float) -> void:
		release_playing_inputs()
		keyboard.octave = int(value)
		save_preferences())
	number_field(keys, octave_picker, "KEYBOARD_OCTAVE")
	menu_link(keys, "HELP")
	var help: VBoxContainer = section("HELP")
	help.add_child(button("WELCOME", func() -> void: toggle_drawer("WELCOME")))
	keyboard_help = label("KEYBOARD_HELP_LOWER", 18)
	for key: String in ["HELP_STRINGS", "HELP_FRETS", "HELP_TIMING", "HELP_STAFF", "HELP_HIGHLIGHTS", "HELP_WARNINGS", "HELP_TECHNIQUES", "VIEW_HELP"]:
		help.add_child(label(key, 20))
	help.add_child(label("TOUCH_HELP"))
	help.add_child(label("PLAYER_SHORTCUTS"))
	for key: String in ["INPUT_PIANO_HELP", "INPUT_TAB_HELP", "KEYBOARD_EXPLAIN"]:
		help.add_child(label(key, 18))
	help.add_child(keyboard_help)
	help.add_child(button("KEYBOARD", func() -> void: toggle_drawer("KEYBOARD")))
	var about: VBoxContainer = section("ABOUT")
	var version_label: Label = label("ABOUT_VERSION", 18)
	version_label.text = tr("ABOUT_VERSION") % ProjectSettings.get_setting("application/config/version")
	about.add_child(version_label)
	var links: MenuGrid = menu_fields(about)
	links.add_child(button("OPEN_SOURCE", func() -> void: host.open_url("https://github.com/bluehexagons/libretabs")))
	links.add_child(button("REPORT_ISSUE", func() -> void: host.open_url("https://github.com/bluehexagons/libretabs/issues")))
	links.add_child(button("REPORT_SECURITY", func() -> void: host.open_url("https://github.com/bluehexagons/libretabs/security/advisories/new")))
	build_display_menu()
	links.add_child(button("NOTICES", show_notices))
	for action: Button in links.get_children(): action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	offline = label("OFFLINE_PENDING", 18)
	about.add_child(offline)

func settings_group(parent: Node, key: String, icon_key: String) -> SettingsGroup:
	var group: SettingsGroup = SettingsGroup.new()
	parent.add_child(group)
	group.configure(tr(key) if not key.is_empty() else "", UIIcons.get_icon(icon_key))
	return group

func build_display_menu() -> void:
	var display: VBoxContainer = section("DISPLAY")
	display.add_theme_constant_override("separation", 10)
	var readability: SettingsGroup = settings_group(display, "DISPLAY_READABILITY", "SCORE_VIEW")
	scale_picker = CaptionOption.new()
	scale_picker.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	scale_picker.fit_to_longest_item = false
	scale_picker.clip_text = true
	scale_picker.custom_minimum_size.y = 56
	for percent: int in [100, 150, 200]: scale_picker.add_item(tr("SCALE_VALUE") % percent)
	scale_picker.item_selected.connect(func(index: int) -> void:
		var factor: float = [1.0, 1.5, 2.0][index]
		apply_scale(factor)
		if persist_preferences and not host.save_scale(factor): set_status("STORAGE_SESSION"))
	readability.field(tr("TEXT_SIZE")).add_child(scale_picker)
	font_picker = CaptionOption.new()
	font_picker.custom_minimum_size.y = 56
	font_picker.fit_to_longest_item = false
	for key: String in ["FONT_ROUNDED", "FONT_SIMPLE"]: font_picker.add_item(tr(key))
	font_picker.select(0 if font_style == "rounded" else 1)
	font_picker.item_selected.connect(func(index: int) -> void:
		font_style = ["rounded", "simple"][index]
		apply_appearance()
		if persist_preferences and not host.save_display_choice("font", font_style): set_status("STORAGE_SESSION"))
	readability.field(tr("FONT_CHOICE")).add_child(font_picker)
	shape_cue_check = check("NOTE_SHAPE_CUES", shape_cues)
	shape_cue_check.tooltip_text = tr("NOTE_SHAPE_CUES_HELP")
	shape_cue_check.toggled.connect(set_shape_cues)
	readability.add_child(shape_cue_check)
	var colors: SettingsGroup = settings_group(display, "DISPLAY_COLORS", "DISPLAY")
	appearance_picker = CaptionOption.new()
	appearance_picker.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	appearance_picker.fit_to_longest_item = false
	appearance_picker.custom_minimum_size.y = 56
	for key: String in ["APPEARANCE_SYSTEM", "APPEARANCE_LIGHT", "APPEARANCE_DARK", "APPEARANCE_MIDNIGHT"]: appearance_picker.add_item(tr(key))
	appearance_picker.item_selected.connect(change_appearance)
	colors.field(tr("APPEARANCE")).add_child(appearance_picker)
	background_picker = CaptionOption.new()
	background_picker.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	background_picker.fit_to_longest_item = false
	background_picker.custom_minimum_size.y = 56
	for key: String in ["BACKGROUND_RIBBON", "BACKGROUND_GRADIENT", "BACKGROUND_SOLID", "BACKGROUND_WARM", "BACKGROUND_SLATE", "BACKGROUND_HORIZON", "BACKGROUND_DOTS"]: background_picker.add_item(tr(key))
	background_picker.item_selected.connect(change_background_style)
	background_picker.tooltip_text = tr("BACKGROUND_STYLE_HELP")
	colors.field(tr("BACKGROUND_STYLE")).add_child(background_picker)
	var display_links: MenuGrid = menu_fields(display)
	menu_link(display_links, "DISPLAY_CONTROLS")
	menu_link(display_links, "DISPLAY_MOTION")
	var placement: SettingsGroup = settings_group(section("DISPLAY_CONTROLS"), "", "")
	control_position_picker = CaptionOption.new()
	control_position_picker.custom_minimum_size.y = 56
	control_position_picker.fit_to_longest_item = false
	for key: String in ["CONTROL_LEFT", "CONTROL_TOP", "CONTROL_RIGHT", "CONTROL_BOTTOM"]:
		control_position_picker.add_item(tr(key))
	control_position_picker.select(["left", "top", "right", "bottom"].find(control_position))
	control_position_picker.item_selected.connect(func(index: int) -> void:
		control_position = ["left", "top", "right", "bottom"][index]
		responsive()
		if persist_preferences and not host.save_display_choice("control_position", control_position): set_status("STORAGE_SESSION"))
	control_position_picker.tooltip_text = tr("CONTROL_LAYOUT_HELP")
	placement.field(tr("CONTROL_POSITION")).add_child(control_position_picker)
	handedness_picker = CaptionOption.new()
	handedness_picker.custom_minimum_size.y = 56
	handedness_picker.fit_to_longest_item = false
	for key: String in ["HANDED_LEFT", "HANDED_RIGHT"]: handedness_picker.add_item(tr(key))
	handedness_picker.select(0 if handedness == "left" else 1)
	handedness_picker.item_selected.connect(func(index: int) -> void:
		handedness = ["left", "right"][index]
		responsive()
		if persist_preferences and not host.save_display_choice("handedness", handedness): set_status("STORAGE_SESSION"))
	handedness_picker.tooltip_text = tr("CONTROL_LAYOUT_HELP")
	placement.field(tr("HANDEDNESS")).add_child(handedness_picker)
	control_layout_note = label("INTERFACE_EDGE_AUTO", 16)
	placement.add_child(control_layout_note)
	var motion: VBoxContainer = section("DISPLAY_MOTION")
	motion_check = check("REDUCED_MOTION", false)
	motion_check.tooltip_text = tr("MOTION_HELP")
	motion_check.toggled.connect(func(value: bool) -> void:
		motion_mode = "reduced" if value else "full"
		apply_motion()
		if persist_preferences and not host.save_display_choice("motion", motion_mode): set_status("STORAGE_SESSION"))
	motion.add_child(motion_check)
	motion_note = label("MOTION_SYSTEM", 18)
	motion.add_child(motion_note)
	motion.add_child(button("MOTION_FOLLOW", func() -> void:
		motion_mode = "system"
		apply_motion()
		if persist_preferences and not host.save_display_choice("motion", motion_mode): set_status("STORAGE_SESSION")))
	if host.trace_enabled():
		display.add_child(button("PSEUDO", func() -> void:
			TranslationServer.pseudolocalization_enabled = not TranslationServer.pseudolocalization_enabled
			get_tree().reload_current_scene()))

func volume_control(parent: Node, key: String, initial: float, instrument: bool) -> HSlider:
	var caption: Label = label(key)
	caption.text = tr(key) % roundi(initial)
	parent.add_child(caption)
	var slider: HSlider = CaptionSlider.new()
	slider.theme_type_variation = "VolumeSlider"
	slider.scrollable = false
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slider.min_value = 0
	slider.max_value = 100
	slider.step = 1
	slider.value = initial
	slider.custom_minimum_size = Vector2(100, 48)
	slider.tooltip_text = tr(key) % roundi(initial)
	slider.value_changed.connect(func(value: float) -> void:
		caption.text = tr(key) % roundi(value)
		slider.tooltip_text = caption.text
		audio.set_level(instrument, value / 100.0)
		save_preferences())
	parent.add_child(slider)
	return slider

func build_tv_menu() -> void:
	var content: VBoxContainer = section("TV_VIEW")
	theater_toggle = button("TV_ENTER", enter_tv)
	content.add_child(theater_toggle)
	build_tv_zoom(content)
	theater_keep_check = check("THEATER_KEEP_CONTROLS", theater_keep_controls)
	theater_keep_check.tooltip_text = tr("THEATER_CONTROLS_HELP")
	theater_keep_check.toggled.connect(set_theater_controls)
	content.add_child(theater_keep_check)
	menu_link(content, "THEATER_HELP")
	var help: VBoxContainer = section("THEATER_HELP")
	help.add_child(label("TV_SETUP", 18))
	help.add_child(button("TV_APPLE_HELP", func() -> void: host.open_url("https://support.apple.com/102661")))
	help.add_child(button("TV_ANDROID_HELP", func() -> void: host.open_url("https://support.google.com/googlehome/answer/7169790")))
	help.add_child(label("TV_TIMING", 18))

func enter_tv() -> void:
	if song == null or importer != null: return
	if menu_overlay.visible: close_menu()
	leave_capture()
	if tv_active:
		tv_active = false
		score_frame.dense = false
		score.set_view(tv_reading.mode, tv_reading.notation)
		score.follow_pages = tv_reading.follow
		score.page_index = mini(tv_reading.page, score.pages() - 1)
		view_picker.select(tv_reading.picker)
	else:
		tv_reading = {"mode": score.mode, "notation": score.notation, "follow": score.follow_pages, "page": score.page_index, "picker": view_picker.selected}
		tv_active = true
		score_frame.dense = true
		score.set_view("pages", score.notation)
		score.follow_pages = true
		score.page_to_playback()
		view_picker.select(2)
	apply_music_layout()
	score_frame.arrange()
	update_tv_playback()
	var focus: Control = tv_button if tv_button.is_visible_in_tree() else play_button
	if tv_tucked: focus = tv_edge_pause
	focus.grab_focus()

func toggle_fullscreen() -> void:
	host.set_fullscreen(not host.is_fullscreen())

func update_fullscreen() -> void:
	var key: String = "EXIT_FULLSCREEN" if host.is_fullscreen() else "FULLSCREEN"
	fullscreen_button.text = tr(key) if size.x >= 1100 and not controls_on_side else ""
	fullscreen_button.icon = UIIcons.get_icon(key)
	fullscreen_button.tooltip_text = tr(key)
	options_menu.update_fullscreen(key)
	if tv_edge_fullscreen != null:
		tv_edge_fullscreen.icon = UIIcons.get_icon(key)
		tv_edge_fullscreen.tooltip_text = tr(key)
	responsive()
	report_state()

func build_capture_menu() -> void:
	var content: VBoxContainer = section("CAPTURE")
	var start: Button = button("CAPTURE_ENTER", enter_capture)
	start.tooltip_text = tr("CAPTURE_HELP")
	content.add_child(start)
	var fields: MenuGrid = menu_fields(content)
	var definitions: Dictionary = {
		"capture_notation": [["both", "tab", "staff"], ["NOTATION_BOTH", "NOTATION_TAB", "NOTATION_STAFF"]],
		"capture_background": [["transparent", "green", "solid"], ["CAPTURE_TRANSPARENT", "CAPTURE_GREEN", "CAPTURE_SOLID"]],
		"capture_zoom": [["100", "125", "150", "200"], ["100%", "125%", "150%", "200%"]],
		"capture_position": [["bottom", "center", "top"], ["CAPTURE_BOTTOM", "CAPTURE_CENTER", "CAPTURE_TOP"]],
		"capture_title": [["off", "on"], ["CAPTURE_TITLE_OFF", "CAPTURE_TITLE_ON"]]
	}
	for key: String in definitions:
		var field: VBoxContainer = menu_field(fields, key.to_upper())
		var picker: OptionButton = CaptionOption.new()
		picker.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		picker.fit_to_longest_item = false
		picker.custom_minimum_size.y = 56
		var values: Array[String] = []
		values.assign(definitions[key][0])
		for index: int in range(values.size()):
			picker.add_item(tr("SCALE_VALUE") % int(values[index]) if key == "capture_zoom" else tr(definitions[key][1][index]))
			picker.set_item_metadata(index, values[index])
		var selected: String = host.load_display_choice(key, values, str(values[0])) if persist_preferences else str(values[0])
		if key == "capture_background" and host.web == null:
			picker.set_item_disabled(0, true)
			if selected == "transparent": selected = "green"
		picker.select(values.find(selected))
		picker.item_selected.connect(func(index: int) -> void:
			if persist_preferences and not host.save_display_choice(key, str(values[index])): set_status("STORAGE_SESSION"))
		capture_choices[key] = picker
		field.add_child(picker)
	var help: VBoxContainer = section("CAPTURE_HELP_PAGE")
	for key: String in ["CAPTURE_HELP", "CAPTURE_SETUP"]:
		help.add_child(label(key, 18))
	menu_link(content, "CAPTURE_HELP_PAGE")

func build_capture_toolbar() -> void:
	capture_toolbar = PanelContainer.new()
	capture_toolbar.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 8))
	capture_view.add_child(capture_toolbar)
	capture_actions = flow(capture_toolbar)
	capture_back = button("CAPTURE_BACK", leave_capture)
	capture_actions.add_child(capture_back)
	capture_play = button("PLAY", toggle_play)
	capture_actions.add_child(capture_play)
	capture_settings = button("SETTINGS", func() -> void: toggle_drawer("CAPTURE"))
	capture_actions.add_child(capture_settings)
	capture_clean = button("CAPTURE_CLEAN", func() -> void: set_capture_controls(false))
	capture_actions.add_child(capture_clean)
	for item: Button in [capture_back, capture_play, capture_settings, capture_clean]:
		item.autowrap_mode = TextServer.AUTOWRAP_OFF
		item.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	capture_view.resized.connect(fit_capture_toolbar)
	capture_actions.minimum_size_changed.connect(func() -> void: fit_capture_toolbar.call_deferred())

func fit_capture_toolbar() -> void:
	if capture_toolbar == null: return
	var labels: bool = size.x >= 900 and theme.default_font_size < 30
	for item: Button in [capture_back, capture_settings, capture_clean]:
		var key: String = "CAPTURE_BACK" if item == capture_back else ("SETTINGS" if item == capture_settings else "CAPTURE_CLEAN")
		item.text = tr(key) if labels else ""
		item.custom_minimum_size = Vector2(56, 48)
	update_capture_play()
	capture_toolbar.position = Vector2(8, 8)
	capture_toolbar.size = Vector2(maxf(1, size.x - 16), 0)
	capture_view.controls_inset = capture_toolbar.get_combined_minimum_size().y + 16 if capture_toolbar.visible else 0
	capture_view.arrange()

func update_capture_play() -> void:
	if capture_play == null: return
	var key: String = "PAUSE" if audio.playing_practice else ("REPLAY" if state == "STATE_COMPLETE" else "PLAY")
	capture_play.text = tr(key) if size.x >= 900 and theme.default_font_size < 30 else ""
	capture_play.icon = UIIcons.get_icon(key)
	capture_play.tooltip_text = tr("TIP_" + key)

func set_capture_controls(shown: bool) -> void:
	capture_toolbar.visible = shown
	fit_capture_toolbar()
	# Rebuild static ink when removing the sibling toolbar; native render checks
	# cover the previously blank clean frame as well as the preview.
	capture_view.score.invalidate()
	if shown: capture_play.grab_focus()
	else:
		var focus: Control = get_viewport().gui_get_focus_owner()
		if focus != null: focus.release_focus()

func capture_choice(key: String) -> String:
	var picker: OptionButton = capture_choices[key]
	return str(picker.get_selected_metadata())

func enter_capture() -> void:
	if song == null or importer != null: return
	leave_capture()
	if menu_overlay.visible: close_menu()
	release_playing_inputs()
	var focus: Control = get_viewport().gui_get_focus_owner()
	if focus != null: focus.release_focus()
	capture_view.symbols = capture_choice("capture_notation")
	capture_view.background = capture_choice("capture_background")
	capture_view.show_title = capture_choice("capture_title") == "on"
	capture_view.zoom = float(capture_choice("capture_zoom")) / 100
	capture_view.placement = capture_choice("capture_position")
	capture_view.configure(score, title, dark_mode, appearance_mode == "midnight")
	capture_active = true
	root_box.hide()
	tv_controls_layer.hide()
	tv_edge.hide()
	capture_view.show()
	set_capture_controls(true)
	apply_capture_background()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func leave_capture() -> void:
	if not capture_active: return
	capture_active = false
	capture_view.hide()
	root_box.show()
	tv_controls_layer.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	apply_capture_background()
	responsive()
	var focus: Control = tv_edge_pause if tv_tucked else menu_button
	focus.grab_focus()

func apply_capture_background() -> void:
	var mode: String = capture_view.background if capture_active else "solid"
	host.apply_capture_background(mode, Color("00ff00") if mode == "green" else UIAppearance.color("background", dark_mode, appearance_mode == "midnight"))

func go_back() -> void:
	if drawer_history.is_empty():
		toggle_drawer("MENU", false)
		return
	var destination: Dictionary = drawer_history.pop_back()
	if str(destination.key).is_empty():
		close_menu()
		return
	toggle_drawer(destination.key, false)
	# Restore typing immediately. Waiting for layout here loses keys entered
	# soon after Back, and could steal focus after the user has already Tabbed.
	var focus: Control = destination.focus.get_ref() if destination.focus != null else null
	if is_instance_valid(focus) and focus.is_visible_in_tree(): focus.grab_focus()
	restore_drawer.call_deferred(drawer_navigation, destination)

func restore_drawer(navigation: int, destination: Dictionary) -> void:
	for _frame: int in range(4): await get_tree().process_frame
	if navigation != drawer_navigation or not menu_overlay.visible: return
	menu_scroll.scroll_vertical = destination.scroll

func toggle_drawer(key: String, remember: bool = true) -> void:
	if key != "SONG_MENU": stop_song_preview()
	if audio_commands != null and key != "AUDIO_COMMANDS": audio_commands.cancel()
	if menu_overlay.visible and opened_drawer == key: return
	if tv_tucked: reveal_tv_controls()
	if remember and menu_overlay.visible:
		var focus: Control = get_viewport().gui_get_focus_owner()
		drawer_history.append({"key": opened_drawer, "scroll": menu_scroll.scroll_vertical, "focus": weakref(focus) if focus != null else null})
	drawer_navigation += 1
	leave_capture()
	score_frame.cancel_pointers()
	main_speed.cancel_pointer()
	panel_speed.cancel_pointer()
	if key in ["WELCOME", "TUNER"]: pause()
	release_playing_inputs()
	if not menu_overlay.visible: previous_focus = get_viewport().gui_get_focus_owner()
	menu_back.visible = key not in ["MENU", "SETTINGS"] or not drawer_history.is_empty()
	if printer != null and key != "PRINT": printer.cancelled = true
	opened_drawer = key
	menu_overlay.show()
	drawer.show()
	for name_key: String in drawers: drawers[name_key].visible = drawers[name_key] == drawers[key]
	if key == "WELCOME": update_welcome()
	if key == "LOOP_TOOL" and song != null:
		repeat_target = practice_measure()
		repeat_current_button.text = tr("REPEAT_MEASURE_NUMBER") % repeat_target
	drawer_title.text = tr(str(BUILT_IN_LIBRARY[song_details.song_index].title_key)) if key == "SONG_DETAILS" else tr(key)
	menu_scroll.scroll_vertical = 0
	responsive()
	menu_close.grab_focus()
	if key == "WELCOME": welcome_half_speed.grab_focus()
	if key == "LOOP_TOOL": repeat_current_button.grab_focus()
	reset_menu_scroll.call_deferred(key)
	if key == "PRINT" and song != null:
		print_first.max_value = song.measures.size()
		print_last.max_value = song.measures.size()
		if print_html.is_empty(): print_last.value = song.measures.size()
	if menu_tween != null: menu_tween.kill()
	drawer.modulate.a = 1
	if not reduced_motion:
		var destination: float = drawer.position.x
		drawer.position.x += -24 if handedness == "left" else 24
		drawer.modulate.a = 0.35
		menu_tween = create_tween().set_parallel()
		menu_tween.tween_property(drawer, "position:x", destination, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		menu_tween.tween_property(drawer, "modulate:a", 1.0, 0.18)

func fit_welcome_height() -> void:
	if opened_drawer != "WELCOME": return
	var window_height: float = PracticeLayout.welcome_bounds(size).y
	var chrome_height: float = drawer_column.get_combined_minimum_size().y + drawer.get_theme_stylebox("panel").get_minimum_size().y
	var content_height: float = drawer_body.get_combined_minimum_size().y
	drawer.size.y = minf(window_height, ceilf(chrome_height + content_height))
	drawer.position.y = roundf((size.y - drawer.size.y) / 2)

func reset_menu_scroll(key: String) -> void:
	var navigation: int = drawer_navigation
	# Initial focus can scroll before wrapped text has its final height.
	for _frame: int in range(3): await get_tree().process_frame
	if opened_drawer == key and navigation == drawer_navigation:
		# The first narrow startup layout settles after its wrapped cards appear.
		if key == "WELCOME": responsive()
		menu_scroll.scroll_vertical = 0

func close_menu() -> void:
	options_menu.reset_search()
	stop_song_preview()
	if audio_commands != null: audio_commands.cancel()
	drawer_history.clear()
	drawer_navigation += 1
	score_frame.cancel_pointers()
	main_speed.cancel_pointer()
	panel_speed.cancel_pointer()
	if printer != null: printer.cancelled = true
	if menu_tween != null: menu_tween.kill()
	drawer.modulate.a = 1
	opened_drawer = ""
	drawer.hide()
	menu_overlay.hide()
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree(): previous_focus.grab_focus()
	else: menu_button.grab_focus()

# The pinned shelf scrolls inside the practice page and follows its own focus.
# Godot rejects an outer scroller revealing a control the inner one still clips,
# so the page reveals the shelf's viewport instead of that control.
func reveal_practice_focus(control: Control) -> void:
	if not scroll.is_ancestor_of(control): return
	var target: Control = song_shelf.scroller if song_shelf.scroller.is_ancestor_of(control) else control
	scroll.ensure_control_visible(target)

func _input(event: InputEvent) -> void:
	HoverHelp.observe(event)
	if picker_overlay != null and picker_overlay.visible:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
			close_choice_picker()
			get_viewport().set_input_as_handled()
		elif event is InputEventKey and event.pressed and event.keycode == KEY_TAB:
			var choices: Array[Control] = [picker_close]
			for child: Button in picker_choices.get_children():
				if not child.disabled: choices.append(child)
			var focused: Control = get_viewport().gui_get_focus_owner()
			var step: int = -1 if event.shift_pressed else 1
			choices[posmod(choices.find(focused) + step, choices.size())].grab_focus()
			get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and live != null and not menu_overlay.visible and live.piano.handle_key(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE and not event.ctrl_pressed and not event.meta_pressed and not event.alt_pressed and speed_dragging and not menu_overlay.visible:
		# Leave Space available to the normal play/pause shortcut below. Restore
		# the committed speed first, and discard this gesture's later release.
		main_speed.cancel_pointer()
		panel_speed.cancel_pointer()
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and speed_dragging:
		main_speed.cancel_pointer()
		panel_speed.cancel_pointer()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and host.is_fullscreen():
		host.set_fullscreen(false)
		get_viewport().set_input_as_handled()
		return
	if menu_overlay.visible and opened_drawer == "TEMPO" and panel_speed.handle_pointer(event):
		get_viewport().set_input_as_handled()
		return
	if not menu_overlay.visible and not capture_active and not tv_tucked and main_speed.handle_pointer(event):
		get_viewport().set_input_as_handled()
		return
	if capture_active and not capture_toolbar.visible and ((event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or event is InputEventScreenTouch):
		# Consume the whole gesture, including touch's emulated mouse events,
		# before showing controls that might lie under the pointer.
		if not event.pressed: set_capture_controls.call_deferred(true)
		get_viewport().set_input_as_handled()
		return
	if not capture_active and not menu_overlay.visible and (event is InputEventScreenTouch or event is InputEventScreenDrag):
		var touched_score: ScoreView = score if score.touch_origins.has(event.index) else score_frame.pointer_score(event.position)
		if touched_score != null:
			var local_event: InputEvent = event.xformed_by(touched_score.get_global_transform_with_canvas().affine_inverse())
			touched_score.touch_input(local_event)
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo and not event.ctrl_pressed and not event.meta_pressed and not event.alt_pressed:
		var focused: Control = get_viewport().gui_get_focus_owner()
		if event.keycode == KEY_F10 and capture_active:
			set_capture_controls(not capture_toolbar.visible)
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_F10 and tv_active and not capture_active and not menu_overlay.visible and not focused is LineEdit and not focused is TextEdit:
			reveal_tv_controls()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_F9 and not capture_active:
			enter_tv()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_F8 or (event.keycode == KEY_ESCAPE and capture_active):
			if capture_active: leave_capture()
			else: enter_capture()
			get_viewport().set_input_as_handled()
			return
		if event.keycode == KEY_F1:
			if focused != null and not focused.tooltip_text.is_empty(): show_control_help(focused.tooltip_text)
			else: toggle_drawer("HELP")
			get_viewport().set_input_as_handled()
			return
		if not menu_overlay.visible and not focused is LineEdit and not focused is TextEdit:
			if event.keycode == KEY_SPACE:
				toggle_play()
				get_viewport().set_input_as_handled()
				return
			if event.keycode in [KEY_LEFT, KEY_RIGHT] and not focused is Range and song != null and importer == null:
				if score.mode == "pages" and not capture_active: turn_page(-1 if event.keycode == KEY_LEFT else 1)
				else: seek_measure(clampi(score.measure_index + (-1 if event.keycode == KEY_LEFT else 1), 0, song.measures.size() - 1) + 1)
				get_viewport().set_input_as_handled()
				return
	if event is InputEventKey:
		var physical: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if not event.pressed:
			var note: Dictionary = keyboard.release(physical)
			if not note.is_empty():
				live.release(str(note.id))
				get_viewport().set_input_as_handled()
		elif not menu_overlay.visible and importer == null and not event.echo and not event.ctrl_pressed and not event.alt_pressed and not event.meta_pressed:
			var focus: Control = get_viewport().gui_get_focus_owner()
			if not focus is LineEdit and not focus is TextEdit:
				if physical in [KEY_MINUS, KEY_EQUAL] or (keyboard.layout == "home" and physical in [KEY_Z, KEY_X]):
					octave_picker.value = clampi(keyboard.octave + (-1 if physical in [KEY_MINUS, KEY_Z] else 1), 2, 5)
					get_viewport().set_input_as_handled()
				else:
					var note: Dictionary = keyboard.press(physical)
					if not note.is_empty():
						live.press(str(note.id), int(note.pitch), int(note.velocity))
						get_viewport().set_input_as_handled()
	if not menu_overlay.visible or not event is InputEventKey or not event.pressed: return
	if event.keycode == KEY_ESCAPE:
		close_menu()
		get_viewport().set_input_as_handled()
	elif event.keycode == KEY_TAB:
		var controls: Array[Control] = []
		menu_focusable(drawer, controls)
		if not controls.is_empty():
			var index: int = controls.find(get_viewport().gui_get_focus_owner())
			controls[posmod(index + (-1 if event.shift_pressed else 1), controls.size())].grab_focus()
			get_viewport().set_input_as_handled()

func menu_focusable(node: Node, controls: Array[Control]) -> void:
	if node is BaseButton and node.disabled: return
	if node is Control and node.is_visible_in_tree() and node.focus_mode == Control.FOCUS_ALL:
		controls.append(node)
	for child: Node in node.get_children(): menu_focusable(child, controls)

func change_view() -> void:
	var choice: int = view_picker.selected
	if tv_active:
		enter_tv()
	if choice == 0 and int(music_layout.lines) > 1: change_music_layout("lines", 1)
	# Updating the line profile also selects pages; preserve the requested view.
	view_picker.select(choice)
	OptionMenuFit.set_disabled(notation_picker, true)
	score.follow_pages = view_picker.selected == 2
	score.set_view("scroll" if view_picker.selected == 0 else "pages", ["both", "tab", "staff"][notation_picker.selected])
	if score.follow_pages: score.page_to_playback()
	score_frame.update_overview()
	update_page_controls()
	scroll.scroll_vertical = 0
	sync_music_layout_choices()
	reading_view = ["scroll", "pages", "follow"][choice]
	save_preferences()

func build_music_layout_controls(parent: Control, quick: bool) -> void:
	for key: String in MUSIC_LAYOUT_VALUES:
		var picker: OptionButton = CaptionOption.new()
		picker.custom_minimum_size = Vector2(220 if quick else 0, 48 if not quick else 56)
		picker.fit_to_longest_item = false
		picker.tooltip_text = tr("MUSIC_" + key.to_upper() + "_HELP")
		if key == "lines":
			if quick: picker.add_icon_item(UIIcons.get_icon("VIEW_SCROLL"), tr("VIEW_SCROLL"))
			else: picker.add_item(tr("SCORE_MODE_SCROLL"))
		for value: int in MUSIC_LAYOUT_VALUES[key]:
			if quick:
				var caption: String = tr("MUSIC_PAGE_LINE") if key == "lines" and value == 1 else tr("MUSIC_PAGE_LINES" if key == "lines" else "MUSIC_" + key.to_upper() + "_SHORT") % value
				picker.add_icon_item(UIIcons.get_icon("MUSIC_" + key.to_upper()), caption)
			elif key == "lines":
				picker.add_item(tr("SCORE_ONE_LINE") if value == 1 else tr("SCORE_LINE_COUNT") % value)
			else:
				picker.add_item(tr("SCALE_VALUE") % value)
		picker.item_selected.connect(func(index: int) -> void:
			if key == "lines" and index == 0:
				view_picker.select(0)
				change_view()
				apply_music_layout()
			else: change_music_layout(key, int(MUSIC_LAYOUT_VALUES[key][index - (1 if key == "lines" else 0)])))
		if quick: parent.add_child(picker)
		else: menu_field(parent, "MUSIC_FIELD_" + key.to_upper()).add_child(picker)
		if not music_layout_controls.has(key): music_layout_controls[key] = []
		music_layout_controls[key].append(picker)
		if quick: quick_music_layout.append(picker)

func change_music_layout(key: String, value: int) -> void:
	if not MUSIC_LAYOUT_VALUES.has(key) or value not in MUSIC_LAYOUT_VALUES[key]: return
	var profile: Dictionary = tv_music_layout if tv_active else music_layout
	profile[key] = value
	if key == "lines":
		score.set_view("pages", score.notation)
		score.follow_pages = true
		view_picker.select(2)
	apply_music_layout()
	if persist_preferences and not host.save_display_choice(("tv_music_" if tv_active else "music_") + key, str(value)): set_status("STORAGE_SESSION")
	if key == "lines" and not tv_active:
		reading_view = "follow"
		save_preferences()

func apply_music_layout() -> void:
	var profile: Dictionary = tv_music_layout if tv_active else music_layout
	if score_frame != null:
		score_frame.zoom = tv_zoom
		score_frame.music_lines = int(profile.lines)
		score_frame.note_spacing = float(profile.spacing) / 100.0
		score_frame.staff_height = float(profile.staff) / 100.0
		if score_frame.music_lines > 1 and score.mode == "scroll":
			score.set_view("pages", score.notation)
			score.follow_pages = true
			view_picker.select(2)
	sync_music_layout_choices()
	responsive()

func sync_music_layout_choices() -> void:
	var profile: Dictionary = tv_music_layout if tv_active else music_layout
	for key: String in music_layout_controls:
		for picker: OptionButton in music_layout_controls[key]:
			var choice: int = MUSIC_LAYOUT_VALUES[key].find(profile[key])
			if key == "lines": choice = 0 if score.mode == "scroll" else choice + 1
			picker.select(choice)

func rebuild_notation_rows_editor() -> void:
	if notation_rows_box == null: return
	for child: Node in notation_rows_box.get_children():
		notation_rows_box.remove_child(child)
		child.queue_free()
	for index: int in range(notation_rows.size()):
		var row: VBoxContainer = VBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		notation_rows_box.add_child(row)
		var header: HFlowContainer = HFlowContainer.new()
		header.add_theme_constant_override("h_separation", 8)
		header.add_theme_constant_override("v_separation", 8)
		row.add_child(header)
		var order: Label = label("NOTATION_ROW_NUMBER", 18)
		order.text = tr("NOTATION_ROW_NUMBER") % (index + 1)
		order.custom_minimum_size.x = 72
		order.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		header.add_child(order)
		var type: OptionButton = CaptionOption.new()
		type.custom_minimum_size = Vector2(150, 56)
		type.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		type.fit_to_longest_item = false
		for key: String in ["NOTATION_STAFF_ROW", "NOTATION_TAB_ROW", "NOTATION_PIANO_ROW", "NOTATION_TREBLE_ROW", "NOTATION_BASS_ROW", "NOTATION_MINI_TREBLE_ROW", "NOTATION_MINI_BASS_ROW", "NOTATION_BASS_TAB_ROW"]: type.add_item(tr(key))
		type.select(NotationRows.TYPES.find(str(notation_rows[index].type)))
		type.tooltip_text = tr("NOTATION_ROW_TYPE")
		type.item_selected.connect(func(selected: int) -> void:
			var new_type: String = NotationRows.TYPES[selected]
			notation_rows[index].type = new_type
			switch_tab_rows(new_type)
			apply_notation_rows()
			if NotationRows.is_tab(new_type): rebuild_notation_rows_editor())
		header.add_child(type)
		var order_actions: MenuGrid = menu_fields(row, 3.5)
		order_actions.max_columns = 3
		var up: Button = button("MOVE_ROW_UP", func() -> void: move_notation_row(index, -1))
		var down: Button = button("MOVE_ROW_DOWN", func() -> void: move_notation_row(index, 1))
		up.text = tr("ROW_UP")
		down.text = tr("ROW_DOWN")
		up.disabled = index == 0
		down.disabled = index == notation_rows.size() - 1
		var remove: Button = button("REMOVE_NOTATION_ROW", func() -> void: remove_notation_row(index))
		remove.text = tr("REMOVE")
		remove.disabled = notation_rows.size() == 1
		for action: Button in [up, down, remove]:
			action.custom_minimum_size.y = 48
			action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			order_actions.add_child(action)
		var height: SpinBox = SpinBox.new()
		height.min_value = NotationRows.MIN_HEIGHT
		height.max_value = NotationRows.MAX_HEIGHT
		height.step = 8
		height.value = int(notation_rows[index].height)
		height.suffix = tr("PIXELS_SHORT")
		height.tooltip_text = tr("NOTATION_ROW_HEIGHT")
		height.value_changed.connect(func(value: float) -> void: update_notation_height(index, int(value)))
		number_field(row, height, "NOTATION_ROW_HEIGHT")

func switch_tab_rows(type: String) -> void:
	if not NotationRows.is_tab(type): return
	for row: Dictionary in notation_rows:
		if NotationRows.is_tab(str(row.type)): row.type = type

func add_notation_row(type: String) -> void:
	if notation_rows.size() >= NotationRows.MAX_ROWS: return
	notation_rows.append({"type": type, "height": 112 if type.begins_with("mini_") else (160 if type == "piano" else (144 if type == "staff" else 176))})
	switch_tab_rows(type)
	apply_notation_rows()
	rebuild_notation_rows_editor()

func remove_notation_row(index: int) -> void:
	if notation_rows.size() <= 1 or index < 0 or index >= notation_rows.size(): return
	notation_rows.remove_at(index)
	apply_notation_rows()
	rebuild_notation_rows_editor()

func move_notation_row(index: int, direction: int) -> void:
	var destination: int = index + direction
	if index < 0 or destination < 0 or index >= notation_rows.size() or destination >= notation_rows.size(): return
	var moved: Dictionary = notation_rows[index]
	notation_rows[index] = notation_rows[destination]
	notation_rows[destination] = moved
	apply_notation_rows()
	rebuild_notation_rows_editor()

func update_notation_height(index: int, height: int) -> void:
	if index < 0 or index >= notation_rows.size(): return
	notation_rows[index].height = clampi(height, NotationRows.MIN_HEIGHT, NotationRows.MAX_HEIGHT)
	apply_notation_rows()

func restore_notation_rows() -> void:
	notation_rows = NotationRows.defaults()
	notation_picker.select(0)
	apply_notation_rows()
	rebuild_notation_rows_editor()

func apply_notation_rows(refresh_projection: bool = true) -> void:
	notation_rows = NotationRows.clean(notation_rows)
	sync_preset_marker()
	if score != null:
		score.set_notation_rows(notation_rows)
		if refresh_projection and song != null and projection.bass != NotationRows.has_bass_tab(notation_rows):
			update_arrangement()
			update_position()
		update_main_scroll.call_deferred()
	if persist_preferences and not host.save_notation_rows(notation_rows):
		if notation_rows_notice != null:
			notation_rows_notice.text = tr("NOTATION_ROWS_SESSION")
			notation_rows_notice.show()
	elif notation_rows_notice != null:
		notation_rows_notice.hide()

func turn_page(direction: int) -> void:
	var previous_page: int = score.page_index
	score.turn_page(direction)
	view_picker.select(1)
	if score.page_index != previous_page: animate_page()
	score_frame.update_overview()
	update_page_controls()
	scroll.scroll_vertical = 0

func toggle_page_follow() -> void:
	score.follow_pages = not score.follow_pages
	view_picker.select(2 if score.follow_pages else 1)
	if score.follow_pages: score.page_to_playback()
	score_frame.update_overview()
	update_page_controls()
	if not tv_active:
		reading_view = "follow" if score.follow_pages else "pages"
		save_preferences()

func update_page_controls() -> void:
	if page_navigation == null: return
	page_navigation.visible = score.mode == "pages" and not tv_active
	page_label.visible = score.mode == "pages" and not tv_active
	# On very short portrait windows the synchronized score carries the same
	# current-note information; dropping this duplicate row keeps practice fixed.
	var cue_min_height: float = 700 if size.x < 600 else 620
	cue.get_parent().visible = (presentation.show_cue or tv_active) and (score.mode == "scroll" or tv_active) and not landscape and size.y >= cue_min_height and not fit_hide_cue
	seek_navigation.visible = not fit_hide_seek and (not tv_active or not landscape)
	var small_navigation: bool = compact or controls_on_side or size.x < 900
	page_label.text = tr("PAGE_NUMBER_COMPACT" if small_navigation else "PAGE_NUMBER") % [score.page_index + 1, score.pages()]
	for item: Button in [page_previous, page_next]:
		item.text = "" if small_navigation else tr("PAGE_PREVIOUS" if item == page_previous else "PAGE_NEXT")
		item.custom_minimum_size.x = 56 if small_navigation else minf(220, size.x * 0.22)
		item.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	page_previous.disabled = score.page_index == 0
	page_next.disabled = score.page_index == score.pages() - 1
	# Follow playback remains available in Score view when vertical space is tight.
	page_follow.custom_minimum_size.x = minf(280, size.x * 0.25)
	page_follow.visible = not small_navigation
	page_follow.set_pressed_no_signal(score.follow_pages)
	page_follow.text = tr("PAGE_FOLLOW_ACTIVE" if score.follow_pages else "PAGE_FOLLOW")

func change_appearance(index: int) -> void:
	appearance_mode = ["system", "light", "dark", "midnight"][index]
	apply_appearance()
	if persist_preferences and not host.save_appearance(appearance_mode): set_status("STORAGE_SESSION")

func change_background_style(index: int) -> void:
	background_style = ThemeBackdrop.STYLES[index]
	backdrop.set_palette(dark_mode, appearance_mode == "midnight", background_style)
	var background: Color = ThemeBackdrop.base_color(background_style, dark_mode, appearance_mode == "midnight")
	RenderingServer.set_default_clear_color(background)
	host.apply_appearance(dark_mode, background)
	if persist_preferences and not host.save_display_choice("background_style", background_style): set_status("STORAGE_SESSION")

func apply_appearance() -> void:
	dark_mode = appearance_mode in ["dark", "midnight"] or (appearance_mode == "system" and host.system_dark())
	var midnight: bool = appearance_mode == "midnight"
	var font_size: int = theme.default_font_size if theme != null else 20
	theme = UIAppearance.make_theme(dark_mode, font_size, font_style, midnight)
	UIAppearance.apply_roles(self, dark_mode, midnight)
	for glyph: Node in get_tree().get_nodes_in_group("catalog_meta_icon"):
		if glyph is TextureRect: glyph.modulate = UIAppearance.color("ink", dark_mode, midnight)
	for caption: Node in get_tree().get_nodes_in_group("catalog_credit"):
		if caption is Label: caption.add_theme_color_override("font_color", UIAppearance.color("muted", dark_mode, midnight))
	for heading: Node in get_tree().get_nodes_in_group("catalog_heading"):
		if heading is Control: heading.add_theme_font_override("font", UIAppearance.ui_font(font_style, true))
	for card: Node in get_tree().get_nodes_in_group("catalog_card"):
		if card is PanelContainer: card.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 8, midnight))
	if catalog_search != null:
		catalog_search.right_icon = UIIcons.get_tinted_icon("SONG_SEARCH", UIAppearance.color("ink", dark_mode, midnight))
		catalog_search.add_theme_color_override("font_placeholder_color", UIAppearance.color("muted", dark_mode, midnight))
	backdrop.set_palette(dark_mode, midnight, background_style)
	brand_label.add_theme_font_override("font", UIAppearance.ui_font(font_style, true))
	song_title.add_theme_font_override("font", UIAppearance.ui_font(font_style, true))
	var background: Color = ThemeBackdrop.base_color(background_style, dark_mode, midnight)
	RenderingServer.set_default_clear_color(background)
	host.apply_appearance(dark_mode, background)
	update_color_legend()
	appearance_picker.select(["system", "light", "dark", "midnight"].find(appearance_mode))
	background_picker.select(ThemeBackdrop.STYLES.find(background_style))
	OptionMenuFit.set_disabled(background_picker, midnight)
	drawer.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 12, midnight, "surface"))
	drawer_title.add_theme_font_override("font", UIAppearance.ui_font(font_style, true))
	picker_panel.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 12, midnight, "surface"))
	paper.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 8, midnight))
	dock_panel.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 12, midnight, "surface"))
	speed_control.add_theme_stylebox_override("panel", UIAppearance.tempo_unit_style(dark_mode, 7, midnight))
	status_toast.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 12, midnight, "surface"))
	if capture_toolbar != null: capture_toolbar.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 8, midnight))
	tv_edge.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 8, midnight))
	if score != null:
		for tile: NotationMeasureStack in score.tiles.values():
			for canvas: MeasureCanvas in tile.canvases: canvas.queue_redraw()
		score.cursor.queue_redraw()
	responsive()
	if capture_active:
		capture_view.configure(score, title, dark_mode, midnight)
		apply_capture_background()

func apply_scale(factor: float) -> void:
	theme.default_font_size = roundi(20 * factor)
	scale_labels(root_box, factor)
	if tv_active:
		scale_labels(header_margin, factor)
		if dock_margin.get_parent() != header: scale_labels(dock_margin, factor)
	scale_labels(menu_overlay, factor)
	scale_picker.select(0 if factor < 1.5 else (1 if factor < 2.0 else 2))
	responsive()
	if opened_drawer == "DISPLAY": reveal_scale_choice.call_deferred()

func set_theater_context_layout(inline: bool) -> void:
	if inline:
		if song_title.get_parent() != theater_context:
			song_title.reparent(theater_context)
			reading_tools.reparent(theater_context)
		song_title.autowrap_mode = TextServer.AUTOWRAP_OFF
		song_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		song_title.tooltip_text = song_title.text
		reading_tools.size_flags_horizontal = Control.SIZE_SHRINK_END
		theater_context.show()
	else:
		if song_title.get_parent() == theater_context:
			song_title.reparent(panel)
			reading_tools.reparent(panel)
			panel.move_child(song_title, theater_context.get_index() + 1)
			panel.move_child(reading_tools, paper.get_index())
		song_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		song_title.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
		reading_tools.size_flags_horizontal = Control.SIZE_FILL
		reading_tools.custom_minimum_size.x = 0
		theater_context.hide()

func fit_theater_context_controls() -> bool:
	if not theater_context.visible: return true
	var width: float = 0
	var visible_count: int = 0
	for item: Control in reading_tools.get_children():
		if not item.visible: continue
		width += item.get_combined_minimum_size().x
		visible_count += 1
	width += maxi(0, visible_count - 1) * reading_tools.get_theme_constant("h_separation")
	# Keep room for a recognizable title even with longer translated controls.
	if width > size.x - 288: return false
	reading_tools.custom_minimum_size.x = width
	return true

func reveal_scale_choice() -> void:
	# Wrapped explanations above the field change height with the font. Keep
	# the selected size in view so the user can immediately adjust it again.
	for _frame: int in range(3): await get_tree().process_frame
	if scale_picker.is_visible_in_tree(): menu_scroll.ensure_control_visible(scale_picker)

func responsive() -> void:
	if speed_dragging:
		main_speed.cancel_pointer()
		panel_speed.cancel_pointer()
	# Reparenting the transport or shortcuts can clear their keyboard focus.
	var focused: Control = get_viewport().gui_get_focus_owner()
	presentation = interface_provider.describe(size, theme.default_font_size, control_position, handedness, tv_active)
	PracticeLayout.fit(self)
	if opened_drawer == "WELCOME": fit_welcome_height.call_deferred()
	if capture_active: fit_capture_toolbar()
	if is_instance_valid(focused) and focused.is_visible_in_tree() and get_viewport().gui_get_focus_owner() == null:
		focused.grab_focus()

func apply_control_layout(position: String) -> void:
	PracticeLayout.arrange_controls(self, position)

func set_child_order(parent: Node, ordered: Array) -> void:
	PracticeLayout.order_children(parent, ordered)

func update_quick_listening() -> void:
	quick_tuner.set_pressed_no_signal(listening.listener.capture.enabled and not listening.listener.paused)
	quick_mute.set_pressed_no_signal(listening.playback_mute.button_pressed)
	var show_tuner: bool = listening.listener.capture.enabled
	var show_mute: bool = show_tuner or listening.playback_mute.button_pressed
	var visibility_changed: bool = quick_tuner.visible != show_tuner or quick_mute.visible != show_mute
	quick_tuner.visible = show_tuner
	quick_mute.visible = show_mute
	style_quick_listening()
	if visibility_changed and quick_tuner.get_parent() != null and is_node_ready():
		responsive()
	elif dock != null:
		PracticeLayout.fit_part_audio_shortcut(self)
		update_play_control()
		update_loop_controls()
		adapt_flow(dock)

func compact_listening_transport() -> bool:
	return presentation.compact_primary or (not controls_on_side and size.x < 480 and size.y < 700 and listening != null and (listening.listener.capture.enabled or listening.playback_mute.button_pressed))

func style_quick_listening() -> void:
	if quick_tuner == null or quick_mute == null: return
	var tuner_key: String = "INPUT_MIC_PAUSE" if quick_tuner.button_pressed else "INPUT_MIC_RESUME"
	quick_tuner.text = "" if presentation.inline_transport or controls_on_side or size.x < 760 else tr(tuner_key)
	quick_tuner.icon = UIIcons.get_icon(tuner_key)
	quick_tuner.tooltip_text = tr(tuner_key)
	quick_tuner.set_meta("hover_caption", tr(tuner_key))
	var mute_key: String = "INPUT_PLAYBACK_UNMUTE" if quick_mute.button_pressed else "INPUT_PLAYBACK_MUTE"
	quick_mute.text = "" if presentation.inline_transport or controls_on_side or size.x < 760 else tr(mute_key)
	quick_mute.icon = UIIcons.get_icon("INPUT_PLAYBACK_MUTE" if quick_mute.button_pressed else "SOUND")
	quick_mute.tooltip_text = tr(mute_key)
	quick_mute.set_meta("hover_caption", tr(mute_key))

func update_main_scroll() -> void:
	await PracticeLayout.fit_score(self)

func layout_signature() -> String:
	return PracticeLayout.signature(self)

func wait_for_layout_stability(max_frames: int = 8) -> void:
	await PracticeLayout.wait_stable(self, max_frames)

func content_height_budget() -> float:
	return PracticeLayout.height_budget(self)

func adapt_flow(node: Node) -> void:
	PracticeLayout.fit_controls(self, node)

func scale_labels(node: Node, factor: float) -> void:
	if node is Control and node.has_meta("base_font_size"):
		node.add_theme_font_size_override("font_size", roundi(int(node.get_meta("base_font_size")) * factor))
	for child: Node in node.get_children(): scale_labels(child, factor)

func cancel_import() -> void:
	importer = null
	update_song_picker()
	cancel_button.hide()
	set_status("CANCELLED")
	set_activity(false)

func base_bpm() -> float:
	if song == null: return 100.0
	return 60.0 / (song.seconds_at(1) * song.division)

func reference_bpm() -> float:
	return bpm_override if bpm_override > 0 else base_bpm()

func playback_speed() -> float:
	return speed * reference_bpm() / base_bpm()

func restore_song_bpm() -> void:
	set_tempo(1.0, 0.0)

func set_metronome(enabled: bool) -> void:
	metro_check.set_pressed_no_signal(enabled)
	audio.set_metronome(enabled)
	update_metronome()
	save_preferences()

func update_metronome() -> void:
	if metro_button == null: return
	metro_button.set_pressed_no_signal(metro_check.button_pressed)
	metro_button.text = tr("CLICK_ON" if metro_check.button_pressed else "CLICK_OFF") if not tv_active and not controls_on_side and size.x >= 760 else ""
	metro_button.tooltip_text = tr("CLICK_HELP")
	metro_button.set_meta("hover_caption", tr("CLICK_ON" if metro_check.button_pressed else "CLICK_OFF"))
	metro_button.icon = UIIcons.get_icon("CLICK_ON" if metro_check.button_pressed else "CLICK_OFF")
	adapt_flow(dock)

# One owner handles the entire gesture. The floating readout never receives input.
func bind_speed_slider(slider: RelativeSpeedSlider) -> void:
	slider.drag_started.connect(func() -> void: speed_dragging = true)
	slider.adjustment_preview.connect(func() -> void:
		speed_readout.add_theme_stylebox_override("panel", UIAppearance.panel_style(dark_mode, 12, appearance_mode == "midnight"))
		speed_readout.display(slider, size))
	slider.value_changed.connect(func(_value: float) -> void:
		if not speed_dragging: set_speed(slider.percentage() / 100))
	slider.drag_ended.connect(func(changed: bool) -> void:
		speed_dragging = false
		speed_readout.hide()
		if changed: set_speed(slider.percentage() / 100)
		else: update_tempo())

func change_speed_range(index: int) -> void:
	speed_range_custom.visible = index == SPEED_RANGE_LIMITS.size()
	apply_speed_range()

func apply_speed_range() -> void:
	main_speed.cancel_pointer()
	panel_speed.cancel_pointer()
	var index: int = speed_range_picker.selected
	var limit: float = speed_range_limit.value if index == SPEED_RANGE_LIMITS.size() else SPEED_RANGE_LIMITS[index]
	for slider: RelativeSpeedSlider in [main_speed, panel_speed]:
		slider.requested_ceiling = limit
		slider.configure_range()
	update_speed_range_caption()

func update_speed_range_caption() -> void:
	if speed_range_caption == null: return
	speed_range_caption.text = tr("SPEED_RANGE_CURRENT") % RelativeSpeedSlider.percentage_text(panel_speed.range_ceiling)

func step_speed(direction: int) -> void:
	set_speed(clampf(snappedf(speed * 100.0 + direction * 5.0, 0.01) / 100.0, RelativeSpeedSlider.MIN_PERCENT / 100, 9.99))

func change_speed(index: int) -> void:
	if index == SPEEDS.size():
		speed_input.get_line_edit().grab_focus()
		speed_input.get_line_edit().select_all()
		return
	set_speed(SPEEDS[index])

func change_bpm(value: float) -> void:
	if updating or not is_finite(value) or value <= 0: return
	set_tempo(1.0, clampf(value, bpm_input.min_value, bpm_input.max_value))

func set_speed(value: float) -> void:
	set_tempo(value, bpm_override)

func set_tempo(value: float, override_bpm: float) -> void:
	if not is_finite(value): return
	var next_speed: float = clampf(value, RelativeSpeedSlider.MIN_PERCENT / 100, 9.99)
	if is_equal_approx(next_speed, speed) and override_bpm == bpm_override: return
	main_speed.cancel_pointer()
	panel_speed.cancel_pointer()
	var was_playing: bool = audio.playing_practice
	pause()
	speed = next_speed
	bpm_override = override_bpm
	update_tempo()
	if was_playing: start(paused_in_count)

func update_speed_caption(percent: float) -> void:
	var caption: String = RelativeSpeedSlider.speed_caption(percent)
	if tempo_button.text == caption: return
	tempo_button.text = caption
	if (controls_on_side or tight_controls) and not speed_dragging: responsive()

func update_tempo() -> void:
	updating = true
	# Wider bounds support unusual source tempi without silently clamping presets.
	bpm_input.min_value = minf(10, base_bpm())
	bpm_input.max_value = maxf(400, base_bpm())
	bpm_input.set_value_no_signal(reference_bpm())
	source_bpm_button.disabled = bpm_override <= 0
	source_bpm_button.text = tr("BPM_USE_SONG") % base_bpm()
	source_bpm_button.tooltip_text = source_bpm_button.text
	source_bpm_button.set_meta("hover_caption", source_bpm_button.text)
	updating = false
	var percent_text: String = RelativeSpeedSlider.percentage_text(speed * 100)
	tempo_caption.text = RelativeSpeedSlider.speed_caption(speed * 100, true)
	tempo_caption.tooltip_text = tr("TEMPO_CURRENT") % [reference_bpm() * speed, reference_bpm(), percent_text]
	update_speed_caption(speed * 100)
	main_speed.set_percentage(speed * 100)
	panel_speed.set_percentage(speed * 100)
	main_speed.configure_range()
	panel_speed.configure_range()
	update_speed_range_caption()
	speed_input.set_value_no_signal(speed * 100)
	main_speed.tooltip_text = tr("SPEED_MARKERS_HELP")
	main_speed.set_meta("hover_caption", main_speed.tooltip_text)
	var preset: int = -1
	for index: int in range(SPEEDS.size()):
		if is_equal_approx(speed, SPEEDS[index]): preset = index
	speed_picker.select(SPEEDS.size() if preset < 0 else preset)
	slower_button.disabled = speed <= RelativeSpeedSlider.MIN_PERCENT / 100
	faster_button.disabled = speed >= 9.99
	original_button.disabled = is_equal_approx(speed, 1.0)
	tempo_button.tooltip_text = main_speed.tooltip_text
	adapt_flow(dock)

func set_activity(active: bool) -> void:
	set_process(active)
	host.configure_activity(active)

func load_demo(index: int) -> void:
	host.cancel_pick()
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes("res://content/fixtures/%s.mid" % fixtures[index])
	begin_song_import(tr("DEMO_%d" % index), bytes, index)

func load_library_item(index: int) -> void:
	if index < 0 or index >= BUILT_IN_LIBRARY.size(): return
	host.cancel_pick()
	var item: Dictionary = BUILT_IN_LIBRARY[index]
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes("res://content/library/%s.mid" % item.file)
	begin_song_import(tr(String(item.title_key)), bytes, -1, index)

func toggle_song_preview(index: int) -> void:
	if index < 0 or index >= BUILT_IN_LIBRARY.size(): return
	if importer != null:
		set_status("IMPORTING")
		return
	if preview_index == index:
		stop_song_preview()
		return
	stop_song_preview()
	pause()
	preview_index = index
	var item: Dictionary = BUILT_IN_LIBRARY[index]
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes("res://content/library/%s.mid" % item.file)
	preview_importer = MidiImport.new(bytes)
	preview_status.text = tr("SONG_PREVIEW_LOADING") % tr(str(item.title_key))
	preview_status.show()
	update_song_button(index)
	set_activity(true)

func stop_song_preview() -> void:
	if preview_index < 0 and preview_importer == null and (preview_audio == null or not preview_audio.playing_practice):
		if preview_status != null: preview_status.hide()
		return
	var previous: int = preview_index
	preview_index = -1
	preview_importer = null
	preview_document = null
	if preview_audio != null: preview_audio.stop_practice()
	if preview_status != null: preview_status.hide()
	if previous >= 0: update_song_button(previous)
	if audio != null and not audio.playing_practice and importer == null: set_activity(false)

func finish_song_preview_import() -> void:
	if preview_importer == null or preview_index < 0: return
	if not preview_importer.error.is_empty():
		preview_status.text = tr("SONG_PREVIEW_FAILED")
		preview_status.show()
		var failed: int = preview_index
		preview_index = -1
		preview_importer = null
		update_song_button(failed)
		set_activity(false)
		return
	preview_document = preview_importer.document
	preview_importer = null
	var first_tick: float = float(preview_document.measures.back().end)
	for note: Dictionary in preview_document.notes:
		if int(note.channel) != 9: first_tick = minf(first_tick, float(note.start))
	var last_tick: float = float(preview_document.measures.back().end)
	if first_tick >= last_tick:
		preview_status.text = tr("SONG_PREVIEW_FAILED")
		preview_status.show()
		var failed: int = preview_index
		preview_index = -1
		preview_document = null
		update_song_button(failed)
		set_activity(false)
		return
	var end_tick: float = minf(last_tick, preview_document.tick_at(preview_document.seconds_at(first_tick) + 12.0))
	preview_audio.set_instrument(audio.synth.instrument)
	preview_audio.set_level(true, audio.instrument_level)
	preview_audio.set_effects(audio.effects.reverb_enabled, audio.effects.reverb_amount, audio.effects.chorus_enabled)
	preview_audio.transport.configure(preview_document, first_tick, end_tick, 1.0, false, false, false, [], -1.0, 1)
	preview_audio.begin()
	preview_status.text = tr("SONG_PREVIEW_PLAYING") % tr(str(BUILT_IN_LIBRARY[preview_index].title_key))
	preview_status.show()
	update_song_button(preview_index)

func open_midi() -> void:
	stop_song_preview()
	cancel_seek_drag()
	pause()
	if importer != null: cancel_import()
	host.pick()

func update_song_picker() -> void:
	if active_demo >= 0:
		demo_picker.select(active_demo)
	else:
		demo_picker.select(-1)
		demo_picker.text = tr("CHOOSE_EXERCISE")
	for index: int in library_song_buttons: update_song_button(index)
	if song_shelf != null: song_shelf.update_current()
	update_learning_controls()

func _file_picked(name_value: String, bytes: PackedByteArray, error: String) -> void:
	if not error.is_empty():
		set_status(error)
		if drawer.visible: close_menu()
		return
	begin_song_import(name_value, bytes)

func begin_song_import(name_value: String, bytes: PackedByteArray, demo: int = -1, library: int = -1) -> void:
	stop_song_preview()
	cancel_seek_drag()
	pause()
	pending_demo = demo
	pending_library = library
	import_name = name_value
	importer = MidiImport.new(bytes)
	set_activity(true)
	cancel_button.show()
	set_status("IMPORTING")

func finish_import() -> void:
	set_activity(false)
	cancel_button.hide()
	if not importer.error.is_empty():
		var import_error: String = importer.error
		importer = null
		update_song_picker()
		if drawer.visible: close_menu()
		set_status(import_error)
		return
	var result: SongDocument = importer.document
	importer = null
	var first: int = -1
	for index: int in range(result.parts.size()):
		if not result.parts[index].percussion:
			first = index
			break
	if first < 0:
		update_song_picker()
		if drawer.visible: close_menu()
		set_status("ERR_EMPTY")
		return
	audio.stop_practice()
	invalidate_print()
	song = result
	title = import_name
	song_title.text = title
	song_title.tooltip_text = title
	library_title.text = tr("SONG_CURRENT_ITEM") % title
	library_title.tooltip_text = title
	active_demo = pending_demo
	active_library = pending_library
	if active_library >= 0: current_learning_id = "song:" + str(BUILT_IN_LIBRARY[active_library].file)
	elif active_demo >= 0: current_learning_id = "exercise:" + fixtures[active_demo] if fixtures[active_demo] != "dense_chord" else ""
	else: current_learning_id = LearningProgress.midi_id(song.source.bytes_copy())
	update_song_picker()
	speed = 1.0
	bpm_override = 0.0
	speed_picker.select(SPEEDS.find(1.0))
	update_tempo()
	muted.clear()
	part_picker.clear()
	for index: int in range(song.parts.size()):
		var info: Dictionary = song.parts[index]
		part_picker.add_item(tr("PART_VALUE") % [index + 1, part_display_name(index), int(info.channel) + 1])
		part_picker.set_item_disabled(index, bool(info.percussion))
	updating = true
	seek.max_value = song.end_tick
	loop_from.max_value = song.measures.size()
	loop_to.max_value = song.measures.size()
	loop_from.value = 1
	loop_to.value = mini(2, song.measures.size())
	loop_check.button_pressed = false
	updating = false
	update_loop_controls()
	first = preset_focus_part(active_preset, first)
	part_picker.select(first)
	select_part(first)
	state = "STATE_READY"
	update_play_control()
	set_status("START_HINT")
	if drawer.visible: close_menu()
	if not song_shelf.visible or get_viewport().gui_get_focus_owner() == null or not song_shelf.is_ancestor_of(get_viewport().gui_get_focus_owner()): play_button.grab_focus()
	song_shelf.update_current()
	adapt_flow(panel)
	if startup_help_pending:
		startup_help_pending = false
		toggle_drawer("WELCOME")

func part_display_name(index: int) -> String:
	var name: String = str(song.parts[index].name)
	return tr("UNNAMED_PART") if name.is_empty() else name

func select_part(index: int) -> void:
	if song == null or index < 0 or index >= song.parts.size() or bool(song.parts[index].percussion): return
	pause()
	part = index
	update_part_audio_controls()
	mute_check.text = tr("MUTE_FOCUSED_PART") % [part_display_name(part), part + 1]
	var first_measure: int = song.first_sounding_measure(part)
	source_tick = float(song.measures[first_measure].start) if not song.measures.is_empty() else 0.0
	update_arrangement()
	for child: Node in backing_box.get_children():
		child.queue_free()
	for part_index: int in range(song.parts.size()):
		if part_index == part or song.parts[part_index].percussion:
			continue
		var item: CheckButton = check("BACKING", not muted.has(part_index))
		item.text = tr("BACKING_NAMED") % [part_display_name(part_index), part_index + 1]
		item.toggled.connect(func(enabled: bool) -> void:
			set_part_enabled(part_index, enabled))
		backing_box.add_child(item)
	update_position()

func set_part_enabled(index: int, enabled: bool) -> void:
	if song == null or index < 0 or index >= song.parts.size(): return
	if enabled: muted.erase(index)
	elif not muted.has(index): muted.append(index)
	if index == part: update_part_audio_controls()
	audio.set_part_enabled(index, enabled)

func toggle_part_audio() -> void:
	set_part_enabled(part, muted.has(part))

func update_part_audio_controls() -> void:
	var part_muted: bool = muted.has(part)
	mute_check.set_pressed_no_signal(part_muted)
	hear_part_check.disabled = song == null
	hear_part_check.set_pressed_no_signal(not part_muted)
	part_audio_button.disabled = song == null
	part_audio_button.set_pressed_no_signal(part_muted)
	part_audio_button.icon = UIIcons.get_icon("PART_AUDIO_OFF" if part_muted else "PART_AUDIO")
	var action: String = "HEAR_MY_PART" if part_muted else "MUTE_MY_PART"
	part_audio_button.set_meta("hover_caption", tr(action))
	part_audio_button.tooltip_text = tr("TIP_" + action)

func set_arrangement_style(_index: int) -> void:
	if song == null: return
	pause()
	update_arrangement()
	sync_preset_marker()
	update_position()

func update_arrangement() -> void:
	# Presets and part/style changes rebuild the shared projection. A pending
	# render must not combine pages from different versions of that projection.
	invalidate_print()
	var bass_tab: bool = NotationRows.has_bass_tab(notation_rows)
	live.configure(song, part, bass_tab)
	arrangement_caption.visible = not bass_tab
	arrangement_picker.visible = not bass_tab
	var style: String = [TabProjection.BASIC, TabProjection.PICK, TabProjection.FINGER][arrangement_picker.selected]
	projection.build(song, part, style, bass_tab)
	score.set_document(song, part, projection)
	arrangement_help.text = tr(["BASIC_ARRANGEMENT_HELP", "PICK_ARRANGEMENT_HELP", "FINGER_ARRANGEMENT_HELP"][arrangement_picker.selected])
	if bass_tab:
		arrangement_help.text = tr("BASS_ARRANGEMENT_HELP")
		notice_button.text = tr("BASS_ARRANGEMENT_SHORT") if projection.omitted.is_empty() else tr("UNPLACED_SHORT") % projection.omitted.size()
		summary.text = tr("BASS_COVERAGE") % [projection.placed, projection.eligible]
		warning.text = tr("BASS_OMITTED") % projection.omitted.size() if not projection.omitted.is_empty() else ""
	elif style == TabProjection.PICK:
		notice_button.text = tr("PICK_SHORT") % projection.omitted.size()
		summary.text = tr("PICK_COVERAGE") % [projection.placed, projection.eligible, projection.mute_marks]
		warning.text = tr("PICK_LIMIT")
		if not projection.omitted.is_empty(): warning.text += "\n" + tr("PICK_OMITTED") % projection.omitted.size()
	elif style == TabProjection.FINGER:
		notice_button.text = tr("FINGER_SHORT") % projection.omitted.size()
		summary.text = tr("FINGER_COVERAGE") % [projection.placed, projection.eligible]
		warning.text = tr("FINGER_LIMIT")
		if not projection.omitted.is_empty(): warning.text += "\n" + tr("FINGER_OMITTED") % projection.omitted.size()
	else:
		notice_button.text = tr("ARRANGEMENT_SHORT") if projection.placed == projection.eligible else tr("UNPLACED_SHORT") % (projection.eligible - projection.placed)
		summary.text = tr("COVERAGE") % [projection.placed, projection.eligible]
		warning.text = tr("PROTOTYPE_LIMIT")
		if projection.placed < projection.eligible: warning.text += "\n" + tr("WARN_UNPLACED")
	if not projection.barres.is_empty(): warning.text += "\n" + tr("BARRE_FOUND") % projection.barres.size()
	for diagnostic: String in song.diagnostics: warning.text += "\n" + tr(diagnostic)

func audio_commands_available() -> bool:
	return listening != null and listening.listener.capture.enabled and listening.listener.capture.status == "INPUT_MIC_READY" and not listening.suspended and not listening.listener.paused and not listening.listener.setup_active() and song != null and importer == null and not capture_active and (not menu_overlay.visible or opened_drawer in ["TUNER", "AUDIO_COMMANDS"]) and (picker_overlay == null or not picker_overlay.visible)

func run_audio_command(command: String) -> void:
	if audio_commands == null or not audio_commands.enabled or not audio_commands_available() or command not in AudioCommands.CHOICES.values(): return
	close_menu()
	match command:
		"play_pause": toggle_play()
		"replay":
			stop_practice()
			start(count_check.button_pressed)
		"slower": step_speed(-1)
		"faster": step_speed(1)
	if speed > 0: set_status("AUDIO_COMMANDS_DONE_" + command.to_upper())

# The visible action brings the current position back into view first.
# Space and external transport commands retain their play/pause meaning.
func activate_play_control() -> void:
	if score.manual_pan:
		if page_tween != null: page_tween.kill()
		paper.modulate.a = 1.0
		score.resume_follow()
		view_picker.select(2 if score.mode == "pages" else 0)
		score_frame.update_overview()
		update_page_controls()
		apply_music_layout()
		update_play_control()
		return
	toggle_play()

func toggle_play() -> void:
	if song == null or importer != null:
		return
	if audio.playing_practice:
		pause()
	else:
		if state == "STATE_COMPLETE": source_tick = 0.0
		start(count_check.button_pressed)

func start(count_in: bool) -> void:
	if audio_commands != null: audio_commands.cancel()
	if speed <= 0:
		set_status("SPEED_ZERO")
		return
	release_playing_inputs()
	if song == null:
		return
	score.resume_follow()
	var start_tick: float = source_tick
	var end_tick: float = float(song.end_tick)
	var loop_start_tick: float = -1.0
	if loop_check.button_pressed:
		loop_start_tick = float(song.measures[int(loop_from.value) - 1].start)
		end_tick = minf(song.end_tick, float(song.measures[int(loop_to.value) - 1].end))
		if start_tick < loop_start_tick or start_tick >= end_tick:
			start_tick = loop_start_tick
	if start_tick >= end_tick:
		source_tick = end_tick
		state = "STATE_COMPLETE"
		set_activity(false)
		update_position()
		update_play_control()
		set_status("STATE_COMPLETE")
		return
	source_tick = start_tick
	audio.transport.configure(song, start_tick, end_tick, playback_speed(), loop_check.button_pressed, count_in, true, muted.duplicate(), loop_start_tick, int(count_length.value))
	audio.begin()
	set_activity(true)
	started_msec = Time.get_ticks_msec()
	state = "STATE_PLAYING"
	if status.visible: set_status("COUNTING" if count_in else "FOLLOW_HINT")
	update_play_control()

func pause() -> void:
	if audio_commands != null: audio_commands.cancel()
	release_playing_inputs()
	if audio != null and audio.playing_practice:
		paused_in_count = audio.audible_frame() < audio.transport.count_frames
		source_tick = clampf(song.tick_at(audio.transport.seconds_at_frame(audio.audible_frame())), 0, song.end_tick)
		audio.stop_practice()
		state = "STATE_PAUSED"
		update_position()
	elif audio != null and audio.playback != null:
		audio.stop_practice()
	set_activity(importer != null)
	if play_button != null: update_play_control()
	if status != null and state == "STATE_PAUSED": set_status("STATE_PAUSED")

func stop_practice() -> void:
	pause()
	source_tick = float(song.measures[int(loop_from.value) - 1].start) if song != null and loop_check.button_pressed else 0.0
	state = "STATE_READY"
	update_play_control()
	set_status("START_HINT")
	update_position()

func restart_song() -> void:
	if song == null or importer != null: return
	stop_practice()
	start(count_check.button_pressed)

func practice_measure() -> int:
	return score.browsed_measure + 1 if score.browsed_measure >= 0 else song.measure_at(source_tick) + 1

func repeat_measure(target: int = 0) -> void:
	if song == null: return
	var measure: int = target if target > 0 else practice_measure()
	updating = true
	loop_from.value = measure
	loop_to.value = measure
	loop_check.set_pressed_no_signal(true)
	updating = false
	update_loop_controls()
	seek_measure(measure)

func repeat_song() -> void:
	if song == null or importer != null: return
	updating = true
	loop_from.value = 1
	loop_to.value = song.measures.size()
	loop_check.set_pressed_no_signal(true)
	updating = false
	update_loop_controls()
	seek_measure(1)

func play_section() -> void:
	if song == null or importer != null: return
	if speed <= 0:
		set_status("SPEED_ZERO")
		return
	pause()
	loop_check.set_pressed_no_signal(true)
	update_loop_controls()
	source_tick = float(song.measures[int(loop_from.value) - 1].start)
	update_position()
	close_menu()
	play_button.grab_focus()
	start(count_check.button_pressed)

func set_loop_boundary(first: bool) -> void:
	if song == null: return
	updating = true
	var measure: int = song.measure_at(source_tick) + 1
	if first:
		loop_from.value = measure
		loop_to.value = maxf(loop_to.value, measure)
	else:
		loop_to.value = measure
		loop_from.value = minf(loop_from.value, measure)
	updating = false
	loop_changed()

func update_loop_controls() -> void:
	if loop_button == null: return
	var enabled: bool = loop_check.button_pressed
	var first: int = int(loop_from.value)
	var last: int = int(loop_to.value)
	var range_text: String = tr("LOOP_SELECTED_MEASURE") % first if first == last else tr("LOOP_SELECTED") % [first, last]
	loop_summary.text = (tr("LOOP_ENABLED_MEASURE") % first if first == last else tr("LOOP_ENABLED_RANGE") % [first, last]) if enabled else tr("LOOP_OFF")
	repeat_off_button.visible = enabled
	loop_toggle.text = tr("DISABLE_LOOP" if enabled else "ENABLE_LOOP")
	loop_toggle.tooltip_text = tr("TIP_DISABLE_LOOP" if enabled else "TIP_ENABLE_LOOP")
	loop_button.set_pressed_no_signal(enabled)
	var icon_only: bool = controls_on_side or compact_listening_transport() or tight_controls or (theme.default_font_size >= 30 and size.x < 760)
	loop_button.text = "" if icon_only else (range_text if enabled else tr("LOOP_TOOL"))
	loop_button.icon = UIIcons.get_icon("LOOP_ACTIVE" if enabled else "LOOP_TOOL") if icon_only or size.x >= 760 else null
	loop_button.tooltip_text = tr("TIP_LOOP_ACTIVE_MEASURE") % first if enabled and first == last else (tr("TIP_LOOP_ACTIVE") % [first, last] if enabled else tr("TIP_LOOP_TOOL"))
	loop_button.set_meta("hover_caption", range_text if enabled else tr("LOOP_TOOL"))
	adapt_flow(dock)

func loop_changed(end_edited: bool = false) -> void:
	if updating or song == null:
		return
	updating = true
	if loop_to.value < loop_from.value:
		if end_edited: loop_from.value = loop_to.value
		else: loop_to.value = loop_from.value
	updating = false
	update_loop_controls()
	# Editing a disabled range changes only the next loop. Disabling a loop
	# that's already running still needs to restore the full playback range.
	if audio.playing_practice and (loop_check.button_pressed or audio.transport.repeat):
		pause()
		start(false)

func play_uses_caption() -> bool:
	return not tv_active and not controls_on_side and not tight_controls and not compact_listening_transport() and (theme.default_font_size < 30 or size.x >= 760)

func on_score_follow_changed() -> void:
	if score.manual_pan and status.visible: set_status("START_HINT")
	update_play_control()

func recenter_caption_key() -> String:
	return "RECENTER_SHORT" if size.x < 760 or theme.default_font_size >= 30 else "RECENTER"

func update_play_control(frame: int = -1) -> void:
	if count_badge == null: return
	update_capture_play()
	update_tv_playback()
	HoverHelp.playing = audio.playing_practice
	var count: Dictionary = audio.transport.count_snapshot_at(audio.audible_frame() if frame < 0 else frame) if audio.playing_practice and not score.manual_pan else {}
	var beat: int = int(count.get("beat", 0))
	count_badge.reduced_motion = reduced_motion
	count_badge.set_count(count)
	score.set_count(count)
	if capture_active: capture_view.score.set_count(count)
	score_frame.update_count()

	var key: String = "RECENTER" if score.manual_pan else ("COUNT" if beat > 0 else ("PAUSE" if audio.playing_practice else ("REPLAY" if state == "STATE_COMPLETE" else "PLAY")))
	if tv_edge_pause != null:
		tv_edge_pause.text = str(beat) if beat > 0 else ""
		tv_edge_pause.icon = null if beat > 0 else UIIcons.get_icon("RECENTER" if score.manual_pan else "PAUSE")
		tv_edge_pause.tooltip_text = tr("TIP_COUNT_BEAT") % beat if beat > 0 else tr("TIP_RECENTER" if score.manual_pan else "TIP_PAUSE")
	play_button.set_meta("hover_caption", tr(key))
	if beat > 0:
		play_button.text = ""
		play_button.icon = null
		play_button.tooltip_text = tr("TIP_COUNT_BEAT") % beat
	else:
		play_button.text = tr(recenter_caption_key() if key == "RECENTER" else key) if play_uses_caption() else ""
		play_button.icon = UIIcons.get_icon(key)
		play_button.tooltip_text = tr("TIP_" + key)
	if key != play_control_key:
		play_control_key = key
		adapt_flow(dock)

func seek_measure(value: float) -> void:
	if updating or song == null:
		return
	seek_tick(float(song.measures[int(value) - 1].start))

func seek_input(event: InputEvent) -> void:
	if song == null:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			begin_seek_drag()
		else:
			end_seek_drag(true)
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			begin_seek_drag()
		else:
			end_seek_drag(true)
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed:
		return
	var target: float = source_tick
	match event.keycode:
		KEY_LEFT, KEY_DOWN:
			target -= seek_keyboard_step()
		KEY_RIGHT, KEY_UP:
			target += seek_keyboard_step()
		KEY_PAGEUP:
			target = float(song.measures[maxi(0, score.measure_index - 1)].start)
		KEY_PAGEDOWN:
			target = float(song.measures[mini(song.measures.size() - 1, score.measure_index + 1)].start)
		KEY_HOME:
			target = 0
		KEY_END:
			target = song.end_tick
		_:
			return
	seek_tick(target)
	get_viewport().set_input_as_handled()

func seek_keyboard_step() -> float:
	if song == null:
		return 1
	var bar: Dictionary = song.measures[score.measure_index]
	# In 6/8, the learner follows a dotted-quarter pulse; otherwise use the
	# meter's written beat. Page keys retain the faster measure navigation.
	if int(bar.numerator) == 6 and int(bar.denominator) == 8:
		return song.division * 1.5
	return song.division * 4.0 / int(bar.denominator)

func begin_seek_drag() -> void:
	if seek_dragging or song == null or importer != null:
		return
	seek_dragging = true
	seek_resume_playback = audio.playing_practice
	# Pause once at the beginning of a drag. Reconfiguring the generator for
	# every pointer move is audible and makes a scrub feel unresponsive.
	if seek_resume_playback:
		pause()

func end_seek_drag(_changed: bool) -> void:
	if not seek_dragging:
		return
	var resume: bool = seek_resume_playback and state != "STATE_COMPLETE" and not pause_navigation_check.button_pressed
	cancel_seek_drag()
	if resume: start(false)
	update_position()

func cancel_seek_drag() -> void:
	seek_dragging = false
	seek_resume_playback = false

func seek_tick(value: float) -> void:
	if updating or song == null:
		return
	var previous_offset: float = score.view_offset
	var previous_page: int = score.page_index
	score.finish_seek_transition()
	if page_tween != null: page_tween.kill()
	paper.modulate.a = 1
	score.resume_follow()
	var next_tick: float = clampf(value, 0.0, float(song.end_tick))
	if not audio.playing_practice and audio.playback != null and state == "STATE_COMPLETE": audio.stop_practice()
	# A deliberate seek after finishing chooses a fresh starting point.
	# Leaving the completion state here also covers pointer scrubbing.
	if state == "STATE_COMPLETE" and next_tick < song.end_tick:
		state = "STATE_READY"
		update_play_control()
		set_status("START_HINT")
	var was_playing: bool = audio.playing_practice
	if not seek_dragging: pause()
	source_tick = next_tick
	if next_tick >= song.end_tick and not loop_check.button_pressed:
		state = "STATE_COMPLETE"
		update_play_control()
		set_status("STATE_COMPLETE")
	elif not seek_dragging and was_playing and not pause_navigation_check.button_pressed:
		start(false)
	update_position()
	if not seek_dragging: score.animate_seek(previous_offset, previous_page)

func _suspended() -> void:
	stop_song_preview()
	if listening != null: listening.suspend_capture()
	cancel_seek_drag()
	main_speed.cancel_pointer()
	panel_speed.cancel_pointer()
	speed_dragging = false
	pause()
	# A hidden browser may throttle the preview-release timer. Stop its worker now.
	audio.stop_practice()
	if status != null: set_status("SUSPENDED")

func _process(_delta: float) -> void:
	if preview_importer != null:
		preview_importer.step()
		if preview_importer.done: finish_song_preview_import()
	if preview_audio != null and preview_audio.playing_practice and preview_audio.transport.complete(preview_audio.audible_frame()):
		stop_song_preview()
	if importer != null:
		var started: int = Time.get_ticks_usec()
		importer.step()
		max_import_usec = maxi(max_import_usec, Time.get_ticks_usec() - started)
		if importer.done: finish_import()
	if song == null:
		return
	if audio.playing_practice:
		var frame: int = audio.audible_frame()
		update_play_control(frame)
		if frame == 0 and Time.get_ticks_msec() - started_msec > 2000:
			pause()
			set_status("AUDIO_BLOCKED")
			return
		source_tick = clampf(song.tick_at(audio.transport.seconds_at_frame(frame)), 0, song.end_tick)
		set_status("FOLLOW_HINT")
		if audio.transport.complete(frame):
			audio.finish_practice()
			update_position()
			set_activity(false)
			state = "STATE_COMPLETE"
			update_play_control()
			set_status("STATE_COMPLETE")
	if audio.playing_practice: update_position(true)

func report_state() -> void:
	if song == null: return
	if host.trace_enabled():
		var evidence: Dictionary = audio.metrics()
		evidence.merge({"muted_parts": muted.duplicate(), "focused_part": part, "tab_strings": projection.string_count()})
		evidence.merge({"tv_active": tv_active, "tv_tucked": tv_tucked, "tv_zoom": tv_zoom, "status_visible": status_toast.visible, "tv_systems": score_frame.visible_systems(), "page_slide_count": score_frame.follow_slide_count, "page_slide_offset": score_frame.follow_offset, "music_lines": score_frame.music_lines, "note_spacing": score_frame.note_spacing, "staff_height": score_frame.staff_height, "score_height": score.drawing_height(), "fitted_rows": score.fitted_rows, "fullscreen": host.is_fullscreen(), "follow_pages": score.follow_pages, "upcoming_tick": score.upcoming_tick, "count_beat": int(count_badge.text) if count_badge.visible else 0, "capture_active": capture_active, "capture_notation": capture_view.symbols, "capture_background": capture_view.background, "capture_tick": capture_view.score.current_tick, "loop_enabled": loop_check.button_pressed, "loop_first": int(loop_from.value), "loop_last": int(loop_to.value), "reduced_motion": reduced_motion, "motion_mode": motion_mode, "shape_cues": shape_cues, "font_style": font_style, "control_position": control_position, "handedness": handedness, "controls_on_side": controls_on_side, "print_ready": not print_html.is_empty(), "keyboard_layout": keyboard.layout, "keyboard_octave": keyboard.octave, "live_visuals": score.live_notes.size(), "input_visible": live.piano.visible, "piano_held": live.piano.pointers.size(), "input_result": {"kind": live.latest.get("kind", ""), "timing": live.latest.get("timing", "")}, "midi_status": playing_devices.midi.status, "microphone_status": listening.listener.capture.status, "tuner_enabled": listening.listener.capture.enabled and not listening.listener.paused, "playback_muted": listening.playback_mute.button_pressed, "pitch_analysis_ms": listening.listener.max_analysis_ms, "microphone_dropped": listening.listener.capture.dropped, "count_measures": count_length.value, "metronome": metro_check.button_pressed, "count_in": count_check.button_pressed, "quick_controls": quick_row.visible, "compact": compact, "dark_mode": dark_mode, "appearance": appearance_mode, "interface": interface_id, "interface_rail": presentation.rail, "background_style": background_style, "landscape": landscape, "scroll_y": scroll.scroll_vertical, "scroll_height": scroll.size.y, "score_y": score.global_position.y, "menu_scroll_y": menu_scroll.scroll_vertical, "controls_scroll_y": header_scroll.scroll_vertical, "tuner_profile": listening.listener.profile, "engraving_draws": score.engraving_draws(), "logical_width": size.x, "logical_height": size.y, "play_height": play_button.size.y, "menu_height": menu_button.size.y, "view": score.mode, "notation": score.notation, "notation_rows": notation_rows, "page": score.page_index + 1, "pages": score.pages(), "visible_measures": score.tiles.keys(), "view_offset": score.view_offset, "position_updates": position_updates, "draws": score.draw_count, "cursor_draws": score.cursor.draw_count, "processing": is_processing(), "speed_rect": {"x": main_speed.global_position.x, "y": main_speed.global_position.y, "width": main_speed.size.x, "height": main_speed.size.y}, "panel_speed_rect": {"x": panel_speed.global_position.x, "y": panel_speed.global_position.y, "width": panel_speed.size.x, "height": panel_speed.size.y}, "speed_readout_rect": {"x": speed_readout.position.x, "y": speed_readout.position.y, "width": speed_readout.size.x, "height": speed_readout.size.y}, "speed_pointer_index": main_speed.pointer_index if main_speed.pointer_active else panel_speed.pointer_index, "speed_dragging": speed_dragging, "speed_preview": main_speed.percentage() if main_speed.pointer_active else panel_speed.percentage(), "speed_fine": main_speed.fine_adjustment if main_speed.pointer_active else panel_speed.fine_adjustment, "speed_readout_visible": speed_readout.visible, "speed_range": main_speed.range_ceiling, "speed": speed, "bpm": reference_bpm() * speed, "reference_bpm": reference_bpm(), "bpm_override": bpm_override, "playback_speed": playback_speed(), "drawer": opened_drawer, "state": state, "tick": source_tick, "measure": score.measure_index + 1, "parts": song.parts.size(), "notes": song.notes.size(), "arrangement_style": projection.style, "placed": projection.placed, "eligible": projection.eligible, "omitted": projection.omitted.size(), "mute_marks": projection.mute_marks, "max_import_ms": max_import_usec / 1000.0, "status": status.text})
		host.report(evidence)
	offline.text = tr("OFFLINE_READY") if host.offline_ready() else tr("OFFLINE_PENDING")
	if host.offline_ready() and not host.trace_enabled(): idle_timer.stop()

func position_text(compact_position: bool) -> String:
	var measure: int = song.measure_at(source_tick) + 1
	if score.browsed_measure >= 0:
		var positions: Array[int] = [score.browsed_measure + 1, measure]
		var key: String = "BROWSE_POSITION_COMPACT" if compact_position else "BROWSE_POSITION"
		if compact_position and size.x < 480:
			var last_measure: int = song.measures.size()
			var longest: String = tr(key) % [last_measure, last_measure]
			if position_label_width(longest) > browse_label_limit(): key = "BROWSE_POSITION_STACKED"
		return tr(key) % positions
	var elapsed: int = floori(song.seconds_at(source_tick))
	return tr("SEEK_POSITION_COMPACT" if compact_position else "SEEK_POSITION") % [measure, elapsed / 60, posmod(elapsed, 60)]

func position_label_width(caption: String) -> float:
	var font: Font = seek_label.get_theme_font("font")
	var font_size: int = seek_label.get_theme_font_size("font_size")
	var width: float = 0.0
	for line: String in caption.split("\n"):
		width = maxf(width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x)
	return width

func browse_label_limit() -> float:
	# Keep space beside the caption for the timeline and the content margins.
	return maxf(96, size.x - (120 if size.x < 480 else 170))

func fit_position_label() -> void:
	var compact_position: bool = size.x < 760 or landscape or presentation.mobile_rail
	var browsing: bool = score != null and score.browsed_measure >= 0
	var widest_caption: String = seek_label.text
	if song != null:
		seek_label.text = position_text(compact_position)
		widest_caption = seek_label.text
		# Reserve room for the final position without resizing the timeline as it advances.
		if not compact_position and not browsing:
			var end_seconds: int = floori(song.seconds_at(song.end_tick))
			widest_caption = tr("SEEK_POSITION") % [song.measures.size(), end_seconds / 60, 59]
	var width: float = maxf(56 if compact_position else 112, position_label_width(widest_caption))
	width = maxf(width, position_label_width(seek_label.text))
	if browsing: width = minf(width, browse_label_limit())
	seek_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if browsing else (TextServer.AUTOWRAP_OFF if compact_position else TextServer.AUTOWRAP_WORD)
	seek_label.custom_minimum_size.x = ceilf(width)
	# On two lines, the slider belongs alongside the playback position.
	seek.size_flags_vertical = Control.SIZE_SHRINK_END if seek_label.text.contains("\n") else Control.SIZE_FILL

func update_position(animate_follow: bool = false) -> void:
	position_updates += 1
	if song == null:
		return
	score.effects_playing = audio.playing_practice and audio.audible_frame() >= audio.transport.count_frames
	score.effects_speed = playback_speed()
	score.update_tick(source_tick)
	if live != null: live.set_expected(score.active_pitches())
	if capture_active:
		capture_view.score.effects_playing = score.effects_playing
		capture_view.score.effects_speed = playback_speed()
		capture_view.score.update_tick(source_tick)
	score_frame.update_overview(animate_follow)
	update_page_controls()
	updating = true
	seek.value = source_tick
	updating = false
	if seek_label.text != position_text(size.x < 760 or landscape or presentation.mobile_rail):
		fit_position_label()
	cue.text = ""
	var shows_tab: bool = false
	for row: Dictionary in notation_rows:
		if NotationRows.is_tab(str(row.type)): shows_tab = true
	if not shows_tab:
		var names: Array[String] = []
		for pitch: int in score.active_pitches(): names.append(score.pitch_name(pitch))
		if names.size() > 3: cue.text = tr("CUE_MANY_PITCHES") % names.size()
		elif not names.is_empty(): cue.text = tr("CUE_PITCHES") % ", ".join(names)
		return
	for note: Dictionary in song.notes:
		if int(note.part) == part and source_tick >= float(note.start) and source_tick < float(note.end):
			if projection.placements.has(note.id):
				var placement: Dictionary = projection.placements[note.id]
				cue.text = tr("CUE_NOTE") % [placement.string, placement.fret]
			elif not projection.bass and projection.omitted.has(note.id):
				cue.text = tr("CUE_PICK_OMITTED")
			else:
				cue.text = tr("CUE_UNPLACED")
			break

func show_notices() -> void:
	pause()
	var popup: AcceptDialog = AcceptDialog.new()
	popup.title = tr("NOTICES")
	popup.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	popup.size = Vector2i(700, 550)
	var text: TextEdit = TextEdit.new()
	text.editable = false
	text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	text.custom_minimum_size = Vector2(160, 80)
	text.text = tr("NOTICES_PROJECT") + "\n\n" + Engine.get_license_text() + "\n\n" + JSON.stringify(Engine.get_copyright_info(), "  ") + "\n\n" + JSON.stringify(Engine.get_license_info(), "  ") + "\n\n" + FileAccess.get_file_as_string("res://assets/fonts/Bravura-LICENSE.txt") + "\n\n" + FileAccess.get_file_as_string("res://assets/fonts/Nunito-LICENSE.txt")
	popup.add_child(text)
	add_child(popup)
	popup.popup_centered_clamped(Vector2i(700, 550), 0.9)
	get_viewport().size_changed.connect(popup.popup_centered_clamped.bind(Vector2i(700, 550), 0.9))
	# Escape only hides a dialog; free it, or the next resize reopens it.
	popup.visibility_changed.connect(func() -> void:
		if not popup.visible: popup.queue_free())

func input_context(delay_ms: float = 0) -> Dictionary:
	var frame: int = audio.audible_frame()
	var observation: int = frame - roundi(maxf(0, delay_ms) * PracticeTransport.RATE / 1000)
	var cycle: int = 0
	if audio.transport.repeat and observation >= audio.transport.count_frames + audio.transport.initial_frames:
		cycle = 1 + (observation - audio.transport.count_frames - audio.transport.initial_frames) / audio.transport.cycle_frames
	var audible_cycle: int = 0
	if audio.transport.repeat and frame >= audio.transport.count_frames + audio.transport.initial_frames:
		audible_cycle = 1 + (frame - audio.transport.count_frames - audio.transport.initial_frames) / audio.transport.cycle_frames
	return {"playing": audio.playing_practice and cycle == audible_cycle and observation >= audio.transport.count_frames and not audio.transport.complete(observation), "seconds": audio.transport.seconds_at_frame(observation), "speed": playback_speed(), "epoch": "%d:%d" % [input_epoch, cycle]}

func release_playing_inputs() -> void:
	input_epoch += 1
	keyboard.held.clear()
	if live != null: live.clear()
	if playing_devices != null: playing_devices.panic()
	if audio != null: audio.release_live()
	if score != null: score.set_live([])
	if capture_view != null: capture_view.score.set_live([])

func update_keyboard_help() -> void:
	keyboard_help.text = tr("KEYBOARD_HELP_LOWER" if keyboard.layout == "lower" else "KEYBOARD_HELP_HOME")

func update_effects() -> void:
	reverb_amount.editable = reverb_check.button_pressed
	reverb_caption.text = tr("REVERB_AMOUNT") % roundi(reverb_amount.value)
	reverb_amount.tooltip_text = reverb_caption.text
	audio.set_effects(reverb_check.button_pressed, roundi(reverb_amount.value), chorus_check.button_pressed)
	save_preferences()

func preference_values() -> Dictionary:
	var values: Dictionary = {"audio_commands": audio_commands.enabled, "reverb": reverb_check.button_pressed, "reverb_amount": roundi(reverb_amount.value), "chorus": chorus_check.button_pressed, "instrument": PracticeSynth.INSTRUMENTS[instrument_picker.selected], "metronome": metro_check.button_pressed, "count_in": count_check.button_pressed, "count_measures": int(count_length.value), "instrument_volume": roundi(instrument_slider.value), "click_volume": roundi(click_slider.value), "keyboard_octave": keyboard.octave, "keyboard_layout": keyboard.layout, "reading_view": reading_view, "input_show": input_show.button_pressed, "input_feedback": input_feedback.button_pressed, "catalog_sort": PracticeSettings.CATALOG_SORT_IDS[catalog_sort.selected], "pause_navigation": pause_navigation_check.button_pressed, "songs_pinned": songs_pin_check.button_pressed, "current_note_style": note_style_controls.current.get_item_metadata(note_style_controls.current.selected), "next_note_style": note_style_controls.next.get_item_metadata(note_style_controls.next.selected), "note_ripples": note_ripples_check.button_pressed, "score_playhead": score_playhead_check.button_pressed}
	values.merge(listening.preference_values())
	return values

func apply_preferences(values: Dictionary) -> void:
	preferences_ready = false
	audio_commands.set_enabled(bool(values.audio_commands))
	reverb_check.set_pressed_no_signal(values.reverb)
	chorus_check.set_pressed_no_signal(values.chorus)
	reverb_amount.set_value_no_signal(values.reverb_amount)
	update_effects()
	instrument_picker.select(PracticeSynth.INSTRUMENTS.find(values.instrument))
	audio.set_instrument(values.instrument)
	metro_check.set_pressed_no_signal(values.metronome)
	audio.set_metronome(values.metronome)
	update_metronome()
	pause_navigation_check.set_pressed_no_signal(values.pause_navigation)
	set_songs_pinned(values.songs_pinned)
	for key: String in note_style_controls:
		var picker: OptionButton = note_style_controls[key]
		for index: int in range(picker.item_count):
			if picker.get_item_metadata(index) == values[key + "_note_style"]: picker.select(index)
	note_ripples_check.set_pressed_no_signal(values.note_ripples)
	score_playhead_check.set_pressed_no_signal(values.score_playhead)
	update_note_styles()
	count_check.set_pressed_no_signal(values.count_in)
	count_length.set_value_no_signal(values.count_measures)
	instrument_slider.value = values.instrument_volume
	click_slider.value = values.click_volume
	audio.set_level(true, float(values.instrument_volume) / 100)
	audio.set_level(false, float(values.click_volume) / 100)
	keyboard.octave = int(values.keyboard_octave)
	keyboard.layout = values.keyboard_layout
	keyboard_picker.select(0 if keyboard.layout == "lower" else 1)
	octave_picker.set_value_no_signal(keyboard.octave)
	update_keyboard_help()
	listening.apply_preferences(values)
	input_show.set_pressed_no_signal(values.input_show)
	live.set_keyboard_visible(values.input_show)
	input_feedback.set_pressed_no_signal(values.input_feedback)
	live.set_feedback_enabled(values.input_feedback)
	sync_preset_marker()
	reading_view = values.reading_view
	var chosen_view: String = reading_view
	# Missing fields in older files retain their existing multi-line reading setup.
	if chosen_view == "auto": chosen_view = "follow" if int(music_layout.lines) > 1 else "scroll"
	if chosen_view == "scroll": music_layout.lines = 1
	view_picker.select(["scroll", "pages", "follow"].find(chosen_view))
	score.follow_pages = chosen_view == "follow"
	score.set_view("scroll" if chosen_view == "scroll" else "pages", score.notation)
	apply_music_layout()
	update_page_controls()
	catalog_sort.select(PracticeSettings.CATALOG_SORT_IDS.find(values.catalog_sort))
	refresh_song_catalog()
	update_learning_controls()
	preferences_ready = true

func load_preferences() -> void:
	var result: Dictionary = host.load_practice_settings() if persist_preferences else {"values": PracticeSettings.DEFAULTS, "status": "ok"}
	apply_preferences(result.values)
	settings_notice.text = tr("SETTINGS_SAVED" if result.status == "ok" else "SETTINGS_RECOVERY")
	settings_notice.visible = result.status != "ok"

func save_preferences() -> void:
	if not preferences_ready or not persist_preferences: return
	var saved: bool = host.save_practice_settings(preference_values())
	settings_notice.text = tr("SETTINGS_SAVED" if saved else "SETTINGS_RECOVERY")
	settings_notice.visible = not saved
	if not saved: set_status("SETTINGS_RECOVERY")

func reset_preferences() -> void:
	if importer != null:
		set_status("IMPORTING")
		return
	pause()
	if tv_active: enter_tv()
	leave_capture()
	release_playing_inputs()
	listening.suspend_capture()
	listening.playback_mute.button_pressed = false
	var success: bool = not persist_preferences or host.reset_all_settings()
	var previous_persistence: bool = persist_preferences
	persist_preferences = false
	preferences_ready = false
	motion_mode = "system"
	shape_cues = false
	font_style = "rounded"
	control_position = "bottom"
	handedness = "right"
	control_position_picker.select(3)
	handedness_picker.select(1)
	font_picker.select(0)
	change_interface(default_interface())
	startup_help_enabled = true
	startup_help_check.set_pressed_no_signal(true)
	welcome_storage.hide()
	music_layout = {"lines": 1, "spacing": 100, "staff": 150}
	tv_music_layout = {"lines": 6, "spacing": 80, "staff": 150}
	tv_zoom = 0.65
	theater_keep_controls = false
	theater_keep_check.set_pressed_no_signal(false)
	change_tv_zoom(65)
	notation_rows = NotationRows.defaults()
	notation_picker.select(0)
	apply_notation_rows()
	rebuild_notation_rows_editor()
	for key: String in capture_choices:
		capture_choices[key].select(1 if key == "capture_background" and host.web == null else 0)
	appearance_mode = "system"
	background_style = "ribbon"
	apply_appearance()
	apply_motion()
	set_shape_cues(false)
	apply_scale(1.0)
	apply_preferences(PracticeSettings.DEFAULTS)
	persist_preferences = previous_persistence
	settings_notice.text = tr("SETTINGS_RESET" if success else "SETTINGS_RESET_FAILED")
	settings_notice.show()
	if not success: set_status("SETTINGS_RESET_FAILED")
	if opened_drawer == "RESET_SETTINGS": go_back()
	else: toggle_drawer("SETTINGS", false)

func mark_learned(id: String, learned: bool) -> void:
	if id.is_empty(): return
	if not learning.set_learned(id, learned):
		set_status("LEARNING_LIMIT")
		update_learning_controls()
		return
	progress_saved = not persist_preferences or host.save_learning_progress(learning)
	update_learning_controls()
	if not progress_saved: set_status("LEARNING_RECOVERY")
	if catalog_learning.selected != 0:
		# Defer removal of a filtered-out card until its toggle event is finished.
		refresh_learning_catalog.call_deferred()

func refresh_learning_catalog() -> void:
	refresh_song_catalog()
	if opened_drawer == "SONG_MENU":
		if catalog_filter_panel.visible: OptionMenuFit.focus_target(catalog_learning)
		else: catalog_filter_toggle.grab_focus()

func update_learning_controls() -> void:
	if current_learning_check == null: return
	current_learning_check.disabled = current_learning_id.is_empty()
	current_learning_check.set_pressed_no_signal(learning.has(current_learning_id))
	current_learning_check.tooltip_text = tr("LEARNING_MARK_HELP") % title if not current_learning_id.is_empty() else tr("LEARNING_NOT_EXERCISE")
	var songs_learned: int = 0
	for entry: Dictionary in BUILT_IN_LIBRARY:
		if learning.has("song:" + str(entry.file)): songs_learned += 1
	for index: int in library_song_buttons: update_song_button(index)
	if song_shelf != null: song_shelf.update_current()
	for index: int in range(fixtures.size()):
		var learned: bool = learning.has("exercise:" + fixtures[index])
		demo_picker.set_item_text(index, tr("LEARNING_EXERCISE_LABEL") % tr("DEMO_%d" % index) if learned else tr("DEMO_%d" % index))
	catalog_learned_count.text = tr("LEARNING_LIBRARY_COUNT") % [songs_learned, BUILT_IN_LIBRARY.size()]
	learning_notice.visible = not progress_saved
	if learning_settings_notice != null:
		learning_settings_notice.visible = not progress_saved
		var exercises: int = 0
		var imports: int = 0
		for id: String in learning.ids():
			if id.begins_with("exercise:") and id.trim_prefix("exercise:") in fixtures: exercises += 1
			elif id.begins_with("midi:"): imports += 1
		learning_summary.text = tr("LEARNING_COUNTS") % [songs_learned, exercises, imports]

func clear_learning_progress() -> void:
	if persist_preferences and not host.reset_learning_progress():
		progress_saved = false
		update_learning_controls()
		set_status("LEARNING_RECOVERY")
		return
	learning = LearningProgress.new()
	progress_saved = true
	update_learning_controls()
	refresh_song_catalog()
	if opened_drawer == "LEARNING_CLEAR": go_back()
	else: toggle_drawer("LEARNING_PROGRESS", false)

func show_control_help(text: String) -> void:
	help_text.text = text
	toggle_drawer("CONTROL_HELP")

func apply_motion() -> void:
	reduced_motion = motion_mode == "reduced" or (motion_mode == "system" and host.system_reduced_motion())
	if status_toast != null:
		status_toast.reduced_motion = reduced_motion
		if reduced_motion and status_toast.fade != null and status_toast.fade.is_running():
			status_toast.fade.kill()
			status_toast.hide()
	motion_check.set_pressed_no_signal(reduced_motion)
	motion_note.text = tr("MOTION_SYSTEM" if motion_mode == "system" else "MOTION_OVERRIDE")
	if menu_tween != null: menu_tween.kill()
	if page_tween != null: page_tween.kill()
	drawer.modulate.a = 1
	paper.modulate.a = 1
	if reduced_motion:
		if tv_controls_tween != null:
			tv_controls_tween.kill()
			tv_controls_tween = null
		header_margin.modulate.a = 0.0 if tv_tucked else 1.0
		if dock_margin.get_parent() != header: dock_margin.modulate.a = header_margin.modulate.a
		if score_frame != null and score_frame.follow_tween != null: score_frame.finish_follow_transition()
		if score != null: score.finish_seek_transition()
	apply_button_motion(self)
	score.reduced_motion = reduced_motion
	score.invalidate()
	if capture_active:
		capture_view.score.reduced_motion = reduced_motion
		capture_view.score.invalidate()
	responsive()

func set_shape_cues(enabled: bool) -> void:
	if enabled != shape_cues: invalidate_print()
	shape_cues = enabled
	if shape_cue_check != null: shape_cue_check.set_pressed_no_signal(enabled)
	if score_frame != null: score_frame.set_shape_cues(enabled)
	if capture_active and capture_view != null: capture_view.score.set_shape_cues(enabled)
	update_color_legend()
	if persist_preferences and host != null and not host.save_display_choice("shape_cues", "on" if enabled else "off"):
		set_status("STORAGE_SESSION")

func apply_button_motion(node: Node) -> void:
	if node is FriendlyButton:
		node.reduced_motion = reduced_motion
		if reduced_motion:
			if node.feedback != null: node.feedback.kill()
			node.scale = Vector2.ONE
	for child: Node in node.get_children(): apply_button_motion(child)

func animate_page() -> void:
	if page_tween != null: page_tween.kill()
	paper.modulate.a = 1
	if reduced_motion: return
	paper.modulate.a = 0.82
	page_tween = create_tween()
	page_tween.tween_property(paper, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func build_print_menu() -> void:
	var menu: VBoxContainer = section("PRINT")
	var format: MenuGrid = menu_fields(menu)
	print_notation = CaptionOption.new()
	print_notation.fit_to_longest_item = false
	print_notation.custom_minimum_size.y = 56
	for key: String in ["NOTATION_BOTH", "NOTATION_TAB", "NOTATION_STAFF"]: print_notation.add_item(tr(key))
	menu_field(format, "PRINT_CONTENT").add_child(print_notation)
	print_paper = CaptionOption.new()
	print_paper.fit_to_longest_item = false
	print_paper.custom_minimum_size.y = 56
	for key: String in ["PAPER_A4", "PAPER_LETTER"]: print_paper.add_item(tr(key))
	menu_field(format, "PRINT_PAPER").add_child(print_paper)
	print_first = SpinBox.new()
	print_last = SpinBox.new()
	for item: SpinBox in [print_first, print_last]:
		var field: VBoxContainer = menu_field(menu, "FROM" if item == print_first else "THROUGH")
		item.min_value = 1
		item.max_value = 512
		item.custom_minimum_size.y = 56
		number_field(field, item, "LOOP_FIRST" if item == print_first else "LOOP_LAST")
	var actions: MenuGrid = menu_fields(menu)
	print_prepare = button("PRINT_PREPARE", prepare_print)
	print_prepare.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(print_prepare)
	print_save = button("PRINT_SAVE", func() -> void: host.export_print(print_html, title))
	print_save.disabled = true
	print_save.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(print_save)
	print_status = label("PRINT_LOCAL", 16)
	menu.add_child(print_status)
	print_cancel = button("PRINT_CANCEL", func() -> void:
		if printer != null: printer.cancelled = true)
	print_cancel.hide()
	menu.add_child(print_cancel)
	for picker: OptionButton in [print_notation, print_paper]:
		picker.item_selected.connect(func(_value: int) -> void: invalidate_print())
	for item: SpinBox in [print_first, print_last]:
		item.value_changed.connect(func(_value: float) -> void: invalidate_print())

func invalidate_print() -> void:
	if printer != null: printer.cancelled = true
	print_html = ""
	print_save.disabled = true

func prepare_print() -> void:
	if song == null or importer != null or printer != null: return
	pause()
	invalidate_print()
	var notation: String = ["both", "tab", "staff"][print_notation.selected]
	var paper_size: String = ["A4", "Letter"][print_paper.selected]
	var plan: Dictionary = PrintLayout.plan(song, part, notation, paper_size, int(print_first.value) - 1, int(print_last.value) - 1)
	if not String(plan.error).is_empty(): print_status.text = tr(plan.error); return
	print_prepare.disabled = true
	print_cancel.show()
	printer = PrintRenderer.new()
	add_child(printer)
	printer.progress.connect(func(page: int, total: int) -> void: print_status.text = tr("PRINT_PROGRESS") % [page, total])
	print_status.text = tr("PRINT_PROGRESS") % [0, plan.pages.size()]
	var images: Array[String] = await printer.render(song, projection, part, plan, shape_cues)
	var cancelled: bool = printer.cancelled
	printer.queue_free()
	printer = null
	print_prepare.disabled = false
	print_cancel.hide()
	if images.is_empty():
		print_status.text = tr("CANCELLED" if cancelled else "PRINT_FAILED")
		return
	var subtitle: String = tr("PRINT_SUBTITLE") % [part + 1, int(print_first.value), int(print_last.value), print_notation.get_item_text(print_notation.selected)]
	var notes: PackedStringArray = [summary.text, warning.text]
	if notation != "staff": notes.append_array([tr("HELP_BASS_STRINGS" if projection.bass else "HELP_STRINGS"), tr("HELP_FRETS")])
	if notation != "tab": notes.append(tr("WELCOME_READ_STAFF" if projection.bass else "HELP_STAFF"))
	print_html = PrintLayout.document(images, title, subtitle, "\n\n".join(notes), paper_size)
	print_save.disabled = print_html.is_empty()
	print_status.text = tr("PRINT_READY") % images.size()

func page_gesture(event: InputEvent) -> void:
	if score.mode != "pages": return
	# Touch is handled directly; its synthesized mouse pair must not turn twice.
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION: return
	if event is InputEventScreenTouch and event.canceled:
		page_swipe_active = false
		return
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or (event is InputEventScreenTouch and event.index == 0):
		if event.pressed:
			page_swipe_start = event.position
			page_swipe_active = true
		elif page_swipe_active:
			page_swipe_active = false
			var distance: Vector2 = event.position - page_swipe_start
			if absf(distance.x) > 70 and absf(distance.x) > absf(distance.y) * 2:
				turn_page(1 if distance.x < 0 else -1)
