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

## Smoke tests visuais de responsividade — 0.4.3-dev

Conferir a cena em pelo menos estes tamanhos de janela/viewport:

- 792 × 495 (prévia compacta do editor): nenhum rótulo pode quebrar uma palavra letra por letra; a barra superior deve reorganizar os indicadores; os cartões devem usar 1–2 colunas.
- 1280 × 720: barra superior em uma ou duas linhas, conteúdo sem sobreposição e grades com mais colunas quando couberem.
- 1440 × 900 e 1600 × 900: layout amplo, barra superior preferencialmente em uma linha, sidebar legível e fábrica horizontal com painel de inspeção.
- Página Fábrica: em janela compacta, planta acima do catálogo/inspeção; módulos e áreas ocupadas alinhados com a grade.
- Redimensionar a janela enquanto o jogo está aberto e verificar que a página refaz as colunas sem reiniciar.

## CI automatizado

O workflow .github/workflows/godot-validation.yml:

1. Executa python tools/validate_project.py.
2. Executa os testes de contrato em tests/test_responsive_layout.py.
3. Baixa o binário oficial Godot 4.8 Linux, valida SHA-256 e executa importação de editor e inicialização headless.
4. Só um resultado verde desses passos valida parser/importação e inicialização headless. O layout visual ainda exige conferência em Windows.
