# Arquitetura técnica

## Engine e linguagem

Godot 4.8 Stable, GDScript e renderer Compatibility. A lógica principal não depende de nodes visuais; o estado de domínio é mantido em autoload e os sistemas são `RefCounted`.

## Camadas

```text
Presentation
  scripts/ui/main.gd
  scripts/ui/widgets/factory_board.gd
  scenes/
       │ commands / state signals
       ▼
Application / State
  scripts/autoload/game_state.gd
  scripts/autoload/simulation.gd
  scripts/autoload/save_manager.gd
  scripts/autoload/content_db.gd
  scripts/autoload/audio_manager.gd
       │ calls domain systems
       ▼
Domain
  economy_system.gd
  production_system.gd
  workforce_system.gd
  research_system.gd
  facility_system.gd
  market_system.gd
  event_system.gd
  progression_system.gd
  achievement_system.gd
       │ reads catalogues
       ▼
Content
  data/*.json
```

## Autoloads

| Autoload | Responsabilidade |
|---|---|
| `ContentDB` | Carregar catálogos JSON externos e entregar cópias dos registros. |
| `GameState` | Estado da campanha, composição dos sistemas, comandos de alto nível e eventos de estado. |
| `SaveManager` | Autosave, save manual, backup e recuperação. |
| `AudioManager` | Ambiente de fábrica e efeitos de interface. |
| `Simulation` | Relógio, velocidade e avanço de minutos simulados. |

## Estado de campanha

- `company`: caixa, receita, despesas, dia, minuto, nível, XP e reputação.
- `facility`: tamanho da grade e expansões.
- `machines`: instâncias colocadas na grade, nível, condição e pedido atual.
- `staff`: identidade fictícia, função, habilidade, moral, energia e salário.
- `orders`: fila, etapas, prazo, materiais e recompensa.
- `inventory`: quantidades de insumos.
- `market`: índices de preço, demanda e sentimento.
- `completed_research`: tecnologias permanentes.
- `contract_offers` / `active_contracts`: propostas e obrigações.
- `daily_goals`: objetivos que renovam no dia do jogo.
- `unlocked_achievements`: marcos de campanha.

## Regras de dependência

- Domínio não instancia elementos de UI.
- UI chama comandos de sistemas e reage a `state_changed`.
- Catálogos não contêm estado da campanha.
- Save usa JSON versionado; alterações de schema exigem migração explícita.
- O motor do tempo é separado da taxa de renderização.

## Persistência

`user://operacao_expediente_save.json` guarda o estado da campanha. Antes de gravar, o texto anterior é copiado para `user://operacao_expediente_save_backup.json`. Autosave ocorre a cada 20 segundos reais e ao fechar o turno.

## Próxima extração técnica

1. Transformar cada domínio em classes com API explicitamente tipada.
2. Adicionar testes automatizados de regra de negócio via GUT ou harness nativo.
3. Implementar migrações de save (`save_version` 1 → 2 etc.).
4. Mover instâncias de máquina e funcionários para cenas próprias.
5. Introduzir recursos `.tres` para itens com herança/validação, mantendo JSON para catálogos balanceáveis.
