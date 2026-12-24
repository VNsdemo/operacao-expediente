# Estabilização de layout — 0.4.3-dev

## Diagnóstico

A captura do editor mostrou rótulos comprimidos em colunas muito estreitas. A causa não era apenas o zoom do editor: o layout usava rótulos com quebra automática dentro de containers horizontais sem largura mínima explícita. O Godot organiza os filhos de um Container com base em tamanho mínimo e flags de expansão; quando a largura mínima é insuficiente, o texto passa a quebrar em excesso.

A página de fábrica também impunha 790 px de largura mínima ao tabuleiro e 330 px ao painel lateral, embora a área útil em uma janela compacta fosse menor.

## Correções

- _label() mede o texto com a fonte fallback e define largura mínima limitada entre 56 e 180 px.
- A barra de indicadores usa HFlowContainer, que quebra para novas linhas sem espremer seus filhos.
- Chips do topo, relógio, marca e painel da unidade têm larguras mínimas explícitas.
- _content_columns() calcula a quantidade de colunas conforme a largura disponível, descontando sidebar e margens.
- _is_compact_layout() muda a página da fábrica para coluna única abaixo de 1120 px.
- O tabuleiro não exige mais largura mínima rígida; _tile_dimensions() escala a grade para caber no painel.
- resized recalcula as páginas quando a largura cruza um breakpoint.

## Referência técnica

A documentação do Godot explica que Containers dimensionam seus filhos usando tamanho mínimo e flags Fill/Expand; HFlowContainer distribui controles em linhas e os quebra quando falta espaço. Isso é preferível a forçar um HBoxContainer a manter muitos chips em uma única linha.

- https://docs.godotengine.org/en/4.8/tutorials/ui/gui_containers.html
- https://docs.godotengine.org/en/4.8/classes/class_flowcontainer.html

## Matriz de validação visual

| Viewport | Comportamento esperado |
|---|---|
| 792 × 495 | 1–2 colunas; topbar em linhas; nenhum texto vertical |
| 1280 × 720 | grades intermediárias; topbar pode ocupar duas linhas |
| 1440 × 900 | layout amplo; topbar geralmente uma linha |
| 1600 × 900 | layout amplo e fábrica com painel lateral |

A validação headless consegue verificar parser e inicialização, mas não substitui a conferência visual desses viewports no Windows.
