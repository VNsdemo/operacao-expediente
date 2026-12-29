# Plano de desenvolvimento

## Marco 0 — Base reproduzível
- Repositório limpo e projeto Godot 4.8.
- Estrutura de pastas previsível.
- Convenções de código, assets e validação.
- Projeto abre sem warnings ou erros.

## Marco 1 — Protótipo de leitura
- Escolher e validar uma família visual coerente.
- Criar uma pequena área de fábrica com escala correta.
- Câmera, navegação, zoom e enquadramento funcionais.
- Uma pessoa autônoma e uma estação de trabalho.
- Validar aparência com captura real do jogo.

## Marco 2 — Primeiro ciclo de produção
- Um pedido com começo, meio e fim.
- Uma máquina executa uma etapa observável.
- Um funcionário recebe, executa e conclui uma tarefa.
- Materiais entram e o produto final sai.
- O jogador vê progresso, gargalo e conclusão pelo painel.

## Marco 3 — Gestão
- Caixa, custos, pagamento, contrato e prazo.
- Contratação e atribuição de função.
- Compra e posicionamento de máquina.
- Pausar, acelerar e avançar o relógio.
- Explicações claras para tarefas bloqueadas.

## Marco 4 — Vertical slice
- Uma pequena gráfica completa, mas enxuta.
- Vários funcionários com autonomia básica.
- Mais de uma etapa de produção e transporte.
- Primeira melhoria que altera visual e produtividade.
- Tutorial inicial e um objetivo de curto prazo.

## Critério de saída de cada marco

Não basta compilar. O marco precisa executar no Godot, apresentar logs limpos, ter comportamento repetível e passar por inspeção visual. Uma captura do jogo deve ser guardada nos artefatos de validação.

## Regra de escopo

Não adicionar sistemas avançados antes do Marco 4. Se um recurso não ajuda a entender ou completar o primeiro ciclo de produção, fica fora do protótipo inicial.
