# Operação Expediente

Um tycoon 3D sobre administrar uma gráfica industrial: contratar uma equipe, organizar o fluxo de materiais, cumprir pedidos e manter a operação saudável.

## Ferramentas

- Unity 6.7 LTS, Editor 6000.7.1f1
- C#
- Universal Render Pipeline 17.7.0
- Unity Test Framework 1.6.0

O Editor indicado precisa estar instalado pelo Unity Hub para abrir, testar e compilar o projeto. O manifesto do Unity Package Manager fixa as dependências diretas; Packages/packages-lock.json será gerado pelo Editor no primeiro bootstrap.

## Abrir e validar

Na raiz do repositório, execute:

    .\tools\unity.ps1 bootstrap
    .\tools\unity.ps1 test
    .\tools\unity.ps1 build

O script procura o Editor indicado no diretório padrão do Unity Hub ou no caminho definido por UNITY_EDITOR. O bootstrap cria a configuração URP e uma cena inicial vazia com câmera, iluminação e piso neutro. Essa cena confirma apenas que o projeto abre; ela ainda não é uma aprovação visual do jogo.

## Estrutura

- Assets/OperacaoExpediente/Runtime/Domain: regras e valores independentes da Unity.
- Assets/OperacaoExpediente/Runtime/Application: coordenação dos sistemas de simulação.
- Assets/OperacaoExpediente/Runtime/Presentation: integração com o ciclo de vida da Unity.
- Assets/OperacaoExpediente/Editor: bootstrap e entrada de build.
- Assets/OperacaoExpediente/Tests/EditMode: testes rápidos da lógica determinística.
- docs: decisões de arquitetura e direção visual.
- tools: comandos locais para importar, testar e compilar.

O ponto de partida implementa o relógio de simulação e sua integração com sistemas registrados. Produção, agentes, pedidos e economia ainda não foram implementados.
