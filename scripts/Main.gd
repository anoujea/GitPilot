extends Control

const REPO_CARD_SCENE := preload("res://scenes/RepositoryCard.tscn")

var status_label: Label
var repo_list: VBoxContainer
var path_input: LineEdit
var theme_toggle: CheckButton
var github_status: Label
var github_token := ""
var github_user := ""
var http: HTTPRequest
var picker_window: Window
var picker_path: LineEdit
var picker_list: VBoxContainer
var picker_status: Label
var settings_window: Window
var font_size_slider: HSlider

func _ready() -> void:
    AppState.repositories_changed.connect(_refresh_repositories)
    AppState.theme_changed.connect(_apply_theme)
    _build_ui()
    _apply_theme()
    _refresh_repositories()

func _build_ui() -> void:
    for child in get_children():
        child.queue_free()
    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    add_child(scroll)
    var margin := MarginContainer.new()
    margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    margin.add_theme_constant_override("margin_left", 20)
    margin.add_theme_constant_override("margin_right", 20)
    margin.add_theme_constant_override("margin_top", 28)
    margin.add_theme_constant_override("margin_bottom", 24)
    scroll.add_child(margin)
    var content := VBoxContainer.new()
    content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content.add_theme_constant_override("separation", 18)
    margin.add_child(content)

    var header := HBoxContainer.new()
    header.alignment = BoxContainer.ALIGNMENT_CENTER
    content.add_child(header)
    var brand := VBoxContainer.new()
    brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    header.add_child(brand)
    var title := Label.new()
    title.text = "码盒"
    title.add_theme_font_size_override("font_size", 34)
    brand.add_child(title)
    var subtitle := Label.new()
    subtitle.text = "GitPilot  ·  图形化 Git 工作台"
    subtitle.add_theme_font_size_override("font_size", 13)
    subtitle.add_theme_color_override("font_color", Color("#8491a6"))
    brand.add_child(subtitle)
    var settings_button := _button("设置", false)
    settings_button.custom_minimum_size = Vector2(88, 46)
    settings_button.pressed.connect(_open_settings)
    header.add_child(settings_button)

    var hero := _panel()
    content.add_child(hero)
    var hero_box := VBoxContainer.new()
    hero_box.add_theme_constant_override("separation", 6)
    hero.add_child(hero_box)
    var hero_title := Label.new()
    hero_title.text = "仓库工作台"
    hero_title.add_theme_font_size_override("font_size", 19)
    hero_box.add_child(hero_title)
    var hero_text := Label.new()
    hero_text.text = "集中管理本地项目，连接 GitHub 后即可开始协作。"
    hero_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hero_text.add_theme_font_size_override("font_size", 13)
    hero_text.add_theme_color_override("font_color", Color("#8491a6"))
    hero_box.add_child(hero_text)

    var github_button := _button("连接 GitHub", true)
    github_button.custom_minimum_size.y = 54
    github_button.pressed.connect(_open_github)
    content.add_child(github_button)
    github_status = Label.new()
    github_status.text = "尚未连接 GitHub"
    github_status.add_theme_font_size_override("font_size", 12)
    github_status.add_theme_color_override("font_color", Color("#8491a6"))
    content.add_child(github_status)

    var section := HBoxContainer.new()
    content.add_child(section)
    var section_title := Label.new()
    section_title.text = "本地仓库"
    section_title.add_theme_font_size_override("font_size", 21)
    section_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    section.add_child(section_title)
    var count := Label.new()
    count.text = "阶段 1"
    count.add_theme_color_override("font_color", Color("#8491a6"))
    section.add_child(count)

    var add_panel := _panel()
    content.add_child(add_panel)
    var add_box := VBoxContainer.new()
    add_box.add_theme_constant_override("separation", 10)
    add_panel.add_child(add_box)
    path_input = LineEdit.new()
    path_input.placeholder_text = "输入本地 Git 仓库目录路径"
    path_input.custom_minimum_size.y = 50
    path_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    add_box.add_child(path_input)
    var actions := HBoxContainer.new()
    actions.add_theme_constant_override("separation", 10)
    add_box.add_child(actions)
    var browse := _button("浏览目录", false)
    browse.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    browse.custom_minimum_size.y = 48
    browse.pressed.connect(_open_picker)
    actions.add_child(browse)
    var add := _button("添加仓库", true)
    add.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    add.custom_minimum_size.y = 48
    add.pressed.connect(func(): _register_repository(path_input.text.strip_edges()))
    actions.add_child(add)

    status_label = Label.new()
    status_label.text = "提示：本阶段可登记本地 Git 仓库目录。"
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.add_theme_font_size_override("font_size", 12)
    content.add_child(status_label)
    repo_list = VBoxContainer.new()
    repo_list.add_theme_constant_override("separation", 12)
    content.add_child(repo_list)

    http = HTTPRequest.new()
    http.timeout = 20.0
    add_child(http)
    http.request_completed.connect(_on_github_response)
    _build_picker()
    _build_settings()

