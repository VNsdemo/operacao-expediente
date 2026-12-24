#!/usr/bin/env python3
"""Static integrity checks for Operação Expediente content and project wiring."""
from __future__ import annotations
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
errors: list[str] = []
checks = 0

def ok(condition: bool, message: str) -> None:
    global checks
    checks += 1
    if not condition:
        errors.append(message)

def load_json(rel: str):
    path = ROOT / rel
    ok(path.is_file(), f"missing file: {rel}")
    if not path.is_file():
        return []
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:
        errors.append(f"invalid JSON {rel}: {exc}")
        return []

# Required project structure
for rel in [
    "project.godot", "scenes/main.tscn", "scripts/autoload/game_state.gd",
    "scripts/autoload/save_manager.gd", "scripts/autoload/simulation.gd",
    "scripts/autoload/content_db.gd", "scripts/autoload/audio_manager.gd",
    "scripts/ui/main.gd", "scripts/ui/widgets/factory_board.gd",
    "docs/GAME_DESIGN.md", "docs/ARCHITECTURE.md", "docs/PESQUISA_E_PLANO_DE_PRODUTO.md",
    "docs/GUIA_GODOT_PARA_QUEM_SO_QUER_JOGAR.md", "docs/STATUS_DA_BUILD_0.4.2_DEV.md",
    "DIAGNOSTICO_RAPIDO.bat", "README.md"
]:
    ok((ROOT / rel).is_file(), f"required project file missing: {rel}")

machines = load_json("data/machines.json")
products = load_json("data/products.json")
roles = load_json("data/staff_roles.json")
research = load_json("data/research.json")
contracts = load_json("data/contracts.json")
events = load_json("data/events.json")
materials = load_json("data/materials.json")
achievements = load_json("data/achievements.json")

for catalog_name, items in [("machines", machines), ("products", products), ("staff_roles", roles),
                            ("research", research), ("contracts", contracts), ("events", events),
                            ("materials", materials), ("achievements", achievements)]:
    ok(isinstance(items, list) and len(items) > 0, f"catalog {catalog_name} must be a non-empty JSON array")
    ids = [str(item.get("id", "")) for item in items if isinstance(item, dict)]
    ok(len(ids) == len(set(ids)), f"catalog {catalog_name} has duplicate IDs")
    ok(all(ids), f"catalog {catalog_name} has empty IDs")

machine_ids = {x["id"] for x in machines}
product_ids = {x["id"] for x in products}
role_ids = {x["id"] for x in roles}
material_ids = {x["id"] for x in materials}
research_ids = {x["id"] for x in research}
contract_ids = {x["id"] for x in contracts}

processes = {p for m in machines for p in m.get("processes", [])}
for product in products:
    route = product.get("route", [])
    ok(bool(route), f"product {product['id']} has empty route")
    for stage in route:
        ok(stage in processes, f"product {product['id']} route stage {stage} has no machine")
    for material_id in product.get("materials", {}):
        ok(material_id in material_ids, f"product {product['id']} references missing material {material_id}")
    ok(set(route).issubset(set(product.get("stage_minutes", {}).keys())),
       f"product {product['id']} missing stage duration")

for machine in machines:
    ok(machine.get("staff_role") in role_ids, f"machine {machine['id']} references missing staff role")
    size = machine.get("size", [1, 1])
    ok(isinstance(size, list) and len(size) == 2 and min(size) >= 1, f"machine {machine['id']} invalid footprint")
    color = machine.get("color", "")
    ok(bool(re.fullmatch(r"#[0-9A-Fa-f]{6}", color)), f"machine {machine['id']} invalid color")

for contract in contracts:
    ok(contract.get("product_id") in product_ids, f"contract {contract['id']} references missing product")

for tech in research:
    for prereq in tech.get("prerequisites", []):
        ok(prereq in research_ids, f"research {tech['id']} references missing prerequisite {prereq}")

valid_metrics = {"orders_completed", "contracts_completed", "research_count", "staff_count", "machines_count", "reputation", "level", "cash"}
for ach in achievements:
    ok(ach.get("metric") in valid_metrics, f"achievement {ach['id']} uses unsupported metric {ach.get('metric')}")

