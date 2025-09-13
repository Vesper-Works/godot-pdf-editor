extends Control
@onready var left_resize_button: TextureButton = $LeftResizeButton
@onready var right_resize_button: TextureButton = $RightResizeButton
@onready var top_left_resize_button: TextureButton = $TopResize/TopLeftResizeButton
@onready var top_resize_button: TextureButton = $TopResize/TopResizeButton
@onready var top_right_resize_button: TextureButton = $TopResize/TopRightResizeButton
@onready var bottom_left_resize_button: TextureButton = $BottomResize/BottomLeftResizeButton
@onready var bottom_resize_button: TextureButton = $BottomResize/BottomResizeButton
@onready var bottom_right_resize_button: TextureButton = $BottomResize/BottomRightResizeButton
@onready var all_resize_buttons : Array[TextureButton] = [left_resize_button, right_resize_button,top_left_resize_button,top_resize_button,top_right_resize_button,bottom_left_resize_button,bottom_resize_button,bottom_right_resize_button]
@onready var ghost_resize_window: Window = $Window

var ghost_window_animation_tween : Tween = Tween.new()


var last_mouse_pos = Vector2i(0,0)
var mouse_drag_offset : Vector2i
var last_window_size : Vector2 = Vector2(ProjectSettings.get_setting("display/window/size/viewport_width"), ProjectSettings.get_setting("display/window/size/viewport_height"))
var maximised = false
var can_resize = true
var dragging = false
var thread: Thread
func _ready() -> void:
	thread = Thread.new()
	pass

func _process(delta: float) -> void:
	#if !get_window().start_drag():
	#	return
	if dragging:
		#get_window().position = DisplayServer.mouse_get_position() - mouse_drag_offset
		last_mouse_pos = DisplayServer.mouse_get_position()
		if get_window().position.y <= 5:
			if !ghost_window_animation_tween.is_valid() and !ghost_resize_window.visible:
				ghost_resize_window.show()
				get_window().always_on_top = true
				@warning_ignore("integer_division")
				ghost_resize_window.position = get_window().position + Vector2i(get_window().size.x / 2, 0)
				ghost_window_animation_tween = create_tween()
				ghost_window_animation_tween.parallel().tween_property(ghost_resize_window, ^"size", DisplayServer.screen_get_size().snappedi(1)-Vector2i(10,10), 0.3)
				ghost_window_animation_tween.parallel().tween_property(ghost_resize_window, ^"position", DisplayServer.screen_get_position()+Vector2i(5,5), 0.3)
		elif ghost_resize_window.visible:
			ghost_resize_window.hide()
			ghost_window_animation_tween.kill()
			ghost_resize_window.size = Vector2i(0,0)
			get_window().always_on_top = false

func _resize_button_down() -> void:
	last_mouse_pos = get_window().get_mouse_position()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _resize_button_up() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	warp_mouse(last_mouse_pos)


func _on_left_resize_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and left_resize_button.button_pressed and can_resize:
		get_window().size.x -= Vector2i(event.screen_relative).x
		get_window().position.x += Vector2i(event.screen_relative).x
		last_mouse_pos.y += event.screen_relative.y


func _on_right_resize_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and right_resize_button.button_pressed and can_resize:
		get_window().size.x += Vector2i(event.screen_relative).x
		last_mouse_pos.y += event.screen_relative.y
		last_mouse_pos.x += event.screen_relative.x

func _on_bottom_resize_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and bottom_resize_button.button_pressed and can_resize:
		get_window().size.y += Vector2i(event.screen_relative).y
		last_mouse_pos.y += event.screen_relative.y
		last_mouse_pos.x += event.screen_relative.x

func _on_bottom_left_resize_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and bottom_left_resize_button.button_pressed and can_resize:
		get_window().size.y += Vector2i(event.screen_relative).y
		get_window().size.x -= Vector2i(event.screen_relative).x
		get_window().position.x += Vector2i(event.screen_relative).x
		last_mouse_pos.y += event.screen_relative.y


func _on_bottom_right_resize_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and bottom_right_resize_button.button_pressed and can_resize:
		get_window().size += Vector2i(event.screen_relative)
		last_mouse_pos += event.screen_relative


func _on_top_resize_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and top_resize_button.button_pressed and can_resize:
		get_window().size.y -= Vector2i(event.screen_relative).y
		get_window().position.y += Vector2i(event.screen_relative).y
		get_window().position.y = max(get_window().position.y, 0)
		last_mouse_pos.x += event.screen_relative.x

func _on_top_left_resize_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and top_left_resize_button.button_pressed and can_resize:
		get_window().size -= Vector2i(event.screen_relative)
		get_window().position += Vector2i(event.screen_relative)
		#last_mouse_pos.y += event.screen_relative.y


func _on_top_right_resize_button_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and top_right_resize_button.button_pressed and can_resize:
		get_window().size.y -= Vector2i(event.screen_relative).y
		get_window().size.x += Vector2i(event.screen_relative).x
		get_window().position.y += Vector2i(event.screen_relative).y
		last_mouse_pos.x += event.screen_relative.x



func _on_close_button_pressed() -> void:
	get_tree().root.propagate_notification(NOTIFICATION_WM_CLOSE_REQUEST)
	get_tree().quit()


func _on_maximise_button_pressed() -> void:
	if maximised:
		unmaximise()
	else:
		maximise()

func maximise():
	maximised = true
	can_resize = false
	print(get_window().size)
	last_window_size = get_window().size
	get_window().size = DisplayServer.screen_get_usable_rect().size
	get_window().position = DisplayServer.screen_get_position()
	for button in all_resize_buttons:
		button.visible = false


func unmaximise():
	maximised = false
	get_window().size = last_window_size
	get_window().mode = Window.MODE_WINDOWED
	can_resize = true
	for button in all_resize_buttons:
		button.visible = true

func _on_minimise_button_pressed() -> void:
	get_window().mode = Window.MODE_MINIMIZED


func _on_top_panel_button_down() -> void:
	if maximised:
		#get_window().position = DisplayServer.screen_get_position()
		unmaximise()
		get_window().position.y = 0
		var percent = (((DisplayServer.mouse_get_position().x-DisplayServer.screen_get_position().x)/float(DisplayServer.screen_get_size().x)))
		if percent > 0.6:
			get_window().position.x = DisplayServer.screen_get_position().x +  DisplayServer.screen_get_size().x - get_window().size.x
		elif percent < 0.4:
			get_window().position.x = DisplayServer.screen_get_position().x
		else:
			@warning_ignore("integer_division")
			get_window().position.x = DisplayServer.screen_get_position().x +  DisplayServer.screen_get_size().x/2 - get_window().size.x/2
	dragging = true
	last_mouse_pos = DisplayServer.mouse_get_position()
	mouse_drag_offset = get_window().get_mouse_position()
	get_window().start_drag()

func _on_top_panel_button_up() -> void:
	if get_window().position.y <= 5:
		maximise()
	ghost_resize_window.hide()
	ghost_resize_window.size = Vector2i(0,0)
	get_window().always_on_top = false
	dragging = false
	ghost_window_animation_tween.kill()
