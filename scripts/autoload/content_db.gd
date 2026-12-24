extends Node

const CATALOG_FILES := {
    "machines": "res://data/machines.json",
    "products": "res://data/products.json",
    "staff_roles": "res://data/staff_roles.json",
    "research": "res://data/research.json",
    "contracts": "res://data/contracts.json",
    "events": "res://data/events.json",
    "materials": "res://data/materials.json",
    "achievements": "res://data/achievements.json"
}

var catalogs: Dictionary = {}

func _ready() -> void:
    reload_catalogs()

func reload_catalogs() -> void:
    catalogs.clear()
    for catalog_name: String in CATALOG_FILES:
        var path: String = CATALOG_FILES[catalog_name]
        if not FileAccess.file_exists(path):
            push_error("Catálogo ausente: %s" % path)
            catalogs[catalog_name] = []
            continue
        var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
        if parsed is Array:
            catalogs[catalog_name] = parsed
        else:
            push_error("Catálogo inválido: %s" % path)
            catalogs[catalog_name] = []

func get_items(catalog_name: String) -> Array:
    return catalogs.get(catalog_name, []).duplicate(true)

func get_item(catalog_name: String, item_id: String) -> Dictionary:
    for item: Dictionary in catalogs.get(catalog_name, []):
        if str(item.get("id", "")) == item_id:
            return item.duplicate(true)
    return {}

func has_item(catalog_name: String, item_id: String) -> bool:
    return not get_item(catalog_name, item_id).is_empty()
