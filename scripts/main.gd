extends Control

const BACKUP_DIR := "user://backups"
const BG := Color("#080E17")
const PANEL := Color("#111C2A")
const PANEL_2 := Color("#182638")
const LINE := Color("#26384B")
const TEXT := Color("#F2F6FA")
const MUTED := Color("#91A3B7")
const ACCENT := Color("#42D6B4")
const BLUE := Color("#55A8FF")
const WARNING := Color("#F5C46A")

var selected_folder := ""
var selected_zip := ""
var status_label: Label
var folder_label: Label
var zip_label: Label
var slot_edit: LineEdit
var backup_count_label: Label
var folder_dialog: FileDialog
var zip_dialog: FileDialog
var content: VBoxContainer
var shizuku_status_label: Label

func _ready() -> void:
    _build_ui()
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BACKUP_DIR))
    _refresh_backup_count()
    _set_status("Tudo pronto. Feche o DFL 27 antes de salvar ou restaurar.")

func _build_ui() -> void:
    var bg := ColorRect.new()
    bg.color = BG
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg)

    var scroll := ScrollContainer.new()
    scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    scroll.offset_left = 18
    scroll.offset_top = 16
    scroll.offset_right = -18
    scroll.offset_bottom = -16
    scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    add_child(scroll)

    content = VBoxContainer.new()
    content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    content.add_theme_constant_override("separation", 16)
    scroll.add_child(content)

    _build_header()
    _build_hero()
    _build_storage_card()
    _build_shizuku_card()
    _build_backup_card()
    _build_restore_card()
    _build_safety_card()
    _build_footer()

    folder_dialog = FileDialog.new()
    folder_dialog.file_mode = FileDialog.FILE_MODE_OPEN_DIR
    folder_dialog.access = FileDialog.ACCESS_FILESYSTEM
    folder_dialog.title = "Selecionar pasta da carreira"
    folder_dialog.dir_selected.connect(_on_folder_selected)
    add_child(folder_dialog)

    zip_dialog = FileDialog.new()
    zip_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
    zip_dialog.access = FileDialog.ACCESS_FILESYSTEM
    zip_dialog.filters = PackedStringArray(["*.zip ; Backup ZIP"])
    zip_dialog.title = "Selecionar backup"
    zip_dialog.file_selected.connect(_on_zip_selected)
    add_child(zip_dialog)

func _build_header() -> void:
    var row := HBoxContainer.new()
    row.alignment = BoxContainer.ALIGNMENT_CENTER
    content.add_child(row)

    var mark := PanelContainer.new()
    mark.custom_minimum_size = Vector2(54, 54)
    _panel_style(mark, ACCENT, 13)
    row.add_child(mark)
    var mark_label := Label.new()
    mark_label.text = "DFL"
    mark_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    mark_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    mark_label.add_theme_font_size_override("font_size", 20)
    mark_label.add_theme_color_override("font_color", BG)
    mark_label.add_theme_font_override("font", get_theme_default_font())
    mark.add_child(mark_label)

    var brand := VBoxContainer.new()
    brand.add_theme_constant_override("separation", 0)
    row.add_child(brand)
    var name := Label.new()
    name.text = "CAREER VAULT"
    name.add_theme_font_size_override("font_size", 17)
    name.add_theme_color_override("font_color", TEXT)
    brand.add_child(name)
    var sub := Label.new()
    sub.text = "DFL 27  •  CENTRAL DE CARREIRAS"
    sub.add_theme_font_size_override("font_size", 10)
    sub.add_theme_color_override("font_color", MUTED)
    brand.add_child(sub)

    var spacer := Control.new()
    spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    row.add_child(spacer)
    var version := Label.new()
    version.text = "MOBILE 1.2"
    version.add_theme_font_size_override("font_size", 11)
    version.add_theme_color_override("font_color", ACCENT)
    row.add_child(version)

