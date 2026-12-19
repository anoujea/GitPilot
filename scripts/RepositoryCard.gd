extends PanelContainer

signal remove_requested(path: String)

var repository: Dictionary = {}

func _ready() -> void:
    add_theme_stylebox_override("panel", ThemeManager.panel_style(AppState.is_light_theme))

func set_repository(data: Dictionary) -> void:
    repository = data
    $Margin/Row/RemoveButton.pressed.connect(_on_remove_pressed)
    $Margin/Row/Info/RepoName.text = str(data.get("name", "未命名仓库"))
    $Margin/Row/Info/RepoPath.text = str(data.get("path", ""))
    $Margin/Row/Info/RepoState.text = "本地仓库 · Git 状态读取将在后续阶段接入"

func _on_remove_pressed() -> void:
    remove_requested.emit(str(repository.get("path", "")))
