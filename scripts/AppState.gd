extends Node

signal repositories_changed
signal theme_changed

const DATA_PATH := "user://repositories.json"
const PREFS_PATH := "user://preferences.cfg"

var repositories: Array[Dictionary] = []
var is_light_theme := false
var font_scale := 1.0

func _ready() -> void:
    load_preferences()
    load_repositories()

func add_repository(path: String) -> bool:
    var clean_path := path.strip_edges().trim_suffix("/")
    if clean_path.is_empty():
        return false
    for repo in repositories:
        if str(repo.get("path", "")) == clean_path:
            return true
    repositories.append({
        "name": clean_path.get_file() if not clean_path.get_file().is_empty() else clean_path,
        "path": clean_path,
        "last_opened": Time.get_datetime_string_from_system()
    })
    save_repositories()
    repositories_changed.emit()
    return true

func remove_repository(path: String) -> void:
    for i in range(repositories.size() - 1, -1, -1):
        if str(repositories[i].get("path", "")) == path:
            repositories.remove_at(i)
    save_repositories()
    repositories_changed.emit()

func set_theme_light(enabled: bool) -> void:
    is_light_theme = enabled
    save_preferences()
    theme_changed.emit()

func load_preferences() -> void:
    var config := ConfigFile.new()
    if config.load(PREFS_PATH) != OK:
        return
    is_light_theme = bool(config.get_value("appearance", "light_theme", false))
    font_scale = clampf(float(config.get_value("appearance", "font_scale", 1.0)), 0.85, 1.3)

func save_preferences() -> void:
    var config := ConfigFile.new()
    config.set_value("appearance", "light_theme", is_light_theme)
    config.set_value("appearance", "font_scale", font_scale)
    var err := config.save(PREFS_PATH)
    if err != OK:
        push_warning("无法保存外观设置，错误代码：" + str(err))

func load_repositories() -> void:
    repositories.clear()
    if not FileAccess.file_exists(DATA_PATH):
        repositories_changed.emit()
        return
    var file := FileAccess.open(DATA_PATH, FileAccess.READ)
    if file == null:
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if parsed is Array:
        for item in parsed:
            if item is Dictionary:
                repositories.append(item)
    repositories_changed.emit()

func save_repositories() -> void:
    var file := FileAccess.open(DATA_PATH, FileAccess.WRITE)
    if file == null:
        push_warning("无法保存仓库列表：" + str(FileAccess.get_open_error()))
        return
    file.store_string(JSON.stringify(repositories, "\t"))
