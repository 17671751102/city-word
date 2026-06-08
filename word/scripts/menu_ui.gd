extends CanvasLayer

## 菜单是否打开
var is_menu_open: bool = false

@onready var menu_panel: ColorRect = $MenuPanel
@onready var about_dialog: AcceptDialog = $AboutDialog

func _ready() -> void:
	# 确保菜单在暂停时也能接收输入
	process_mode = Node.PROCESS_MODE_ALWAYS
	# 初始隐藏菜单
	menu_panel.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		toggle_menu()

func toggle_menu() -> void:
	is_menu_open = not is_menu_open
	
	if is_menu_open:
		_open_menu()
	else:
		_close_menu()

func _open_menu() -> void:
	# 暂停场景（物理、_process 停止，菜单本身除外）
	get_tree().paused = true
	menu_panel.visible = true
	# 恢复鼠标可见
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _close_menu() -> void:
	get_tree().paused = false
	menu_panel.visible = false

func _on_exit_button_pressed() -> void:
	get_tree().quit()

func _on_about_button_pressed() -> void:
	about_dialog.popup_centered()
