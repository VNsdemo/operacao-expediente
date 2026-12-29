# Operação Expediente

Um tycoon/simulador de uma pequena indústria gráfica. O jogador administra a empresa por meio de decisões, contratos, compras, organização e melhorias; funcionários e gestores executam o trabalho autonomamente no espaço 3D.

## Estado do projeto

Este repositório começa do zero. Nenhuma cena, script, sistema ou asset de protótipos anteriores é considerado parte do jogo.

**Engine:** Godot 4.8  
**Plataforma inicial:** Windows  
**Idioma do jogo:** Português (Brasil)

## Rodar no Windows

Com Godot 4.8 instalado, abra o PowerShell na pasta do repositório e execute:

```powershell
.\tools\run_local.ps1
```

O script procura o Godot instalado, baixa os dois modelos do protótipo se estiverem ausentes, importa o projeto e abre o jogo. Para indicar um executável em outro local:

```powershell
.\tools\run_local.ps1 -GodotPath "C:\caminho\Godot_v4.8-stable_win64_console.exe"
```

## Primeiro protótipo

A cena inicial valida uma célula industrial pequena: uma prensa com animação de subida/descida e uma esteira com um item de teste em movimento. Ela é apenas uma prova técnica de assets, escala, câmera e animação — ainda não representa o visual final nem o ciclo completo do jogo.

## Princípios do jogo

- **Gestão, não controle direto:** o jogador define prioridades e organiza a fábrica; os personagens executam tarefas autonomamente.
- **Fluxo compreensível:** todo pedido deve mostrar etapas, responsável, máquina, progresso e motivo de bloqueio.
- **Fábrica viva:** máquinas, materiais e trabalhadores precisam comunicar visualmente o que está acontecendo.
- **Progressão visível:** novas máquinas, áreas, capacidade e melhorias alteram a operação e o espaço.
- **Decisões com consequência:** preço, prazo, qualidade, manutenção, equipe e caixa se afetam mutuamente.
- **Legibilidade antes de complexidade:** primeiro um ciclo de produção claro e divertido; depois profundidade e conteúdo.

## Documentação

- [Visão do jogo](docs/GAME_VISION.md)
- [Plano de desenvolvimento](docs/ROADMAP.md)
- [Direção de arte e critérios de assets](docs/ART_DIRECTION.md)
- [Créditos de assets](ASSET_CREDITS.md)

## Regra de qualidade

Uma cena que apenas compila não está aprovada. Cada marco precisa passar por validação de execução, legibilidade e inspeção visual no jogo.