func _build_hero() -> void:
    var hero := PanelContainer.new()
    _panel_style(hero, Color("#183044"), 20, ACCENT)
    content.add_child(hero)
    var box := VBoxContainer.new()
    box.add_theme_constant_override("separation", 10)
    hero.add_child(box)

    var eyebrow := Label.new()
    eyebrow.text = "◆  PROTEÇÃO DE PROGRESSO  ◆"
    eyebrow.add_theme_font_size_override("font_size", 10)
    eyebrow.add_theme_color_override("font_color", ACCENT)
    box.add_child(eyebrow)

    var title := Label.new()
    title.text = "Sua carreira.\nSeu legado."
    title.add_theme_font_size_override("font_size", 31)
    title.add_theme_color_override("font_color", TEXT)
    title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(title)

    var desc := Label.new()
    desc.text = "Faça backups organizados e recupere sua temporada com mais tranquilidade. Tudo em um só lugar."
    desc.add_theme_font_size_override("font_size", 13)
    desc.add_theme_color_override("font_color", Color("#C0D0DF"))
    desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    box.add_child(desc)

    var stats := HBoxContainer.new()
    stats.add_theme_constant_override("separation", 10)
    box.add_child(stats)
    var stat := _stat_tile("BACKUPS SALVOS", "0")
    backup_count_label = stat.get_node("Value")
    stats.add_child(stat)

    var stat2 := _stat_tile("ARQUIVO SEGURO", "ZIP")
    stats.add_child(stat2)

func _stat_tile(caption: String, value: String) -> PanelContainer:
    var panel := PanelContainer.new()
    panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    _panel_style(panel, Color("#102333"), 12)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 2)
    panel.add_child(col)
    var cap := Label.new()
    cap.text = caption
    cap.add_theme_font_size_override("font_size", 9)
    cap.add_theme_color_override("font_color", MUTED)
    col.add_child(cap)
    var val := Label.new()
    val.name = "Value"
    val.text = value
    val.add_theme_font_size_override("font_size", 20)
    val.add_theme_color_override("font_color", TEXT)
    col.add_child(val)
    return panel

func _build_storage_card() -> void:
    _section_heading("01", "CONECTAR CARREIRA", "Escolha a pasta da carreira ou a pasta exportada pelo Davun.")
    var card := _card()
    content.add_child(card)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 10)
    card.add_child(col)
    var label := Label.new()
    label.text = "PASTA DA CARREIRA"
    _small_label(label)
    col.add_child(label)
    folder_label = _info_label("Nenhuma pasta selecionada")
    col.add_child(folder_label)
    var btn := _button("ESCOLHER PASTA", ACCENT, BG)
    btn.pressed.connect(func(): folder_dialog.popup_centered_ratio(0.88))
    col.add_child(btn)

func _build_shizuku_card() -> void:
    _section_heading("02", "ACESSO AVANÇADO • SHIZUKU", "Conecte o Shizuku para preparar o acesso assistido às pastas Android/data e Android/obb.")
    var card := _card()
    content.add_child(card)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 10)
    card.add_child(col)

    var info := Label.new()
    info.text = "O Shizuku precisa estar iniciado no Android. Depois, autorize o Career Vault na tela do próprio Shizuku."
    info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    info.add_theme_font_size_override("font_size", 12)
    info.add_theme_color_override("font_color", Color("#C1CFDD"))
    col.add_child(info)

    shizuku_status_label = _info_label("Status: verificando integração nativa...")
    col.add_child(shizuku_status_label)

    var request := _button("CONECTAR / PEDIR PERMISSÃO", ACCENT, BG)
    request.pressed.connect(_request_shizuku)
    col.add_child(request)

    var refresh := _button("ATUALIZAR STATUS", BLUE, BG)
    refresh.pressed.connect(_refresh_shizuku)
    col.add_child(refresh)

    var open_app := _button("ABRIR APLICATIVO SHIZUKU", Color("#26384B"), TEXT)
    open_app.pressed.connect(_open_shizuku)
    col.add_child(open_app)

    var note := Label.new()
    note.text = "Importante: conceder a permissão do Shizuku não libera automaticamente os arquivos. A ponte nativa precisa estar compilada no APK para executar a leitura e a cópia com UID shell/root."
    note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    note.add_theme_font_size_override("font_size", 10)
    note.add_theme_color_override("font_color", WARNING)
    col.add_child(note)

    _refresh_shizuku()

func _get_shizuku_bridge():
    if OS.get_name() == "Android" and Engine.has_singleton("ShizukuBridge"):
        return Engine.get_singleton("ShizukuBridge")
    return null

