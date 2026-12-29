# Arquitetura

## Limites de dependência

```text
Domain
  ↑
Application
  ↑
Presentation

Editor → Domain, Application, Presentation
Tests  → Domain, Application, Editor
```

- **Domain** não referencia Unity. Guarda relógio, agentes lógicos, materiais, pedidos, máquinas e estado da fábrica.
- **Application** coordena regras determinísticas em passos fixos. `FactoryProductionSystem` movimenta um pedido pela cadeia de produção e atribui tarefas por função.
- **Presentation** liga a simulação ao ciclo da Unity. A escala do jogo não altera `Time.timeScale`.
- **Editor** configura URP, prepara a cena base e fornece as entradas de teste e build.

O projeto usa GameObjects e componentes comuns. Não usa ECS/DOTS. Estado de partida não é guardado em `ScriptableObject`; assets podem conter configurações de conteúdo imutáveis.

## Ciclo de produção atual

1. A aplicação valida o pedido contra a capacidade da prensa.
2. A logística reserva papel e leva o material do estoque à prensa.
3. Um operador autônomo se desloca até a máquina, prepara o serviço e imprime no ritmo da prensa.
4. A logística leva os produtos acabados à expedição.
5. A conclusão consome o papel na máquina, libera os funcionários e registra a receita uma vez.

Pedidos sem material ficam em espera e voltam à fila quando o estoque recebe papel. Pedidos aceitos são processados em ordem, uma prensa por vez. O relógio usa passos de 0,25 s; regras de trabalho não leem `Time.deltaTime`.

`EmployeeAgent` representa tarefas, função, local lógico, deslocamento e trabalho. O avanço entre locais ainda é temporizado, sem pathfinding nem representação visual. A camada de apresentação futura deve mapear os locais e destinos para rotas e animações, sem transferir as regras de produção para os GameObjects.

## Concorrência e persistência

Um `GameSimulation` chama sistemas na ordem de registro para cada passo. Cadastro e remoção de sistemas durante um passo são rejeitados para manter a ordem previsível. Sistemas recebem um `SimulationStep` e não consultam o tempo real.

Não há salvamento de campanha. O estado de fábrica é composto por objetos de domínio; a futura camada de persistência deverá gravar dados serializáveis e reconstruir esses objetos sem depender da hierarquia da cena.

## Próximas fronteiras

- Navegação física e visual dos agentes, separada da decisão de tarefas.
- Máquina e estoque conectados a uma cena com arte compatível e interface de gestão.
- Contratação, despesas, manutenção, upgrades e expansão adicionados por regras e casos de uso testáveis.
- Eventos de domínio para atualizar UI e animações sem polling por busca global.
