# Arquitetura inicial

## Limites de dependência

    Domain
      ↑
    Application
      ↑
    Presentation

    Editor → Domain, Application, Presentation
    Tests  → Domain, Application

- Domain não referencia Unity. Mantém tempo simulado e regras que precisam ser determinísticas e testáveis.
- Application coordena sistemas em uma ordem explícita por passo de simulação.
- Presentation conecta o relógio ao Update da Unity. A escala de tempo do jogo não altera Time.timeScale.
- Editor configura URP, cria a cena inicial e fornece a entrada de build.

O projeto usa GameObjects e componentes comuns. Sistemas de domínio não encontram dependências por busca global e não guardam estado de campanha em assets ScriptableObject. Configurações imutáveis de conteúdo podem usar assets; estado de partida deve ser serializado por uma camada própria quando ela for implementada.

## Relógio

SimulationClock acumula tempo real não escalado, converte a velocidade escolhida em passos fixos e limita a quantidade de passos processados por chamada. O excedente fica no acumulador para evitar descartar tempo durante uma pausa breve do Editor ou uma queda de frame rate.

GameSimulation chama os sistemas registrados em ordem de registro para cada passo. Registro e remoção durante um passo são rejeitados, mantendo a ordem previsível. Novos sistemas devem receber um SimulationStep, em vez de ler Time.deltaTime.

## Próximas fronteiras

Quando forem implementados, pedidos, materiais, máquinas, finanças e funcionários devem ser módulos de Application com dados de domínio explícitos. Caminhos e destinos dos agentes entram pela camada de infraestrutura/presentation. A movimentação física não deve decidir regras de produção, e a economia não deve depender de GameObjects.

Não há persistência, produção, navegação, contratação ou interface de gestão nesta base.
