# OPERAÇÃO EXPEDIENTE

**Desktop Tycoon · Gestão industrial · Simulação · Single-player**  
Build-fonte: **0.4.2-dev1 — Parser Hotfix**  
Engine: **Godot 4.8 Stable · GDScript**

Operação Expediente é um tycoon de gestão industrial. Você começa com uma unidade pequena e precisa administrar produção, pessoas, dinheiro, estoque, contratos, pesquisa e expansão. A apresentação combina uma fábrica isométrica clicável com painéis de gestão.

> **ATENÇÃO: esta build ainda NÃO está validada para jogar.** O usuário encontrou um `Parser Error` ao iniciar a Foundation Alpha 0.4.1. A versão 0.4.2-dev1 corrige o parâmetro reservado `trait` que impedia o parser de carregar `game_state.gd`. Ainda precisa passar pela importação e execução no Godot 4.8 antes de ser considerada jogável. Este ZIP é projeto-fonte, não executável Windows.

## Como abrir no Windows

1. Baixe a versão **Godot 4.8 Standard para Windows x86_64** no site oficial: https://godotengine.org/download/windows/.
2. Extraia o Godot em uma pasta de sua preferência. O editor é portátil.
3. Abra `project.godot` com o Godot 4.8 ou abra o Project Manager e importe esta pasta.
4. Para investigar a falha de inicialização, deixe o Godot aberto com este projeto e dê duplo clique em `DIAGNOSTICO_RAPIDO.bat`. Ele gera `logs/DIAGNOSTICO_GODOT.txt`, sem editar os scripts.
5. Para testar manualmente, pressione **F5 (Run Project)**. O jogo só será considerado pronto depois de passar pelos testes de execução.
6. O progresso é salvo localmente em `user://operacao_expediente_save.json`, com um backup automático.

Também é possível arrastar `project.godot` para o executável do Godot. Os arquivos `Open_Project.bat` e `Run_Game.bat` tentam localizar o Godot no PATH ou ao lado do projeto.

## Loop principal

1. O turno começa às 08:00 e termina às 18:00. A simulação pode ser pausada ou acelerada em 1×, 2× e 4×.
2. O mercado oferece pedidos. Eles percorrem uma cadeia de etapas: pré-impressão, impressão, corte, acabamento e expedição.
3. Máquinas instaladas e funcionários habilitados modificam a velocidade e a qualidade.
4. Entregas geram caixa, reputação, XP e pontos de pesquisa.
5. O jogador aceita contratos especiais, administra suprimentos e completa três objetivos diários.
6. No fechamento, a empresa paga folha, aluguel, energia e manutenção. O mercado e as propostas são atualizados para o próximo dia.
7. Pesquisas, upgrades, contratações e expansões criam uma progressão de longo prazo.

## Sistemas incluídos na Foundation Alpha

- Fábrica isométrica desenhada em tempo real e seleção de máquinas.
- Modo de construção por posicionamento em grade.
- Máquinas com níveis, condição, desgaste e manutenção.
- Produção em cadeia com filas, prioridade, materiais e prazo.
- Mercado que gera demanda e pedidos de diferentes segmentos.
- Estoque de papel/substratos, tintas, filmes e adesivos.
- Contratos B2B com metas, prazos e recompensas.
- Funcionários com profissão, habilidade, moral, energia, salário e treinamento.
- Pesquisa tecnológica com pré-requisitos e efeitos permanentes.
- Objetivos diários, metas semanais e conquistas de campanha.
- Eventos dinâmicos que alteram demanda, custo, prazo e suprimentos.
- Livro-razão, notificações, áudio original e save local com backup.

## Estrutura

```text
Operacao_Expediente_PC/
├── assets/                 # arte vetorial e áudio original
├── data/                   # catálogos de conteúdo em JSON
├── docs/                   # design, arquitetura, pesquisa, guia e status
├── legacy/                 # protótipo HTML 0.3 para referência
├── scenes/                 # cenas Godot
├── scripts/
│   ├── autoload/            # estado, simulação, conteúdo, saves e áudio
│   ├── domain/              # regras de negócio independentes da UI
│   └── ui/                  # interface e planta da fábrica
├── tests/                   # plano e validações automatizadas
└── tools/                   # ferramentas de validação do conteúdo
```

## Ajuda rápida

- `docs/GUIA_GODOT_PARA_QUEM_SO_QUER_JOGAR.md`: explica a tela do Godot e as três teclas básicas, sem exigir programação.
- `docs/PESQUISA_E_PLANO_DE_PRODUTO.md`: visão, referências, sistemas, arquitetura e roadmap.
- `docs/STATUS_DA_BUILD_0.4.2_DEV.md`: o que foi e o que ainda não foi testado.

## Teclas e controles

- Mouse: navegar, contratar, pesquisar, aceitar contratos e construir.
- Botões no topo: pausar, 1×, 2× ou 4×.
- Fábrica: escolha um equipamento no catálogo e clique em uma célula livre.
- Os atalhos de teclado e os comandos de câmera serão adicionados no próximo marco.

## Save e privacidade

- Save local na pasta de usuário do Godot; não exige conta, servidor ou conexão.
- Autosave em intervalos de 20 segundos e no fechamento do dia.
- Backup do save anterior antes da gravação de um novo.
- Os nomes, clientes, pedidos e valores são fictícios.

## Qualidade e limitações conhecidas desta build

- A simulação e os sistemas estão separados, mas ainda não existe pathfinding físico nem movimentação individual de funcionários.
- A interface principal ainda está concentrada em `scripts/ui/main.gd`; a divisão em páginas menores está planejada antes de ampliar o conteúdo.
- A execução em runtime ainda não foi validada nesta build. Consulte `docs/STATUS_DA_BUILD_0.4.2_DEV.md`.
- A planta isométrica ainda usa formas vetoriais provisórias; sprites e animações finais das máquinas serão criados em fases posteriores.
- A condição das máquinas se desgasta; reparo e manutenção estão disponíveis, mas ainda não há falhas físicas com animações.
- Não há multiplayer, contas, monetização ou mecânicas de FOMO real-time.
- Os valores econômicos são de balanceamento inicial e serão ajustados a partir de testes.

## Licenças

O código e os recursos originais deste projeto são distribuídos sob MIT. Godot Engine é um software separado sob licença MIT. Leia `LICENSE.txt`.
