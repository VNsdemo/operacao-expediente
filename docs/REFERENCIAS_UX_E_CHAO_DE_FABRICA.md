# Referências de UX e simulação — Operação Expediente

Pesquisa realizada em 24/12/2026 para orientar a próxima etapa da interface e da simulação visual.

## Referências gratuitas e de código aberto

### 1. Colony Sim Template — trabalhadores visíveis e tarefas

- Repositório: https://github.com/couchette/colony-sim-template
- Motor: Godot 4.7 (o autor informa compatibilidade a partir de 4.3).
- Licença do código: MIT.
- O projeto tem personagens selecionáveis, estados de trabalho, tarefas compartilhadas, transporte de itens, construção e navegação com NavigationAgent2D. A apresentação visual tem animação de caminhada com bounce, squash/stretch e itens carregados.
- O que aproveitar: estados explícitos de trabalho, seleção para inspecionar funcionário e separação entre a lógica do trabalho e a animação do personagem.
- O que não copiar agora: a simulação completa de necessidades, movimentação e logística. O Operação Expediente já tem relógio, produção e economia próprios; trocar o motor de produção pelo sistema de colônia seria uma reescrita desnecessária.

### 2. The Free Game — simulação e apresentação separadas

- Repositório: https://github.com/LucasMarquesShiva/the-free-game
- Motor indicado no README: Godot 4.7.2.
- Licença do código: MIT. As artes originais são CC BY 4.0, com exigência de crédito.
- O jogo tem moradores autônomos, profissões, construção e simulação. A organização separa simulação, apresentação, UI e recursos.
- O que aproveitar: a fronteira entre simulação e apresentação e a ideia de trabalhadores com funções visíveis.
- O que não copiar agora: modelos e artes sem cumprir a licença; a implementação atual usa apenas figuras procedurais originais no protótipo da tela operacional.

### 3. Pizza Rush — produção em cadeia e automação gradual

- Repositório: https://github.com/Enderranks/pizza-rush
- Motor: Godot 4.
- O README descreve uma cadeia de produção em várias etapas, funcionários, filas, falta de materiais, capacidade, gargalos e automação gradual.
- O que aproveitar: deixar claro qual etapa está parada, mostrar por que parou e fazer a automação aliviar tarefas repetitivas à medida que a empresa cresce.
- Cuidado: não foi confirmada uma licença de reutilização do código/arte na pesquisa; usar como referência de design, não importar arquivos.

## Referências de design

### 4. Genesis Factory — leitura visual de uma fábrica

- Página: https://qm-mofan.itch.io/genesis-factory
- Protótipo descrito como feito em Godot 4.6, com trabalhadores, grade de edifícios, receitas orientadas a dados, pesquisa e produção.
- O que aproveitar: estações legíveis, receitas e dependências de produção conectadas.
- Cuidado: não foi identificada licença aberta de código para integração direta.

### 5. Gamified Onboarding for a Factory Simulation Tool

- Estudo: https://dinohamidovic.com/project/gamified-onboarding/
- O caso explora onboarding em uma ferramenta de simulação de fábrica por meio de objetivos curtos e progressivos.
- O que aproveitar: ensinar uma única ação no momento em que ela é necessária, com orientação contextual, em vez de uma apresentação longa de todos os menus.

## Kits prontos que encontramos, mas não entram no orçamento atual

- Colony Operations UI Kit: https://uesaka.itch.io/colony-operations-ui-kit — demonstra uma tela conectada de equipe, tarefas e inspeção de instalações. Preço anunciado: US$ 4,99.
- Colony Production & Stockpile UI: https://uesaka.itch.io/colony-production-stockpile-ui — demonstra fluxo de produção, estoque e alertas. Preço anunciado: US$ 5,99.
- Os dois são úteis como referência visual, mas são pagos; não fazem parte da implementação nem foram baixados.

## Decisões aplicadas nesta etapa

1. Criar a página **Chão de fábrica**, separada de **Instalações**. A primeira é para observar; a segunda continua sendo para construir, reparar e aprimorar.
2. Mostrar pessoas junto às máquinas compatíveis com suas funções, com animação discreta de atividade.
3. Deixar claro na página inicial que a produção roda automaticamente enquanto o relógio avança.
4. Apresentar uma próxima ação recomendada: reparar uma máquina muito desgastada, repor materiais, olhar pedidos na fila ou acompanhar o turno.
5. Encurtar o tutorial para quatro passos ligados ao ciclo principal e à velocidade da simulação.

## Limite importante da implementação atual

Os funcionários mostrados no Chão de fábrica são uma visualização dos funcionários cadastrados e das máquinas compatíveis com cada função. Eles ainda não caminham fisicamente pela planta nem recebem tarefas individuais com rotas. O estado real continua sendo calculado pelo sistema de produção já existente. A tela é uma camada visual de leitura, não uma nova simulação de navegação.

## Próxima evolução possível

- Substituir os bonecos procedurais por sprites originais com animações idle/walk.
- Clicar em uma pessoa para abrir sua ficha individual.
- Implementar movimentação real apenas quando houver tarefas que justifiquem a viagem: almoxarifado, manutenção, inspeção e expedição.
- Conectar esses deslocamentos ao resultado da produção, sem criar microgerenciamento de fome/sono ou tarefas inúteis.
