# Operação Expediente — Pesquisa, visão e plano de produto

**Documento de direção de produto — 24/12/2026**  
**Base analisada:** Foundation Alpha 0.4.1 (projeto-fonte; ainda não validado em execução no Godot)

## 1. Visão do jogo

Operação Expediente será um tycoon single-player de gestão industrial sobre construir uma pequena gráfica/oficina de produção e transformá-la em um grupo empresarial. O diferencial não será a quantidade de menus: será a conexão entre decisões comerciais, especificações dos pedidos, capacidade produtiva, pessoas, materiais, layout físico e reputação.

A interface deve combinar duas leituras:

- **Central administrativa:** painéis compactos, ordens de serviço, indicadores, estoque, custos, agenda, pesquisa e relatórios.
- **Chão de fábrica isométrico:** área clicável com máquinas, corredores, armazenagem, postos de trabalho e, em fases futuras, funcionários visíveis.

O jogo é ficcional. Não deve usar logotipo, dados, credenciais, nome de cliente ou identidade de sistemas de uma empresa real. A inspiração visual de software corporativo é uma direção estética, não uma tentativa de se passar por uma ferramenta real.

## 2. O que a pesquisa indica

### 2.1 Sistemas interligados criam profundidade

A página oficial de **Good Company** descreve um ciclo que combina linhas de produção, logística, funcionários, automação, pesquisa, mercado e expansão de instalações. É uma boa referência para a combinação de administração e construção que queremos: <https://www.goodcompanygame.com/>.

A apresentação oficial de **Factorio** mostra como produção, logística, energia e pesquisa tecnológica formam um ciclo de expansão. O ponto importante para Operação Expediente não é copiar este jogo, mas fazer cada máquina e cada melhoria ter consequência em outras partes da operação: <https://www.factorio.com/game/content>.

**Decisão para o nosso jogo:** máquina nova não será apenas um botão que aumenta receita. Ela ocupa espaço, consome energia, exige manutenção, precisa de insumo, depende de um processo anterior e pode criar um novo gargalo na etapa seguinte.

### 2.2 Automação precisa aliviar o microgerenciamento

Em discussões de jogadores de tycoon, aparece uma tensão recorrente: profundidade é interessante, mas microgerenciar cada rotina repetitiva pode cansar. Um tópico de jogadores discute explicitamente a preferência por montar uma operação e depois delegar a rotina para focar na expansão: <https://www.reddit.com/r/tycoon/comments/1h4drx4/looking_for_tycoon_business_management_game_that/.

**Decisão para o nosso jogo:** começar com gestão manual e, aos poucos, desbloquear políticas, supervisores, filas automáticas, reposição de estoque e manutenção programada. A automação deve ser uma recompensa de progressão, não algo obrigatório desde o primeiro minuto.

### 2.3 Profundidade sem virar planilha

Em uma discussão sobre longevidade de jogos de gestão, jogadores destacam liberdade, sistemas que interagem e a importância de não transformar tudo em uma planilha. A discussão também aponta que variedade de estratégias e mudanças nas condições do mundo ajudam a evitar partidas idênticas: <https://www.reddit.com/r/tycoon/comments/1qby8kr/what_makes_a_great_tycoon_management_game_for_you/.

**Decisão para o nosso jogo:** toda tela deve ajudar a tomar uma decisão identificável. Números detalhados ficam disponíveis em relatórios secundários, mas a tela principal precisa dizer o que está acontecendo, por que importa e quais opções o jogador tem.

### 2.4 Organização técnica e distribuição

A documentação oficial do Godot 4.8 descreve um projeto baseado em cenas e recomenda organizar recursos próximos das cenas relacionadas, facilitando manutenção conforme o projeto cresce: <https://docs.godotengine.org/en/4.8/tutorials/best_practices/project_organization.html.

