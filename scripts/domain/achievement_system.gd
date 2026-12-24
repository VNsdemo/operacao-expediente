extends RefCounted

func check(state: Node) -> void:
    for achievement: Dictionary in ContentDB.get_items("achievements"):
        var achievement_id: String = str(achievement.get("id", ""))
        if state.unlocked_achievements.has(achievement_id):
            continue
        var metric: String = str(achievement.get("metric", ""))
        var value: float = _metric_value(state, metric)
        if value >= float(achievement.get("target", 1)):
            state.unlocked_achievements.append(achievement_id)
            var cash: int = int(achievement.get("reward_cash", 0))
            var rp: int = int(achievement.get("reward_rp", 0))
            state.company.cash = float(state.company.cash) + cash
            state.company.research_points = int(state.company.research_points) + rp
            state.add_transaction("Conquista", str(achievement.get("name", "Conquista")), cash)
            state.add_log("Conquista desbloqueada: %s" % achievement.get("name", achievement_id))
            state.notify("Conquista desbloqueada!", "%s · +%s · +%d RP" % [achievement.get("name", achievement_id), state.format_money(cash), rp], "success")

func _metric_value(state: Node, metric: String) -> float:
    match metric:
        "orders_completed": return float(state.company.get("orders_completed", 0))
        "contracts_completed": return float(state.company.get("contracts_completed", 0))
        "research_count": return float(state.completed_research.size())
        "staff_count": return float(state.staff.size())
        "machines_count": return float(state.machines.size())
        "reputation": return float(state.company.get("reputation", 0))
        "level": return float(state.company.get("level", 1))
        "cash": return float(state.company.get("cash", 0))
    return 0.0
