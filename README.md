# Operação Expediente

Um tycoon 3D sobre administrar uma gráfica industrial: contratar uma equipe, organizar o fluxo de materiais, cumprir pedidos e manter a operação saudável.

## Ferramentas

- Unity 6.7 LTS, Editor `6000.7.1f1`
- C#
- Universal Render Pipeline `17.7.0`
- Unity Test Framework `1.6.0`

O manifesto fixa as dependências diretas. O Editor gera `Packages/packages-lock.json` na primeira importação.

## Estado do projeto

O relógio de simulação e o primeiro ciclo determinístico de produção estão implementados. Um pedido reserva papel, recebe transporte até a prensa, é impresso por um operador e segue à expedição por um funcionário de logística. A receita só entra quando a expedição conclui o trabalho. Pedidos sem papel aguardam reposição; pedidos enfileirados usam a prensa em sequência.

Os funcionários e suas tarefas existem como estado de domínio. A movimentação ainda não está conectada a personagens e rotas 3D, e o ciclo ainda não tem interface para o jogador. A cena gerada pelo bootstrap contém somente câmera, iluminação e piso neutro; ela serve para importar e compilar o projeto, não é uma aprovação visual do jogo.

## Abrir e validar

Na raiz do repositório, com Unity `6000.7.1f1` instalado:

```powershell
.\tools\unity.ps1 bootstrap
.\tools\unity.ps1 test
.\tools\unity.ps1 build
```

O script procura o Editor em `Program Files\Unity\Hub\Editor` e `%LOCALAPPDATA%\Unity\Hub\Editor`, ou usa o executável em `UNITY_EDITOR`. Logs e resultados vão para `Artifacts`, ignorado pelo Git.

## Estrutura

- `Assets/OperacaoExpediente/Runtime/Domain`: regras e dados independentes da Unity.
- `Assets/OperacaoExpediente/Runtime/Application`: orquestração da simulação e ciclo de produção.
- `Assets/OperacaoExpediente/Runtime/Presentation`: integração com o ciclo de vida da Unity.
- `Assets/OperacaoExpediente/Editor`: bootstrap URP e entrada de build.
- `Assets/OperacaoExpediente/Tests/EditMode`: testes automatizados da lógica determinística.
- `docs`: decisões de arquitetura e direção visual.
- `tools`: comandos locais para importar, testar e compilar.

Veja [a arquitetura](docs/ARCHITECTURE.md), [a direção visual](docs/ART_DIRECTION.md) e [a pesquisa de assets](docs/ASSET_RESEARCH.md) para detalhes e limites atuais.