A documentação oficial de exportação do Windows explica que o exportador reúne os recursos em um pacote `data.pck` e o distribui com um executável otimizado que não inclui o editor e o depurador: <https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_windows.html.

A documentação oficial de salvamento do Godot observa que JSON é legível e útil para estados simples, mas tem limitações de tipos e tamanho; formatos binários podem ser mais adequados para estados mais complexos: <https://docs.godotengine.org/en/4.8/tutorials/io/saving_games.html.

**Decisão técnica:** continuar no Godot 4.8, mas não distribuir o projeto-fonte como se fosse um jogo pronto. A entrega para jogar deverá ser um export Windows x86_64, validado em uma máquina Windows limpa, acompanhado de um pacote separado de fontes para desenvolvimento.

## 3. Identidade e apresentação

### Direção visual

- Paleta discreta: grafite, azul-petróleo, cinza aço e acentos por departamento.
- Densidade de informação semelhante a um software administrativo, com hierarquia clara e bastante alinhamento.
- Ícones simples e tipografia legível; evitar emojis como ícones centrais da interface.
- Animações curtas, funcionais e discretas: progresso de máquina, fila, alerta, seleção e confirmação.
- Sons desligáveis e volume baixo por padrão; sem alarmes exagerados ou música obrigatória.
- Janela redimensionável e modo compacto opcional; nunca forçar tela cheia.
- Pausa acessível em um clique e opção de reduzir movimento/animações.

A interface pode parecer um painel profissional e discreto, mas não deve imitar um ERP real, simular dados reais ou se conectar a sistemas da empresa. O objetivo é ter uma identidade própria e pouco espalhafatosa, não esconder atividade de monitoramento.

## 4. Fantasia e pilares de diversão

1. **Construir algo visível:** a fábrica começa pequena e ganha novas alas, estações e fluxos.
2. **Resolver problemas concretos:** um pedido pode atrasar porque faltou substrato, uma impressora ficou sobrecarregada ou a qualidade caiu.
3. **Criar uma operação eficiente:** o jogador posiciona máquinas, define prioridades, contrata pessoas e elimina gargalos.
4. **Ver a empresa evoluir:** clientes recorrentes, contratos maiores, pesquisa, novos setores e múltiplas unidades.
5. **Ter liberdade:** campanha guiada para aprender e sandbox para experimentar sem pressão.

## 5. Loop de jogo recomendado

### Abertura do turno (1–2 minutos)

- Relatório do último turno: faturamento, despesas, pedidos concluídos, retrabalho e atrasos.
- Três objetivos variáveis, escolhidos de acordo com o estágio da empresa.
- Briefing do mercado: oportunidades, risco de falta de insumo e clientes que podem retornar.
- Decisões rápidas: contratar, comprar, pesquisar, aceitar contrato ou reorganizar a fila.

### Operação (5–10 minutos)

- Pedidos entram com ficha técnica, quantidade, material, acabamento e prazo.
- O jogador escolhe prioridades ou deixa regras automáticas cuidar dos pedidos comuns.
- A produção percorre pré-impressão, impressão, corte/acabamento, qualidade e expedição conforme o produto.
- Cada etapa mostra fila, tempo estimado, máquina disponível, operador e risco de qualidade.
- Incidentes pontuais aparecem como decisões curtas: aprovar prova, reimprimir, trocar material, terceirizar ou renegociar prazo.

### Fechamento (1–2 minutos)

- Resultado financeiro e operacional do turno.
- Reputação, experiência e pesquisa.
- Custos de pessoal, energia, aluguel, manutenção e desperdício.
- Atualização dos objetivos e contratos.
- Uma recomendação opcional de melhoria, sem obrigar o jogador a seguir uma rota ideal.

O relógio deve parar quando o jogo estiver fechado. Metas e contratos usam apenas o calendário interno da campanha. Sem punição por não entrar em um dia real, sem streak de login e sem eventos que expirem enquanto o jogo está fechado.

## 6. Sistemas de jogo

