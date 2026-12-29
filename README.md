# Operação Expediente

Um tycoon/simulador de uma pequena indústria gráfica. O jogador administra a empresa por meio de decisões, contratos, compras, organização e melhorias; funcionários e gestores executam o trabalho autonomamente no espaço 3D.

## Estado do projeto

Este repositório começa do zero. Nenhuma cena, script, sistema ou asset de protótipos anteriores é considerado parte do jogo.

**Engine:** Godot 4.8  
**Plataforma inicial:** Windows  
**Idioma do jogo:** Português (Brasil)

## Princípios do jogo

- **Gestão, não controle direto:** o jogador define prioridades e organiza a fábrica; os personagens executam tarefas autonomamente.
- **Fluxo compreensível:** todo pedido deve mostrar etapas, responsável, máquina, progresso e motivo de bloqueio.
- **Fábrica viva:** máquinas, materiais e trabalhadores precisam comunicar visualmente o que está acontecendo.
- **Progressão visível:** novas máquinas, áreas, capacidade e melhorias alteram a operação e o espaço.
- **Decisões com consequência:** preço, prazo, qualidade, manutenção, equipe e caixa se afetam mutuamente.
- **Legibilidade antes de complexidade:** primeiro um ciclo de produção claro e divertido; depois profundidade e conteúdo.

## Rodar

Abra a pasta do repositório no Godot 4.8 e execute o projeto. A primeira entrega funcional será um vertical slice pequeno, não uma fábrica cheia de placeholders.

## Documentação

- [Visão do jogo](docs/GAME_VISION.md)
- [Plano de desenvolvimento](docs/ROADMAP.md)
- [Direção de arte e critérios de assets](docs/ART_DIRECTION.md)

## Regra de qualidade

Uma cena que apenas compila não está aprovada. Cada marco precisa passar por validação de execução, legibilidade e inspeção visual no jogo.
