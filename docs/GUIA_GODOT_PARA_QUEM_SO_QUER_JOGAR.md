# Godot sem precisar programar — guia rápido

Este guia é para abrir, testar e enviar um erro. Você não precisa editar código.

## O que é cada parte da tela

- **Centro:** área de visualização da cena ou do jogo.
- **Canto superior esquerdo — Cena:** árvore dos elementos da cena aberta. Não precisa alterar nada aqui.
- **Canto inferior esquerdo — Arquivos:** pastas e arquivos do projeto. Não mover nem renomear arquivos.
- **Lado direito — Inspetor:** propriedades do item selecionado. Não precisa alterar nada.
- **Barra superior — 2D / 3D / Script / Jogo:** modos do editor. Para testar, o que importa é o botão de executar.
- **Parte inferior — Saída / Depurador:** mensagens e erros. É aqui que conseguimos identificar um problema.

## Só três teclas importam por enquanto

- **F5:** iniciar o projeto inteiro.
- **F6:** executar apenas a cena atualmente aberta. Não usar para testar a campanha.
- **F8:** parar a execução.

O botão de executar também aparece no canto superior direito como um ícone de play. Quando o jogo está rodando, aparece um botão de parar.

## Quando abrir uma janela preta

1. Clique no `X` da janela menor chamada `Operação Expediente (DEBUG)`. Isso fecha somente a execução, não o projeto.
2. Na parte inferior do Godot, clique em **Depurador**.
3. Procure a linha vermelha **Parser Error** ou **Erros**.
4. Clique na setinha à esquerda da linha vermelha para expandir os detalhes.
5. Tire um print mostrando o nome do arquivo, o número da linha e a mensagem completa.

Não tente corrigir a mensagem nem abrir o script. Só envie o print.

## Regras para não quebrar o projeto

- Não mover, apagar ou renomear arquivos dentro da pasta do projeto.
- Não editar arquivos `.gd`, `.tscn` ou `project.godot`.
- Não aceitar sugestões de atualização de versão do projeto durante a depuração.
- Se o Godot pedir para importar recursos, aguarde terminar.
- Para fechar o editor, feche primeiro a janela do jogo; depois o editor.

## Projeto-fonte versus jogo pronto

O projeto aberto no Godot é a oficina de desenvolvimento. A entrega para jogar será um executável Windows exportado. O executável não deve exigir que você abra o editor nem tenha o Godot instalado.

Até a exportação e os testes em Windows serem concluídos, qualquer pacote com `project.godot` é **projeto-fonte**, não um jogo pronto para distribuição.