### 6.1 Pedidos e ficha técnica

Cada pedido terá:
- cliente e segmento;
- produto, tiragem e prazo;
- material/substrato, dimensões e acabamento;
- rota de produção e etapas obrigatórias;
- tolerância de qualidade;
- valor, margem estimada e penalidade de atraso.

A ficha técnica cria decisões jogáveis: detectar medida incompatível, material insuficiente, acabamento ausente, prazo inviável ou arquivo pendente. Esses desafios devem ser curtos e opcionais em pedidos rotineiros; contratos especiais podem exigir inspeção mais cuidadosa.

### 6.2 Produção e gargalos

- Cada máquina possui processo, largura/capacidade, velocidade, setup, consumo, manutenção, condição e qualidade-base.
- A produção usa filas por etapa; uma etapa lenta limita o fluxo inteiro.
- Troca de material e setup consomem tempo; lotes semelhantes podem ser agrupados para ganhar eficiência.
- Retrabalho e refugo decorrem de risco de qualidade, habilidade, condição da máquina e especificação do pedido.
- O jogador pode priorizar prazo, margem, cliente VIP ou sequência de produção.

### 6.3 Construção e layout

- Grade isométrica com zoom, pan, rotação e seleção.
- Footprints reais; máquinas não podem se sobrepor.
- Corredores e acesso ao estoque precisam permanecer livres.
- Áreas dedicadas: pré-impressão, impressão, acabamento, qualidade, expedição, almoxarifado e manutenção.
- Bônus leves de layout: proximidade entre etapas reduz transporte; áreas congestionadas aumentam tempo de movimentação.
- Construção deve ter modo fantasma, custo de instalação, validação e desfazer.

### 6.4 Pessoas

- Funções iniciais: pré-impressão, impressão, corte, acabamento, qualidade, logística, manutenção e comercial.
- Atributos: habilidade, precisão, velocidade, moral, energia, experiência e traços.
- Escalas de turno e descanso devem ser simples no começo.
- Treinamento, promoção e supervisores desbloqueiam automação.
- Funcionário não deve virar uma barra de necessidades para cuidar a cada minuto; cansaço e moral aparecem como sinais de gestão, não como microtarefas constantes.

### 6.5 Materiais e fornecedores

- Estoque por unidade, lote e custo.
- Materiais com variantes: gramatura, largura, acabamento, cor e compatibilidade.
- Fornecedores com preço, prazo, confiabilidade e pedido mínimo.
- Compras emergenciais são mais caras; compra planejada reduz custo.
- Previsão de reposição, estoque mínimo e compra automática como pesquisa futura.

### 6.6 Clientes, mercado e concorrência

- Clientes com preferências, tolerância a preço, exigência de qualidade e frequência de pedidos.
- Fidelidade cresce com pontualidade e qualidade; cai com atrasos e retrabalho.
- Concorrentes simulados por setor, preço, especialização e reputação.
- Eventos de mercado alteram temporariamente demanda, material, frete ou prazo.
- Propostas comerciais permitem escolher margem, prazo, volume e risco.

### 6.7 Pesquisa, upgrades e automação

Árvore em cinco ramos:
- **Operações:** setup, padronização, manutenção preventiva e capacidade.
- **Materiais:** aproveitamento, fornecedores, substratos e substituição compatível.
- **Qualidade:** inspeção, provas, tolerâncias e redução de retrabalho.
- **Automação:** filas, robôs, reposição, supervisão e planejamento.
- **Comercial:** CRM, análise de demanda, contratos e fidelização.

Cada pesquisa precisa mostrar custo, pré-requisito, efeito mensurável e sistema afetado. Evitar upgrades genéricos de +5% sem mudança perceptível de decisão.

## 7. Progressão de campanha

