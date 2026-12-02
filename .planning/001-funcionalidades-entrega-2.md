# 001 — Funcionalidades para o vídeo da Entrega 2

Status: em implementação (02/12/2026) · Branch: `ian/desenvolvimento`

## Contexto

O commit inicial já cumpre o mínimo do trabalho: dois CRUDs (Categoria e
Despesa), persistência em SQLite e Flutter Signals (`signal`, `computed`,
`batch`, `SignalBuilder`, `peek`). O vídeo da Entrega 2 (até 3 min, sem código)
é gravado hoje e precisa mostrar mais funcionalidade, de preferência funcionalidade
que **exponha o recurso técnico** — é sobre ele que o professor vai perguntar.

O único conceito central de Signals que ainda não aparecia no app era o
`effect` (reação com efeito colateral). Este plano o introduz.

## Objetivos

1. Busca de despesas por descrição, combinada com o mês e o filtro de categoria.
2. Desfazer a exclusão de uma despesa (deslizando ou pela lixeira do formulário).
3. Alerta automático quando uma categoria passa do orçamento (`effect`).
4. Resumo: comparação com o mês anterior.
5. Resumo: gráfico de rosca dos gastos por categoria.
6. Resumo: evolução dos últimos 6 meses, com toque na barra para ir ao mês.

Restrições: nenhuma dependência nova, nenhuma mudança de schema (as duas
exigiriam decisão da equipe).

## Critérios de aceitação (testes)

`test/app_store_test.dart`

- busca filtra as despesas do mês pela descrição, sem diferenciar maiúsculas e acentos
- busca se combina com o filtro de categoria e o total visível acompanha
- restaurar uma despesa excluída a devolve à lista e ao banco, com o mesmo id
- total do mês anterior e variação percentual; variação nula sem gasto no mês anterior
- últimos 6 meses terminam no mês selecionado, em ordem, com zero nos meses vazios
- ranking do mês só tem categorias com gasto, do maior para o menor
- observador de orçamento avisa só quando uma categoria **passa a** estourar;
  trocar de mês não dispara aviso; depois de parado, não avisa mais

`test/formatadores_test.dart`

- normalização para busca remove acentos e caixa
- mês abreviado ("nov")

`test/widget_test.dart`

- buscar na aba Despesas filtra a lista na tela
- excluir e tocar em "Desfazer" devolve a despesa à lista
- lançar uma despesa que estoura o orçamento mostra o alerta, e "Ver resumo" abre a aba Resumo
- a aba Resumo desenha sem overflow num tamanho de celular

## Design técnico

**Store (`lib/state/app_store.dart`)**

| Novo | Tipo | Depende de |
|---|---|---|
| `textoBusca` | `signal<String>` | — |
| `despesasVisiveis` | `computed` (alterado) | `despesasDoMes`, `filtroCategoriaId`, `textoBusca` |
| `totaisUltimosMeses` | `computed` | `despesas`, `mesSelecionado` |
| `totalMesAnterior` | `computed` | `totaisUltimosMeses` |
| `variacaoSobreMesAnterior` | `computed` | `totalDoMes`, `totalMesAnterior` |
| `rankingDoMes` | `computed` | `categorias`, `totalPorCategoria` |
| `definirBusca()` | ação | — |
| `restaurarDespesa()` | ação | repositório (`inserir` com o id original) |
| `observarOrcamentosEstourados()` | `effect` | `mesSelecionado`, `categoriasEstouradas` |

O `effect` guarda o mês e os ids estourados da execução anterior. Só avisa as
categorias que entraram na lista **no mesmo mês**; trocar de mês só reinicia a
referência. O callback da tela só agenda o SnackBar para depois do frame (ele
não lê signal nenhum), por isso não precisa de `untracked` — a mutação manual
mostrou que envolvê-lo em `untracked` não mudava comportamento algum.

**Telas**

- `despesas_screen.dart` vira `StatefulWidget` (controller do campo de busca e
  um signal local `_buscando` que alterna o título da AppBar).
- `home_screen.dart` registra o observador de orçamento no `initState` e o
  desliga no `dispose`. O aviso é um SnackBar com a ação "Ver resumo", que troca
  o signal local `_aba`.
- `resumo_screen.dart` ganha a linha de comparação, o gráfico de rosca e o de
  meses. Gráficos sem pacote: `CustomPainter` (rosca) e `Container` (barras).

**SnackBar com ação**: neste Flutter o padrão é `persist: true` quando há ação
(o aviso nunca sumiria). Os dois SnackBars com ação usam `persist: false`.

## Passos

1. Testes do store e dos formatadores (vermelhos) → implementação no store.
2. Busca na aba Despesas.
3. Desfazer exclusão (lista e formulário).
4. Alerta de orçamento com `effect`.
5. Resumo: comparação, rosca, meses.
6. Testes de widget, `flutter analyze`, `flutter test`.
7. Atualizar `README.md` e `docs/guia-do-projeto.md`.

## Limitações conhecidas

- O alerta olha o mês **exibido**. Uma despesa lançada em outro mês que estoure
  o orçamento daquele mês não gera aviso (o formulário troca o mês depois de
  salvar, e a troca de mês reinicia a referência).
- A busca procura só dentro do mês selecionado, como o resto da aba.

## Questões em aberto (para a equipe)

- Próximas features que mudam o banco (versão 2 do schema, com `onUpgrade`):
  receitas, despesas fixas/recorrentes, ícone por categoria.
- Customização visual (fase seguinte).