func _refresh_shizuku() -> void:
    if shizuku_status_label == null:
        return
    var bridge = _get_shizuku_bridge()
    if bridge == null:
        shizuku_status_label.text = "Status: integração nativa ainda não compilada neste APK."
        return
    var result: String = str(bridge.getStatus())
    var permission_result := str(bridge.getLastPermissionResult())
    if permission_result == "DENIED":
        shizuku_status_label.text = "Status: pedido recusado no Shizuku. Toque em conectar para tentar novamente."
        return
    elif permission_result == "PENDING":
        shizuku_status_label.text = "Status: aguardando sua resposta na janela do Shizuku..."
        return
    elif permission_result == "REQUEST_FAILED":
        shizuku_status_label.text = "Status: não foi possível abrir o pedido de autorização."
        return
    match result:
        "GRANTED":
            shizuku_status_label.text = "Status: Shizuku conectado e permissão concedida."
        "NOT_GRANTED":
            shizuku_status_label.text = "Status: Shizuku iniciado; falta autorizar o Career Vault."
        "NOT_RUNNING":
            shizuku_status_label.text = "Status: Shizuku não está iniciado."
        _:
            shizuku_status_label.text = "Status: " + result

func _request_shizuku() -> void:
    var bridge = _get_shizuku_bridge()
    if bridge == null:
        _set_status("A ponte Shizuku precisa ser compilada e incluída no APK Android.", true)
        return
    var requested: bool = bool(bridge.requestPermission())
    if requested:
        _set_status("Pedido de autorização enviado ao Shizuku. Confirme na janela que apareceu e depois toque em Atualizar status.")
    else:
        _set_status("O Shizuku não respondeu. Abra o Shizuku, inicie o serviço e tente novamente.", true)
    _refresh_shizuku()

func _open_shizuku() -> void:
    var bridge = _get_shizuku_bridge()
    if bridge == null:
        _set_status("A integração nativa ainda não está compilada neste APK.", true)
        return
    if not bool(bridge.openShizuku()):
        _set_status("Não encontrei o aplicativo Shizuku instalado.", true)


func _build_backup_card() -> void:
    _section_heading("03", "NOVO BACKUP", "Crie um ponto de restauração antes de fazer mudanças no jogo.")
    var card := _card()
    content.add_child(card)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 10)
    card.add_child(col)
    var label := Label.new()
    label.text = "NOME DO SALVAMENTO"
    _small_label(label)
    col.add_child(label)
    slot_edit = LineEdit.new()
    slot_edit.text = "Minha carreira"
    slot_edit.placeholder_text = "Ex.: Temporada 2027"
    slot_edit.custom_minimum_size.y = 50
    slot_edit.add_theme_font_size_override("font_size", 14)
    _input_style(slot_edit)
    col.add_child(slot_edit)
    var btn := _button("CRIAR BACKUP ZIP", ACCENT, BG)
    btn.pressed.connect(_create_backup)
    col.add_child(btn)

func _build_restore_card() -> void:
    _section_heading("04", "RESTAURAR TEMPORADA", "Recupere uma cópia salva na pasta de destino selecionada.")
    var card := _card()
    content.add_child(card)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 10)
    card.add_child(col)
    var label := Label.new()
    label.text = "ARQUIVO DE BACKUP"
    _small_label(label)
    col.add_child(label)
    zip_label = _info_label("Nenhum arquivo ZIP selecionado")
    col.add_child(zip_label)
    var choose := _button("LOCALIZAR BACKUP ZIP", BLUE, BG)
    choose.pressed.connect(func(): zip_dialog.popup_centered_ratio(0.88))
    col.add_child(choose)
    var restore := _button("RESTAURAR ARQUIVOS", Color("#F5C46A"), BG)
    restore.pressed.connect(_restore_backup)
    col.add_child(restore)

func _build_safety_card() -> void:
    _section_heading("05", "PROTEÇÃO E CUIDADOS", "Boas práticas para manter seus arquivos protegidos.")
    var card := _card()
    content.add_child(card)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 8)
    card.add_child(col)
    _bullet(col, "Feche o DFL 27 antes de qualquer operação.")
    _bullet(col, "Faça um backup antes de restaurar outro.")
    _bullet(col, "Use a pasta exportada pelo Davun se Android/data estiver bloqueada.")
    _bullet(col, "A restauração pode substituir arquivos com o mesmo nome.")