| Etapa | Fantasia | Desbloqueios principais |
|---|---|---|
| 1. Oficina | Sobreviver com pedidos locais | primeiras máquinas e estoque básico |
| 2. Gráfica regional | Ganhar confiança de clientes | contratos recorrentes e equipe especializada |
| 3. Unidade industrial | Produzir em escala | impressão avançada, corte, qualidade e layout maior |
| 4. Grupo de produção | Operar várias linhas | supervisores, automação e fornecedores estratégicos |
| 5. Rede empresarial | Expandir mercados | novas unidades, logística própria e pesquisa avançada |

A campanha deve ensinar uma mecânica por vez. O sandbox libera dinheiro, velocidade e regras configuráveis. O endgame deve trazer problemas novos — concorrência, qualidade premium, cadeia de suprimento, sustentabilidade e várias unidades — em vez de apenas números maiores.

## 8. Retenção diária sem FOMO

- Sessão curta com início e fechamento claros.
- Metas rotativas dentro do jogo, não por data real.
- Contratos com prazos em dias simulados.
- Conquistas permanentes e marcos de campanha.
- Desafios semanais internos que podem ser concluídos no próprio ritmo.
- Automação que reduz tarefas repetitivas conforme a empresa cresce.
- O jogo salva, pausa e retoma sem penalidade por ausência.

## 9. Arquitetura técnica desejada

A Foundation Alpha tem bons blocos de domínio separados, mas a interface principal está concentrada em `scripts/ui/main.gd` (aprox. 48 KB). Antes de ampliar o conteúdo, a UI deve ser dividida por páginas e componentes. Organização sugerida:

```text
Operacao_Expediente/
├── project.godot
├── scenes/
│   ├── app/                 # inicialização, shell e navegação
│   ├── factory/             # grade, câmera, placement e áreas
│   ├── machines/            # cenas e estados visuais de máquinas
│   ├── employees/           # personagens e postos
│   ├── orders/              # fichas e fluxo de pedidos
│   └── ui/                  # widgets reutilizáveis
├── scripts/
│   ├── core/                # relógio, eventos e serviços globais
│   ├── domain/              # regras de negócio sem dependência visual
│   ├── application/         # comandos/casos de uso
│   ├── presentation/        # controladores e view-models
│   └── ui/                  # páginas e componentes
├── data/
│   ├── catalogues/          # máquinas, produtos, materiais e equipe
│   ├── campaigns/           # cenários e objetivos
│   └── events/              # incidentes e eventos
├── assets/
│   ├── environment/         # pisos, paredes, decoração
│   ├── machines/            # sprites/modelos por equipamento
│   ├── characters/          # equipe
│   ├── ui/                  # ícones, fontes e temas
│   └── audio/               # música e efeitos
├── tests/
│   ├── unit/                # economia, produção, mercado e saves
│   ├── integration/         # sistemas conversando
│   └── smoke/               # abrir jogo, iniciar campanha e salvar
└── docs/
```

### Regras de arquitetura

1. Sistemas de domínio não instanciam controles de UI.
2. Páginas não fazem cálculo econômico diretamente; chamam casos de uso.
3. Conteúdo balanceável fica em dados externos, com validação de schema.
4. Autoloads só para estado/serviços realmente globais; evitar um “God object”.
5. Save com `save_version`, migrações explícitas, backup e gravação atômica.
6. Todo efeito de tecnologia e evento precisa estar conectado a um cálculo real e coberto por teste.
7. Sinais conectam componentes, evitando referências rígidas e caminhos frágeis entre cenas.

### Save e compatibilidade

O save deve guardar apenas estado de campanha, não recursos visuais. Cada versão de schema precisa de migração. Antes de carregar, validar estrutura e campos obrigatórios; manter ao menos um backup anterior. Uma falha de leitura deve oferecer recuperação, sem apagar silenciosamente o save antigo.

## 10. Plano de desenvolvimento realista

### Fase 0 — Recuperar a Foundation Alpha

