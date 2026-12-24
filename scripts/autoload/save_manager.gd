extends Node

const SAVE_PATH := "user://operacao_expediente_save.json"
const BACKUP_PATH := "user://operacao_expediente_save_backup.json"
var autosave_elapsed := 0.0
var save_in_progress := false
var last_save_text := ""

func _process(delta: float) -> void:
    autosave_elapsed += delta
    if autosave_elapsed >= 20.0:
        autosave_elapsed = 0.0
        save_game()

func save_game() -> bool:
    if save_in_progress or not GameState.initialized:
        return false
    save_in_progress = true
    var data: Dictionary = GameState.save_data()
    var encoded: String = JSON.stringify(data, "	")
    if FileAccess.file_exists(SAVE_PATH):
        var old_text: String = FileAccess.get_file_as_string(SAVE_PATH)
        if not old_text.is_empty():
            var backup := FileAccess.open(BACKUP_PATH, FileAccess.WRITE)
            if backup != null:
                backup.store_string(old_text)
                backup.close()
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file == null:
        push_error("Não foi possível gravar o save: %s" % FileAccess.get_open_error())
        save_in_progress = false
        return false
    file.store_string(encoded)
    file.close()
    last_save_text = Time.get_datetime_string_from_system()
    save_in_progress = false
    return true

func load_game() -> bool:
    if not FileAccess.file_exists(SAVE_PATH):
        return false
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
    if not parsed is Dictionary:
        push_warning("Save principal inválido; tentando backup.")
        return _load_backup()
    var loaded: bool = GameState.apply_save_data(parsed)
    if loaded:
        GameState.add_log("Save carregado com sucesso.")
        return true
    push_warning("Versão do save incompatível; iniciando nova campanha.")
    return false

func _load_backup() -> bool:
    if not FileAccess.file_exists(BACKUP_PATH):
        return false
    var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(BACKUP_PATH))
    if parsed is Dictionary and GameState.apply_save_data(parsed):
        GameState.notify("Save recuperado", "O arquivo principal estava inválido. Um backup foi carregado.", "warning")
        return true
    return false

func delete_save() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
    if FileAccess.file_exists(BACKUP_PATH):
        DirAccess.remove_absolute(ProjectSettings.globalize_path(BACKUP_PATH))

func _notification(what: int) -> void:
    if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
        save_game()