func _panel() -> PanelContainer:
    var panel := PanelContainer.new()
    panel.add_theme_stylebox_override("panel", ThemeManager.panel_style(AppState.is_light_theme))
    var pad := MarginContainer.new()
    pad.add_theme_constant_override("margin_left", 16)
    pad.add_theme_constant_override("margin_right", 16)
    pad.add_theme_constant_override("margin_top", 14)
    pad.add_theme_constant_override("margin_bottom", 14)
    panel.add_child(pad)
    return panel

func _button(label: String, primary: bool) -> Button:
    var button := Button.new()
    button.text = label
    button.custom_minimum_size.y = 44
    button.add_theme_stylebox_override("normal", ThemeManager.button_style(primary, AppState.is_light_theme, false))
    button.add_theme_stylebox_override("hover", ThemeManager.button_style(primary, AppState.is_light_theme, true))
    button.add_theme_stylebox_override("pressed", ThemeManager.button_style(primary, AppState.is_light_theme, true))
    button.add_theme_color_override("font_color", Color.WHITE if primary else ThemeManager.text_color(AppState.is_light_theme))
    button.add_theme_color_override("font_hover_color", Color.WHITE if primary else ThemeManager.text_color(AppState.is_light_theme))
    button.add_theme_font_size_override("font_size", int(15 * AppState.font_scale))
    return button

func _build_picker() -> void:
    picker_window = Window.new()
    picker_window.title = "选择仓库目录"
    picker_window.size = Vector2i(430, 620)
    picker_window.min_size = Vector2i(320, 420)
    picker_window.transient = true
    add_child(picker_window)
    var outer := MarginContainer.new()
    outer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    outer.add_theme_constant_override("margin_left", 14)
    outer.add_theme_constant_override("margin_right", 14)
    outer.add_theme_constant_override("margin_top", 14)
    outer.add_theme_constant_override("margin_bottom", 14)
    picker_window.add_child(outer)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 10)
    outer.add_child(box)
    var title := Label.new()
    title.text = "浏览文件夹"
    title.add_theme_font_size_override("font_size", 20)
    box.add_child(title)
    picker_path = LineEdit.new()
    picker_path.placeholder_text = "输入目录绝对路径"
    box.add_child(picker_path)
    var nav := HBoxContainer.new()
    box.add_child(nav)
    var up := _button("上一级", false)
    up.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    up.pressed.connect(_picker_up)
    nav.add_child(up)
    var refresh := _button("打开路径", false)
    refresh.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    refresh.pressed.connect(_picker_refresh)
    nav.add_child(refresh)
    picker_status = Label.new()
    picker_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(picker_status)
    var list_scroll := ScrollContainer.new()
    list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
    list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    box.add_child(list_scroll)
    picker_list = VBoxContainer.new()
    picker_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list_scroll.add_child(picker_list)
    var choose := _button("选择当前目录", true)
    choose.pressed.connect(func():
        path_input.text = picker_path.text.strip_edges()
        picker_window.hide()
    )
    box.add_child(choose)
    picker_window.close_requested.connect(func(): picker_window.hide())

