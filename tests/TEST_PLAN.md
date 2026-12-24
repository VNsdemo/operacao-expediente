# Plano de testes — Foundation Alpha

## Smoke tests manuais no Godot 4.8

1. Importar o projeto sem erros de parser.
2. Abrir a campanha e confirmar caixa, equipe, máquinas e quatro pedidos iniciais.
3. Pausar, acelerar para 2× e voltar a 1×.
4. Deixar uma rota completa rodar até entregar um pedido.
5. Confirmar pagamento, XP, reputação, pesquisa e atualização de metas.
6. Comprar um lote de materiais e confirmar queda de caixa e aumento de estoque.
7. Iniciar construção, clicar numa célula livre e confirmar dedução de caixa.
8. Tentar construir em célula ocupada e confirmar bloqueio.
9. Contratar, treinar e desligar funcionário.
10. Desbloquear tecnologia com pontos suficientes e testar pré-requisito bloqueado.
11. Aceitar contrato, entregar o produto e confirmar progresso e recompensa.
12. Avançar até 18:00 e confirmar folha, manutenção, aluguel, energia e novo dia.
13. Fechar e reabrir o jogo para confirmar save e backup.
14. Reiniciar campanha e confirmar que o save anterior foi removido.

## Testes automatizados disponíveis

`python tools/validate_project.py` valida estrutura, JSON, IDs, rotas, máquinas, produtos, catálogos e referências básicas. Isso é um teste de integridade dos dados; não substitui executar o projeto no editor/runtime do Godot.