- Obter o erro exato do Parser Error da máquina do usuário.
- Corrigir parser/runtime e inicialização de autoloads.
- Importar e executar no Godot 4.8 Standard.
- Rodar smoke test real: abrir, avançar relógio, fazer pedido, pagar, fechar dia, salvar e reabrir.
- Não adicionar novas funcionalidades até a campanha de teste abrir consistentemente.

### Fase 1 — Vertical slice (primeiro marco realmente divertido)

- Uma unidade, grade, 5–7 máquinas, 4–6 produtos e 6 funções de equipe.
- Pedidos com ficha técnica, cadeia completa e qualidade.
- Uma sessão de 10–15 minutos com 3 decisões significativas.
- Contrato curto, evento e primeiro upgrade.
- Save/load confiável e tutorial contextual.

### Fase 2 — Tycoon estrutural

- Construção livre: mover, girar, vender, footprint, corredor e expansão.
- Gargalos de produção, setup, lotes e manutenção.
- Fornecedores, pedidos de compra e estoque mínimo.
- Funcionários designados e regras automáticas.

### Fase 3 — Empresa viva

- Clientes recorrentes e reputação segmentada.
- Concorrentes simulados, propostas e sazonalidade.
- Pesquisa ramificada e automações progressivas.
- Mais eventos e cenários de campanha.

### Fase 4 — Apresentação premium

- Sprites originais de máquinas, funcionários e cenário.
- Animações de processo, partículas discretas e áudio ajustável.
- Manual integrado, tutoriais e acessibilidade.
- Export Windows com ícone, versão, pasta de saves e instalador/ZIP.

### Fase 5 — Endgame

- Múltiplas unidades e cadeia logística.
- Marcas próprias, P&D e produtos avançados.
- Aquisições, novos mercados e desafios de escala.
- Sandbox com regras configuráveis.

## 11. Critérios de qualidade para cada build

Uma build só será marcada como **jogável** se passar todos estes critérios:

- Importação no Godot 4.8 sem erros de parser.
- Inicialização em projeto limpo e export Windows.
- Nenhum erro vermelho durante uma sessão de 15 minutos.
- Um pedido atravessa todas as etapas e conclui com valores corretos.
- Caixa, inventário, condição de máquinas e contratos são consistentes.
- Save/load funciona após fechar e abrir o executável.
- Backup é recuperável e migrações são testadas.
- Pausa, velocidade e áudio funcionam.
- Build testada fora do editor, sem depender do Godot instalado.

**Não contar tamanho em MB, número de arquivos ou número de telas como indicador de qualidade.** Tamanho deve vir de arte, áudio, animações e conteúdo reais.

## 12. Fontes consultadas

- Good Company — site oficial, produção, logística, funcionários, automação, pesquisa e expansão: <https://www.goodcompanygame.com/>.
- Factorio — site oficial, produção, logística, energia, pesquisa e automação: <https://www.factorio.com/game/content>.
- Godot 4.8 — organização de projetos: <https://docs.godotengine.org/en/4.8/tutorials/best_practices/project_organization.html>.
- Godot 4.8 — exportação para Windows: <https://docs.godotengine.org/en/4.8/tutorials/export/exporting_for_windows.html>.
- Godot 4.8 — salvamento de jogos e limitações de JSON: <https://docs.godotengine.org/en/4.8/tutorials/io/saving_games.html>.
- Comunidade r/tycoon — discussão sobre profundidade, agência e longevidade: <https://www.reddit.com/r/tycoon/comments/1qby8kr/what_makes_a_great_tycoon_management_game_for_you/>.
- Comunidade r/tycoon — discussão sobre automação e excesso de microgerenciamento: <https://www.reddit.com/r/tycoon/comments/1h4drx4/looking_for_tycoon_business_management_game_that/>.

As discussões comunitárias são relatos e opiniões de jogadores, não dados estatísticos. Os sites dos jogos e a documentação do Godot são as fontes primárias para as funcionalidades e práticas citadas.