func _open_picker() -> void:
    if picker_path.text.is_empty():
        picker_path.text = "/storage/emulated/0" if OS.get_name() == "Android" else OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
    _picker_refresh()
    picker_window.popup_centered()

func _picker_refresh() -> void:
    var current := picker_path.text.strip_edges()
    for child in picker_list.get_children():
        child.queue_free()
    if current.is_empty() or not DirAccess.dir_exists_absolute(current):
        picker_status.text = "无法访问此目录。Android 受系统存储授权限制时，请先在文件管理器中确认目录权限。"
        return
    var dirs := DirAccess.get_directories_at(current)
    dirs.sort()
    picker_status.text = "%s  ·  %d 个子目录" % [current, dirs.size()]
    for dirname in dirs:
        var item := _button("📁  " + dirname, false)
        item.alignment = HORIZONTAL_ALIGNMENT_LEFT
        item.pressed.connect(func():
            picker_path.text = current.path_join(dirname)
            _picker_refresh()
        )
        picker_list.add_child(item)

func _picker_up() -> void:
    var current := picker_path.text.strip_edges().trim_suffix("/")
    if current.is_empty() or current == "/":
        return
    picker_path.text = current.get_base_dir()
    _picker_refresh()

func _build_settings() -> void:
    settings_window = Window.new()
    settings_window.title = "设置"
    settings_window.size = Vector2i(390, 360)
    settings_window.min_size = Vector2i(320, 300)
    settings_window.transient = true
    add_child(settings_window)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 18)
    margin.add_theme_constant_override("margin_right", 18)
    margin.add_theme_constant_override("margin_top", 18)
    margin.add_theme_constant_override("margin_bottom", 18)
    settings_window.add_child(margin)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 16)
    margin.add_child(box)
    var heading := Label.new()
    heading.text = "外观与显示"
    heading.add_theme_font_size_override("font_size", 21)
    box.add_child(heading)
    theme_toggle = CheckButton.new()
    theme_toggle.text = "使用亮色主题"
    theme_toggle.button_pressed = AppState.is_light_theme
    theme_toggle.toggled.connect(func(value: bool): AppState.set_theme_light(value))
    box.add_child(theme_toggle)
    var font_label := Label.new()
    font_label.text = "界面字体大小"
    box.add_child(font_label)
    font_size_slider = HSlider.new()
    font_size_slider.min_value = 0.85
    font_size_slider.max_value = 1.3
    font_size_slider.step = 0.05
    font_size_slider.value = AppState.font_scale
    font_size_slider.value_changed.connect(_on_font_scale_changed)
    box.add_child(font_size_slider)
    var hint := Label.new()
    hint.text = "主题与字体设置保存在本机，不包含任何账号密钥。"
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint.add_theme_color_override("font_color", Color("#8491a6"))
    box.add_child(hint)
    var close := _button("完成", true)
    close.pressed.connect(func(): settings_window.hide())
    box.add_child(close)
    settings_window.close_requested.connect(func(): settings_window.hide())

func _open_settings() -> void:
    settings_window.popup_centered()

func _on_font_scale_changed(value: float) -> void:
    AppState.font_scale = value
    AppState.save_preferences()
    _apply_theme()

