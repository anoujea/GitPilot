extends PanelContainer

signal remove_requested(path: String)

var repository: Dictionary = {}

func set_repository(data: Dictionary) -> void:
    repository = data
    %RemoveButton.pressed.connect(_on_remove_pressed)
    %RepoName.text = str(data.get("name", "未命名仓库"))
    %RepoPath.text = str(data.get("path", ""))
    %RepoState.text = "本地仓库 · Git 状态读取将在后续阶段接入"

func _on_remove_pressed() -> void:
    remove_requested.emit(str(repository.get("path", "")))
