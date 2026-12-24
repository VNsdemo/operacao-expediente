# Changelog

## 0.4.3-dev — Responsive UI Stabilization (runtime validation pending)

- Barra superior migrada para HFlowContainer: relógio, caixa, nível, pesquisa e velocidade reorganizam-se em linhas em vez de comprimir os rótulos.
- Rótulos passam a declarar largura mínima baseada na métrica da fonte, impedindo que controles em HBox/VBox fiquem estreitos a ponto de quebrar texto caractere por caractere.
- Grades de indicadores, funcionários, pesquisa, estoque e conquistas escolhem colunas conforme a largura real do conteúdo.
- Página da fábrica muda de layout horizontal para vertical em janelas compactas; o catálogo deixa de competir horizontalmente com a planta.
- Planta isométrica calcula o tamanho dos módulos a partir da largura disponível; removida a largura mínima rígida de 740/760 px.
- Adicionados testes de contrato de layout, wrappers simples para PowerShell e CI com Godot 4.8 headless.
- Não declarar como estável até o GitHub Actions concluir a importação e a inicialização, e a janela Windows ser conferida.

## 0.4.2-dev1 — Parser Hotfix (ainda não validada em runtime)

- Corrigido o parâmetro trait da função _employee() em scripts/autoload/game_state.gd, renomeando-o para employee_trait. A chave de dados trait foi mantida para compatibilidade com saves e interface.
- Validador estático ganhou uma verificação específica para impedir que trait volte a ser usado como identificador de parâmetro.
- Este hotfix resolve os erros de parser informados na linha 134/135 de game_state.gd; outros erros de importação/runtime ainda precisam ser verificados no Godot 4.8.

## 0.4.2-dev — Research & Stabilization (não validada em runtime)

- Incluído plano de produto baseado em pesquisa de jogos de gestão e documentação oficial do Godot 4.8.
- Incluído guia de uso do editor para quem não programa.
- Incluído diagnóstico headless para coletar erros de importação e inicialização.
- Corrigido bônus de pesquisa de receita aplicado duas vezes a cada pedido.
- Evento de pico de energia agora afeta a conta de energia, não a manutenção.
- Objetivo diário de reparo passa a progredir ao consertar uma máquina.
- Funcionário de vendas passa a melhorar o valor dos pedidos; funcionário de manutenção reduz desgaste e custo preventivo.
- Laboratório de qualidade passa a melhorar a qualidade final dos pedidos.
- Descrições de pesquisas e máquinas ajustadas para corresponder aos efeitos implementados.
- Validador estático expandido de 211 para 222 verificações.
- Importante: ainda depende de parser/importação e smoke tests reais no Godot 4.8; não é uma build de distribuição.

## 0.4.1 — Factory Footprint Preview

- Máquinas agora são desenhadas com área visual proporcional ao footprint real (1×1, 2×1, 1×2 e 2×2).
- Seleção de equipamento funciona ao clicar em qualquer célula ocupada pela instalação.
- Pré-visualização de construção mostra a área completa e diferencia posições livres de posições inválidas.
- Revisão estática de integridade executada após as alterações.

## 0.4.0 — Foundation Alpha

- Migração da proposta de HTML único para um projeto desktop modular em Godot 4.8.
- Separação entre estado global, simulação, dados, regras de domínio, apresentação e persistência.
- Planta isométrica interativa e construção por grade.
- Catálogos externos para máquinas, produtos, materiais, equipe, pesquisa, contratos, eventos e conquistas.
- Ciclo de turno, geração de pedidos, produção por etapas, consumo de materiais e entregas.
- Funcionários com habilidade, moral, energia, salários e treinamento.
- Pesquisa, contratos, objetivos diários, metas semanais e conquistas.
- Economia diária com folha, aluguel, energia e manutenção.
- Save JSON local com backup e autosave.
- Efeitos sonoros e ambience industrial sintetizados para o projeto.
- Inclusão do protótipo HTML 0.3 em legacy/ apenas como referência histórica.

## 0.3.0 — Browser Prototype

- Painel de gestão, máquinas, upgrades, expansões, equipe e pesquisa em HTML.
- Economia inicial, pedidos e contratos.
