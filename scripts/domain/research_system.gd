extends RefCounted

func unlock(state: Node, research_id: String) -> bool:
    var tech: Dictionary = ContentDB.get_item("research", research_id)
    if tech.is_empty() or state.completed_research.has(research_id):
        return false
    if int(state.company.level) < int(tech.get("level", 1)):
        state.notify("Pesquisa bloqueada", "Sua empresa precisa alcançar o nível %d." % int(tech.get("level", 1)), "warning")
        return false
    for prerequisite: String in tech.get("prerequisites", []):
        if not state.completed_research.has(prerequisite):
            state.notify("Pré-requisito pendente", "Conclua a pesquisa anterior antes desta.", "warning")
            return false
    var cost: int = int(tech.get("cost", 0))
    if int(state.company.research_points) < cost:
        state.notify("Pontos insuficientes", "Essa pesquisa custa %d RP." % cost, "warning")
        return false
    state.company.research_points = int(state.company.research_points) - cost
    state.completed_research.append(research_id)
    if str(tech.get("effect", "")) == "reputation":
        state.company.reputation = clampi(int(state.company.reputation) + int(tech.get("value", 0)), 0, 100)
    state.add_log("Pesquisa concluída: %s" % tech.get("name", research_id))
    state.notify("Tecnologia desbloqueada", str(tech.get("name", research_id)), "success")
    state.achievement_system.check(state)
    state.changed()
    return true

func bonus(state: Node, effect_id: String) -> float:
    var total := 0.0
    for research_id: String in state.completed_research:
        var tech: Dictionary = ContentDB.get_item("research", research_id)
        if str(tech.get("effect", "")) == effect_id:
            total += float(tech.get("value", 0.0))
    return total