# Ensure data catalogue registration and scene/script paths exist.
content_script = (ROOT / "scripts/autoload/content_db.gd").read_text(encoding="utf-8")
for catalog in ["machines", "products", "staff_roles", "research", "contracts", "events", "materials", "achievements"]:
    ok(f'"{catalog}"' in content_script, f"ContentDB does not register {catalog}")

for path in ROOT.rglob("*.tscn"):
    text = path.read_text(encoding="utf-8")
    for res in re.findall(r'path="res://([^"]+)"', text):
        ok((ROOT / res).is_file(), f"scene {path.relative_to(ROOT)} references missing resource {res}")

# The factory board must render and select occupied multi-tile footprints.
board_script = (ROOT / "scripts/ui/widgets/factory_board.gd").read_text(encoding="utf-8")
for marker in ["_can_preview_placement", "_find_machine_at", "footprint[0]", "footprint[1]"]:
    ok(marker in board_script, f"factory board is missing footprint handling: {marker}")

# Guard against a GDScript reserved token accidentally used as an identifier.
# `trait` is a reserved keyword in the target Godot parser; it remains valid as a Dictionary key string.
for path in ROOT.rglob("*.gd"):
    text = path.read_text(encoding="utf-8")
    ok(not re.search(r"^\s*func\s+[^\n(]+\([^\n)]*\btrait\s*:", text, re.M),
       f"{path.relative_to(ROOT)} uses reserved token 'trait' as a function parameter")

# Scan script files for repeated function names (common copy/paste parser error).
for path in ROOT.rglob("*.gd"):
    text = path.read_text(encoding="utf-8")
    names = re.findall(r"^func\s+([A-Za-z0-9_]+)\s*\(", text, re.M)
    duplicates = sorted({name for name in names if names.count(name) > 1})
    ok(not duplicates, f"{path.relative_to(ROOT)} has duplicate functions: {duplicates}")

# Cross-system behavior checks (static contracts; not a GDScript runtime parser).
market_script = (ROOT / "scripts/domain/market_system.gd").read_text(encoding="utf-8")
economy_script = (ROOT / "scripts/domain/economy_system.gd").read_text(encoding="utf-8")
production_script = (ROOT / "scripts/domain/production_system.gd").read_text(encoding="utf-8")
facility_script = (ROOT / "scripts/domain/facility_system.gd").read_text(encoding="utf-8")
energy_events = [event for event in events if event.get("id") == "energy_spike"]
ok(len(energy_events) == 1 and energy_events[0].get("effect") == "energy",
   "energy_spike must affect the energy expense, not maintenance")
ok('event_is_active("energy")' in economy_script,
   "economy system must apply the energy event to the energy bill")
ok('update_goal(state, "repairs", 1)' in facility_script,
   "repairing a machine must progress the daily repairs objective")
ok('"sales"' in market_script and 'productivity_bonus(state, "sales")' in market_script,
   "sales employees must affect order value")
ok('productivity_bonus(state, "maintenance")' in economy_script,
   "maintenance employees must affect maintenance expenses")
ok('"quality_lab"' in production_script,
   "quality lab must have a measurable effect on order quality")
ok('get_research_bonus("revenue")' not in market_script and 'get_research_bonus("revenue")' in economy_script,
   "revenue research must be applied once at payout, not twice during order generation and payout")

# Main scene, audio and visual assets referenced by project code.
for rel in [
    "assets/ui/app_icon.svg", "assets/ui/oe_logo.svg", "assets/audio/factory_ambience.wav",
    "assets/audio/ui_click.wav", "assets/audio/purchase.wav", "assets/audio/order_complete.wav",
    "assets/audio/notification.wav", "assets/audio/day_close.wav", "legacy/prototype_v0.3.html"
]:
    ok((ROOT / rel).is_file(), f"asset missing: {rel}")

print(f"Operação Expediente static validation: {checks} checks")
if errors:
    print(f"FAILED: {len(errors)} issue(s)")
    for error in errors:
        print(f" - {error}")
    sys.exit(1)
print("PASS: project structure, JSON catalogues, route coverage, references and IDs are consistent.")
