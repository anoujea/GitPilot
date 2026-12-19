extends Control

const REPO_CARD_SCENE := preload("res://scenes/RepositoryCard.tscn")

@onready var subtitle_label: Label = $SafeArea/Content/Header/Brand/SubtitleLabel
@onready var repo_list: VBoxContainer = $SafeArea/Content/RepositoryScroll/RepositoryList
@onready var path_input: LineEdit = $SafeArea/Content/AddPanel/AddContent/PathInput
@onready var status_label: Label = $SafeArea/Content/StatusLabel
@onready var theme_toggle: CheckButton = $SafeArea/Content/Header/ThemeToggle
@onready var folder_dialog: FileDialog = $FolderDialog

func _ready() -> void:
    AppState.repositories_changed.connect(_refresh_repositories)
    AppState.theme_changed.connect(_apply_theme)
    theme_toggle.button_pressed = AppState.is_light_theme
    theme_toggle.toggled.connect(_on_theme_toggled)
    _connect_button("SafeArea/Content/QuickActions/GitHubButton", _on_github_button_pressed)
    _connect_button("SafeArea/Content/QuickActions/SettingsButton", _on_settings_button_pressed)
    _connect_button("SafeArea/Content/AddPanel/AddContent/AddButtons/BrowseButton", _on_browse_pressed)
    _connect_button("SafeArea/Content/AddPanel/AddContent/AddButtons/AddButton", _on_add_path_pressed)
    folder_dialog.dir_selected.connect(_on_folder_selected)
    _apply_theme()
    _refresh_repositories()

func _connect_button(node_path: String, callback: Callable) -> void:
    var target := get_node_or_null(node_path) as Button
    if target == null:
        push_warning("主界面缺少按钮节点：" + node_path)
        return
    if not target.pressed.is_connected(callback):
        target.pressed.connect(callback)

func _on_add_path_pressed() -> void:
    _register_repository(path_input.text.strip_edges())

func _on_browse_pressed() -> void:
    folder_dialog.popup_centered_ratio(0.85)

func _on_folder_selected(path: String) -> void:
    path_input.text = path
    _register_repository(path)

func _register_repository(path: String) -> void:
    if path.is_empty():
        _set_status("请先输入或选择仓库目录。", true)
        return
    if not DirAccess.dir_exists_absolute(path):
        _set_status("目录不存在，或当前应用无权访问该目录。", true)
        return
    var git_dir := path.path_join(".git")
    if not DirAccess.dir_exists_absolute(git_dir) and not FileAccess.file_exists(git_dir):
        _set_status("此目录没有找到 .git。请先选择一个 Git 仓库。", true)
        return
    AppState.add_repository(path)
    path_input.clear()
    _set_status("已添加本地仓库。阶段 1 暂不读取 Git 状态。", false)

func _refresh_repositories() -> void:
    for child in repo_list.get_children():
        child.queue_free()
    if AppState.repositories.is_empty():
        var empty := Label.new()
        empty.text = "还没有本地仓库\n添加一个包含 .git 的目录即可开始。"
        empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        empty.custom_minimum_size.y = 130
        empty.add_theme_color_override("font_color", Color("#93a2ba"))
        repo_list.add_child(empty)
        return
    for repo in AppState.repositories:
        var card = REPO_CARD_SCENE.instantiate()
        repo_list.add_child(card)
        card.set_repository(repo)
        card.remove_requested.connect(_on_remove_repository)

func _on_remove_repository(path: String) -> void:
    AppState.remove_repository(path)
    _set_status("已从列表移除。不会删除磁盘上的仓库文件。", false)

func _on_theme_toggled(enabled: bool) -> void:
    AppState.set_theme_light(enabled)

func _apply_theme() -> void:
    theme = ThemeManager.build(AppState.is_light_theme)
    var bg := Color("#f3f5f9") if AppState.is_light_theme else Color("#090e19")
    var muted := Color("#68758b") if AppState.is_light_theme else Color("#93a2ba")
    RenderingServer.set_default_clear_color(bg)
    subtitle_label.add_theme_color_override("font_color", muted)
    status_label.add_theme_color_override("font_color", muted)

func _set_status(message: String, error: bool) -> void:
    status_label.text = message
    status_label.add_theme_color_override("font_color", Color("#e05b65") if error else (Color("#16865c") if AppState.is_light_theme else Color("#70d6a6")))

func _on_github_button_pressed() -> void:
    _set_status("GitHub 登录将在阶段 2 接入。", false)

func _on_settings_button_pressed() -> void:
    _set_status("设置页面将在后续阶段完善。", false)