func _build_footer() -> void:
    var card := PanelContainer.new()
    _panel_style(card, Color("#101A26"), 14)
    content.add_child(card)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 6)
    card.add_child(col)
    var heading := Label.new()
    heading.text = "●  STATUS DA CENTRAL"
    _small_label(heading)
    col.add_child(heading)
    status_label = Label.new()
    status_label.text = "Inicializando..."
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.add_theme_color_override("font_color", ACCENT)
    status_label.add_theme_font_size_override("font_size", 12)
    col.add_child(status_label)
    var foot := Label.new()
    foot.text = "DFL 27 CAREER VAULT  •  SEUS BACKUPS, SOB SEU CONTROLE"
    foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    foot.add_theme_font_size_override("font_size", 9)
    foot.add_theme_color_override("font_color", MUTED)
    content.add_child(foot)

func _section_heading(number: String, title: String, subtitle: String) -> void:
    var row := HBoxContainer.new()
    row.add_theme_constant_override("separation", 10)
    content.add_child(row)
    var n := Label.new()
    n.text = number
    n.add_theme_font_size_override("font_size", 12)
    n.add_theme_color_override("font_color", ACCENT)
    row.add_child(n)
    var col := VBoxContainer.new()
    col.add_theme_constant_override("separation", 1)
    row.add_child(col)
    var t := Label.new()
    t.text = title
    t.add_theme_font_size_override("font_size", 15)
    t.add_theme_color_override("font_color", TEXT)
    col.add_child(t)
    var s := Label.new()
    s.text = subtitle
    s.add_theme_font_size_override("font_size", 11)
    s.add_theme_color_override("font_color", MUTED)
    s.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    col.add_child(s)

func _card() -> PanelContainer:
    var panel := PanelContainer.new()
    _panel_style(panel, PANEL, 16)
    return panel

func _panel_style(panel: Control, color: Color, radius: int, border_color: Color = LINE) -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = color
    style.set_corner_radius_all(radius)
    style.set_border_width_all(1)
    style.border_color = border_color
    style.content_margin_left = 16
    style.content_margin_right = 16
    style.content_margin_top = 15
    style.content_margin_bottom = 15
    panel.add_theme_stylebox_override("panel", style)

func _button(text: String, color: Color, text_color: Color) -> Button:
    var button := Button.new()
    button.text = text
    button.custom_minimum_size.y = 58
    button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    button.add_theme_font_size_override("font_size", 14)
    button.add_theme_color_override("font_color", text_color)
    button.add_theme_color_override("font_hover_color", text_color)
    button.add_theme_color_override("font_pressed_color", text_color)
    var normal := StyleBoxFlat.new()
    normal.bg_color = color
    normal.set_corner_radius_all(11)
    normal.content_margin_top = 10
    normal.content_margin_bottom = 10
    normal.content_margin_left = 12
    normal.content_margin_right = 12
    var hover := normal.duplicate()
    hover.bg_color = color.lightened(0.10)
    var pressed := normal.duplicate()
    pressed.bg_color = color.darkened(0.12)
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", pressed)
    return button

func _input_style(input: LineEdit) -> void:
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#0D1722")
    style.set_corner_radius_all(9)
    style.set_border_width_all(1)
    style.border_color = LINE
    style.content_margin_left = 12
    style.content_margin_right = 12
    input.add_theme_stylebox_override("normal", style)
    input.add_theme_stylebox_override("focus", style)

func _small_label(label: Label) -> void:
    label.add_theme_font_size_override("font_size", 10)
    label.add_theme_color_override("font_color", MUTED)

func _info_label(value: String) -> Label:
    var label := Label.new()
    label.text = value
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.add_theme_font_size_override("font_size", 12)
    label.add_theme_color_override("font_color", Color("#D5E0EB"))
    return label

func _bullet(parent: VBoxContainer, value: String) -> void:
    var label := Label.new()
    label.text = "•  " + value
    label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    label.add_theme_font_size_override("font_size", 12)
    label.add_theme_color_override("font_color", Color("#C1CFDD"))
    parent.add_child(label)

func _on_folder_selected(path: String) -> void:
    selected_folder = path
    folder_label.text = path
    _set_status("Pasta de origem selecionada.")

func _on_zip_selected(path: String) -> void:
    selected_zip = path
    zip_label.text = path
    _set_status("Arquivo de backup selecionado.")

