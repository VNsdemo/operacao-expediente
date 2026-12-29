# Changelog

## Base Unity 6.7

- Substituída a estrutura Godot por um projeto Unity 6.7 LTS com URP.
- Removidos scripts, cenas e ferramentas do protótipo anterior.
- Separadas as assemblies de Domain, Application, Presentation, Editor e testes.
- Adicionado relógio determinístico com passos fixos e coordenação ordenada de sistemas.
- Adicionados comandos locais de bootstrap, testes EditMode e build Windows.

## Primeiro ciclo de produção

- Adicionados estado de fábrica, estoque de papel, pedidos e capacidade de prensa.
- Adicionadas tarefas autônomas de logística e operação, incluindo transporte, preparo, impressão e expedição.
- Pedidos sem material aguardam reposição; receita é registrada ao concluir a expedição.
- Adicionados testes EditMode para ciclo completo, reposição, fila e validação de capacidade.
