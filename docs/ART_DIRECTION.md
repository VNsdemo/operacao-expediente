# Direção de arte e pipeline de assets

## Objetivo visual

Uma fábrica estilizada, acolhedora e cheia de atividade, com leitura clara à distância e detalhes interessantes quando a câmera se aproxima. O cenário precisa parecer um lugar planejado, não um conjunto aleatório de modelos.

## Regras obrigatórias

- Escolher uma família visual principal e manter proporções, materiais, paleta, iluminação e nível de detalhe consistentes.
- Não misturar modelos aleatórios só porque são gratuitos.
- Priorizar kits completos ou coleções de um mesmo criador.
- Preferir modelos reais e editáveis a preencher o cenário com cubos e cilindros improvisados.
- Cada asset deve ter origem, licença, escala e dependências documentadas.
- Confirmar o aspecto dentro do Godot antes de produzir dezenas de variações.
- A fábrica deve ser bonita em movimento e também legível em uma imagem estática.

## Câmera e leitura

A câmera deve permitir observar os trabalhadores e compreender a disposição das máquinas. A vista de gestão pode ser elevada/isométrica, mas não deve esconder portas, estações de trabalho ou o transporte de materiais. Zoom e rotação devem preservar a orientação espacial.

## Iluminação e materiais

A direção final será definida com um conjunto de referência aprovado. Evitar excesso de bloom, metal espelhado, sombras muito escuras ou filtros que escondam os materiais. A iluminação deve destacar as silhuetas e separar áreas sem parecer um showroom.

## Critérios para aprovar um pacote

1. Possui peças suficientes para montar uma área coerente (arquitetura, máquinas, props e personagens).
2. Os modelos têm escala e origem consistentes.
3. A licença permite uso no jogo e redistribuição no build.
4. A aparência funciona em conjunto no Godot.
5. O pacote não depende de texturas ou fontes externas indisponíveis.

## Registro de assets

Nenhum asset de protótipos anteriores é considerado aprovado por padrão. Ao aceitar um pacote, registrar nome, autor, URL, licença, data de aquisição e arquivos incluídos em `ASSET_CREDITS.md`.