func _create_backup() -> void:
    if selected_folder.is_empty():
        _set_status("Selecione primeiro a pasta da carreira.", true)
        return
    var root := DirAccess.open(selected_folder)
    if root == null:
        _set_status("Sem acesso à pasta. Verifique as permissões do Android.", true)
        return
    var slot := _safe_name(slot_edit.text.strip_edges())
    if slot.is_empty():
        slot = "Carreira_DFL27"
    var stamp := Time.get_datetime_string_from_system().replace(":", "-").replace(" ", "_")
    var output := BACKUP_DIR.path_join(slot + "_" + stamp + ".zip")
    var packer := ZIPPacker.new()
    var err := packer.open(output)
    if err != OK:
        _set_status("Não foi possível criar o ZIP: " + error_string(err), true)
        return
    var count := _zip_directory(packer, selected_folder, "")
    packer.close()
    if count <= 0:
        DirAccess.remove_absolute(ProjectSettings.globalize_path(output))
        _set_status("Nenhum arquivo foi encontrado na pasta.", true)
        return
    _refresh_backup_count()
    _set_status("Backup criado com sucesso. " + str(count) + " arquivo(s) incluído(s).")

func _zip_directory(packer: ZIPPacker, folder: String, prefix: String) -> int:
    var dir := DirAccess.open(folder)
    if dir == null:
        return 0
    var total := 0
    dir.list_dir_begin()
    var item := dir.get_next()
    while item != "":
        if item != "." and item != "..":
            var full := folder.path_join(item)
            var relative := prefix.path_join(item) if not prefix.is_empty() else item
            if dir.current_is_dir():
                total += _zip_directory(packer, full, relative)
            else:
                var file := FileAccess.open(full, FileAccess.READ)
                if file != null:
                    if packer.start_file(relative) == OK:
                        packer.write_file(file.get_buffer(file.get_length()))
                        packer.close_file()
                        total += 1
                    file.close()
        item = dir.get_next()
    dir.list_dir_end()
    return total

func _restore_backup() -> void:
    if selected_zip.is_empty():
        _set_status("Selecione um arquivo ZIP primeiro.", true)
        return
    if selected_folder.is_empty():
        _set_status("Selecione a pasta de destino primeiro.", true)
        return
    var reader := ZIPReader.new()
    var err := reader.open(selected_zip)
    if err != OK:
        _set_status("Não foi possível abrir o backup ZIP.", true)
        return
    var restored := 0
    for name in reader.get_files():
        # ZIP paths are untrusted: reject absolute paths, Windows separators,
        # drive prefixes and any parent-directory component.
        var normalized_name := name.replace("\\", "/")
        var components := normalized_name.split("/", false)
        var unsafe := normalized_name.is_empty() or normalized_name.begins_with("/")
        unsafe = unsafe or normalized_name.contains(":") or name.begins_with("\\")
        for component in components:
            if component == ".." or component == ".":
                unsafe = true
                break
        if unsafe or normalized_name.ends_with("/"):
            continue
        var destination := selected_folder.path_join(normalized_name)
        DirAccess.make_dir_recursive_absolute(destination.get_base_dir())
        var data := reader.read_file(name)
        # Empty files are valid backup contents and must also be restored.
        var file := FileAccess.open(destination, FileAccess.WRITE)
        if file != null:
            file.store_buffer(data)
            file.close()
            restored += 1
    reader.close()
    _set_status("Restauração finalizada: " + str(restored) + " arquivo(s). Verifique no jogo.")

func _safe_name(value: String) -> String:
    var result := ""
    for i in range(value.length()):
        var ch := value.substr(i, 1)
        if ch.is_valid_identifier() or ch == " " or ch == "-" or ch == "_":
            result += ch
    return result.strip_edges().replace(" ", "_")

func _refresh_backup_count() -> void:
    if backup_count_label == null:
        return
    var dir := DirAccess.open(BACKUP_DIR)
    var count := 0
    if dir != null:
        dir.list_dir_begin()
        var name := dir.get_next()
        while name != "":
            if not dir.current_is_dir() and name.to_lower().ends_with(".zip"):
                count += 1
            name = dir.get_next()
        dir.list_dir_end()
    backup_count_label.text = str(count)

func _set_status(message: String, is_error := false) -> void:
    if status_label != null:
        status_label.text = message
        status_label.add_theme_color_override("font_color", Color("#FF9292") if is_error else ACCENT)
