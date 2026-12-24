# Status verificável da Foundation Alpha 0.4.3-dev

**Status: estabilização responsiva implementada; CI/runtime ainda pendente.**

## Histórico confirmado

- A build 0.4.2-dev1 corrigiu o parâmetro reservado trait para employee_trait em game_state.gd.
- A build 0.4.2-dev2 corrigiu a colisão de nome top_level herdado de Control.
- A build 0.4.2-dev2 conseguiu iniciar a cena, mas a captura mostrou a barra lateral e os indicadores comprimidos, com texto quebrando caractere por caractere.
- A build 0.4.3-dev trata a causa do layout: rótulos sem largura mínima em containers horizontais, grade com colunas fixas e planta exigindo largura mínima excessiva.

## Alterações desta build

- Barra superior em HFlowContainer, com largura mínima nos chips.
- Largura mínima dos rótulos calculada pela métrica da fonte e limitada para permitir quebra de texto em painéis.
- Colunas de grids calculadas conforme largura disponível.
- Layout vertical para a página da fábrica em janela compacta.
- Planta isométrica com tile size proporcional à largura do painel.
- Interface com terminologia de gestão operacional e sem rótulos de protótipo/tycoon.
- CI com importação e inicialização headless em Godot 4.8.

## O que será verificado automaticamente

- Integridade dos catálogos e referências por tools/validate_project.py.
- Contratos do layout responsivo por tests/test_responsive_layout.py.
- Parser/importação de recursos e inicialização da cena via Godot 4.8 headless no GitHub Actions.

## O que ainda exige conferência visual no Windows

- Leitura dos textos em 792 × 495, 1280 × 720 e 1440 × 900.
- Navegação por todas as páginas e uso dos botões.
- Posicionamento e seleção na planta após a escala dinâmica.
- Save/load, ciclo de produção completo e exportação Windows.

## Regra de estabilidade

Não chamar a build de jogável/estável só por verificações estáticas. A etiqueta de runtime validado depende de CI verde; a experiência visual e de jogo depende de smoke test no Windows.