func _open_github() -> void:
    var win := Window.new()
    win.title = "连接 GitHub"
    win.size = Vector2i(420, 360)
    win.min_size = Vector2i(320, 300)
    win.transient = true
    add_child(win)
    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 18)
    margin.add_theme_constant_override("margin_right", 18)
    margin.add_theme_constant_override("margin_top", 18)
    margin.add_theme_constant_override("margin_bottom", 18)
    win.add_child(margin)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 12)
    margin.add_child(box)
    var title := Label.new()
    title.text = "使用 Personal Access Token"
    title.add_theme_font_size_override("font_size", 19)
    box.add_child(title)
    var hint := Label.new()
    hint.text = "令牌仅用于本次运行期间验证身份，不会写入磁盘。请勿把令牌发送给他人。"
    hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    hint.add_theme_color_override("font_color", Color("#8491a6"))
    box.add_child(hint)
    var token_input := LineEdit.new()
    token_input.placeholder_text = "github_pat_..."
    token_input.secret = true
    box.add_child(token_input)
    var result := Label.new()
    result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(result)
    var connect_button := _button("验证并连接", true)
    connect_button.pressed.connect(func():
        var token := token_input.text.strip_edges()
        if token.is_empty():
            result.text = "请先输入 GitHub Token。"
            return
        github_token = token
        result.text = "正在验证 GitHub 账号…"
        var headers := PackedStringArray([
            "Accept: application/vnd.github+json",
            "Authorization: Bearer " + token,
            "X-GitHub-Api-Version: 2022-11-28",
            "User-Agent: GitPilot"
        ])
        var err := http.request("https://api.github.com/user", headers, HTTPClient.METHOD_GET)
        if err != OK:
            github_token = ""
            result.text = "无法发起网络请求，错误代码：" + str(err)
    )
    box.add_child(connect_button)
    var close := _button("关闭", false)
    close.pressed.connect(func(): win.queue_free())
    box.add_child(close)
    win.close_requested.connect(func(): win.queue_free())
    win.popup_centered()

func _on_github_response(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
    if result != HTTPRequest.RESULT_SUCCESS:
        github_token = ""
        github_status.text = "GitHub 网络连接失败，请检查网络后重试。"
        return
    var parsed = JSON.parse_string(body.get_string_from_utf8())
    if response_code == 200 and parsed is Dictionary:
        github_user = str(parsed.get("login", ""))
        github_status.text = "已连接 GitHub · @" + github_user + "（令牌仅保存在内存）"
        github_status.add_theme_color_override("font_color", Color("#16a36a"))
    else:
        github_token = ""
        github_status.text = "GitHub 验证失败（HTTP %d），请检查 Token 权限。" % response_code

func _register_repository(path: String) -> void:
    if path.is_empty():
        _set_status("请先输入或选择仓库目录。", true)
        return
    if not DirAccess.dir_exists_absolute(path):
        _set_status("目录不存在或当前应用无权访问。Android 需要系统目录授权后才能访问共享存储。", true)
        return
    var git_dir := path.path_join(".git")
    if not DirAccess.dir_exists_absolute(git_dir) and not FileAccess.file_exists(git_dir):
        _set_status("此目录没有找到 .git，请选择一个 Git 仓库。", true)
        return
    AppState.add_repository(path)
    path_input.clear()
    _set_status("仓库已添加。当前阶段暂不读取 Git 分支和同步状态。", false)

func _refresh_repositories() -> void:
    if not is_instance_valid(repo_list):
        return
    for child in repo_list.get_children():
        child.queue_free()
    if AppState.repositories.is_empty():
        var empty_panel := _panel()
        repo_list.add_child(empty_panel)
        var empty := Label.new()
        empty.text = "还没有本地仓库\n添加一个包含 .git 的目录即可开始。"
        empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        empty.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        empty.custom_minimum_size.y = 132
        empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
        empty.add_theme_color_override("font_color", Color("#8491a6"))
        empty_panel.get_child(0).add_child(empty)
        return
    for repo in AppState.repositories:
        var card = REPO_CARD_SCENE.instantiate()
        repo_list.add_child(card)
        card.set_repository(repo)
        card.remove_requested.connect(_on_remove_repository)

func _on_remove_repository(path: String) -> void:
    AppState.remove_repository(path)
    _set_status("已从列表移除。不会删除磁盘上的仓库文件。", false)

func _apply_theme() -> void:
    theme = ThemeManager.build(AppState.is_light_theme, AppState.font_scale)
    RenderingServer.set_default_clear_color(ThemeManager.background_color(AppState.is_light_theme))
    if is_instance_valid(theme_toggle):
        theme_toggle.button_pressed = AppState.is_light_theme
    if is_instance_valid(repo_list):
        _refresh_repositories()

func _set_status(message: String, is_error: bool) -> void:
    if not is_instance_valid(status_label):
        return
    status_label.text = message
    status_label.add_theme_color_override("font_color", Color("#d95757") if is_error else Color("#15966a"))

