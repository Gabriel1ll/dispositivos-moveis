# Guia do projeto — consulta rápida

Documento de estudo da equipe para gravar os vídeos e responder à arguição.
Versão de 10 minutos: `docs/resumo-arguicao.md`.
Fiel ao código da branch `ian/desenvolvimento` em 02/12/2026. Instalação:
`README.md`. Arquitetura e construção do código, camada por camada:
`docs/arquitetura.md`.

**Índice:** [1. Em 30 segundos](#1-em-30-segundos) ·
[2. Requisitos × onde estão](#2-requisitos-do-trabalho--onde-estão) ·
[3. Funcionalidades](#3-funcionalidades--tela-signal-arquivo) ·
[4. Signals: cola](#4-signals-cola-rápida) ·
[5. Grafo de dependências](#5-o-grafo-de-dependências-do-store) ·
[6. Uma ação de ponta a ponta](#6-uma-ação-de-ponta-a-ponta) ·
[7. Persistência](#7-persistência) ·
[8. Decisões](#8-decisões-técnicas-em-uma-linha) ·
[9. Perguntas prováveis](#9-perguntas-prováveis) ·
[10. Testes](#10-testes-e-como-sabemos-que-funciona) ·
[11. Histórico](#11-histórico-do-desenvolvimento) ·
[12. Relato de IA](#12-relato-do-uso-de-ia) ·
[13. Roteiros](#13-roteiro-dos-vídeos) ·
[14. Limitações](#14-limitações-e-próximos-passos)

---

## 1. Em 30 segundos

**Cofrinho** é um app de controle de gastos pessoais em Flutter. O usuário cria
**categorias** (com cor e orçamento mensal) e lança **despesas** (descrição,
valor, data, categoria). O app mostra os gastos do mês, avisa quando uma
categoria passa do orçamento e resume o mês com gráficos.

- **2 CRUDs:** Categoria e Despesa (1 categoria : N despesas).
- **Persistência:** SQLite no aparelho (`sqflite`).
- **Recurso técnico:** Flutter Signals — `signal`, `computed`, `effect`,
  `batch`, `SignalBuilder`, `peek`.
- **Frase-chave:** *o banco é a fonte da verdade; os signals são a cópia em
  memória que a tela observa. Nenhuma tela calcula nada nem é "avisada na mão".*

## 2. Requisitos do trabalho × onde estão

| Requisito | Onde está no app | Onde está no código |
|---|---|---|
| CRUD 1 — Categoria | aba **Categorias**: "Nova categoria", tocar edita, lixeira exclui | `categorias_screen.dart`, `categoria_form_screen.dart`, `categoria_repository.dart` |
| CRUD 2 — Despesa | aba **Despesas**: "Nova despesa", tocar edita, deslizar exclui | `despesas_screen.dart`, `despesa_form_screen.dart`, `despesa_repository.dart` |
| Persistência | fechar e reabrir: tudo continua | `app_database.dart` (arquivo `cofrinho.db`), `main.dart` chama `store.carregar()` |
| Recurso técnico | tudo que se atualiza sozinho: totais, barras, alerta, gráficos | `lib/state/app_store.dart` + `SignalBuilder` nas telas |

## 3. Funcionalidades → tela, signal, arquivo

| Funcionalidade | O usuário faz | Signals envolvidos | Arquivo |
|---|---|---|---|
| Lista do mês + total | abre a aba Despesas | `despesasDoMes`, `despesasVisiveis`, `totalVisivel` (computed) | `despesas_screen.dart` |
| Trocar de mês | ‹ › no topo de qualquer aba | `mesSelecionado` (signal global) | `seletor_mes.dart` |
| Filtro por categoria | toca num chip | `filtroCategoriaId` (signal) | `despesas_screen.dart` |
| **Busca por descrição** ★ | lupa na AppBar, digita | `textoBusca` (signal) → `despesasVisiveis`; `_buscando` (signal local) | `despesas_screen.dart` |
| **Desfazer exclusão** ★ | desliza → "Desfazer" | ação `restaurarDespesa` | `dialogos.dart`, `app_store.dart` |
| Barra de orçamento | aba Categorias | `totalPorCategoria` (computed) | `categorias_screen.dart` |
| **Alerta de orçamento** ★ | lança despesa que estoura | `observarOrcamentosEstourados` (**effect**) | `home_screen.dart`, `app_store.dart` |
| Indicadores do mês | aba Resumo | `totalDoMes`, `orcamentoTotal`, `mediaDiaria`, `maiorDespesa` | `resumo_screen.dart` |
| **Comparação com o mês anterior** ★ | aba Resumo ("7% abaixo de novembro") | `totalMesAnterior`, `variacaoSobreMesAnterior` | `resumo_screen.dart` |
| **Rosca por categoria** ★ | aba Resumo | `rankingDoMes` | `grafico_rosca.dart` |
| **Últimos 6 meses** ★ | aba Resumo; tocar numa barra troca o mês | `totaisUltimosMeses` | `grafico_meses.dart` |
| Prévia da categoria | digita o nome no formulário | `_nomeDigitado`, `_cor` (locais), `_rotuloPreview` (computed local) | `categoria_form_screen.dart` |

★ = acrescentado em 02/12 para a Entrega 2 (plano `.planning/001-funcionalidades-entrega-2.md`).

## 4. Signals: cola rápida

| Conceito | O que é | Exemplo no projeto |
|---|---|---|
| `signal(v)` | caixa reativa com um valor que **nós** escrevemos | `categorias`, `despesas`, `mesSelecionado`, `filtroCategoriaId`, `textoBusca` |
| `computed(() => …)` | valor **derivado**, só leitura. Preguiçoso (só calcula quando alguém lê) e em cache (só recalcula quando uma dependência muda) | `totalDoMes`, `categoriasEstouradas`, `rankingDoMes`, `totaisUltimosMeses` |
| `effect(() => …)` | **reação com efeito colateral**. Roda na hora, e de novo a cada mudança do que leu. Devolve uma função para desligar | `observarOrcamentosEstourados` → mostra o SnackBar de alerta |
| `batch(() => …)` | várias escritas viram **uma** notificação | `carregar()`, `removerCategoria()` |
| `SignalBuilder` | widget que reconstrói **só o seu pedaço** quando um signal lido no `builder` muda | todas as telas |
| `.peek()` | lê sem se inscrever | formulário de despesa (sugestão de data e categoria), texto do alerta |
| `.dispose()` / cleanup | libera signals e effects locais quando a tela fecha | `dispose()` dos formulários, da Home e da aba Despesas |

**computed × effect, numa frase:** computed *calcula um valor* para alguém ler;
effect *faz algo acontecer* quando algo muda, mesmo sem ninguém ler.

**A regra de ouro do `SignalBuilder`:** ele só "enxerga" os signals lidos
**dentro do `builder`**. Por isso as telas leem os `.value` ali e passam
valores prontos aos widgets filhos. Filho que lê `.value` no próprio `build`
não se inscreve, e a tela para de atualizar (foi o primeiro bug do projeto).

## 5. O grafo de dependências do store

Setas = "é calculado a partir de". Mudar um signal da esquerda faz os
computeds da direita ficarem "sujos". Só os que alguém está lendo recalculam.

```
SIGNAIS DE ORIGEM          COMPUTEDS                                     QUEM LÊ
─────────────────          ─────────                                     ───────
despesas ─────────┬──► despesasDoMes ──┬──► despesasVisiveis ─► totalVisivel   lista + cartão (Despesas)
mesSelecionado ───┤                    │      ▲   ▲
                  │                    │      │   └── textoBusca
                  │                    │      └────── filtroCategoriaId
                  │                    ├──► totalDoMes ──────────────┐         Resumo
                  │                    ├──► maiorDespesa, mediaDiaria│         Resumo
                  │                    └──► totalPorCategoria ─┬─► categoriasEstouradas ─► EFFECT (alerta)
                  │                                            └─► rankingDoMes ─► rosca + ranking
                  └──► totaisUltimosMeses ─► totalMesAnterior ─► variacaoSobreMesAnterior ◄─ totalDoMes
categorias ───────────► categoriaPorId, orcamentoTotal, categoriasEstouradas, rankingDoMes
```

Exemplo para falar: *"Quando eu salvo uma despesa, o store só troca a lista
`despesas`. Total do mês, barra da categoria, ranking, rosca, gráfico de meses
e alerta se atualizam sozinhos, porque todos são computeds (ou um effect) que
dependem dessa lista."*

## 6. Uma ação de ponta a ponta

**Lançar uma despesa que estoura o orçamento de Lazer:**

```
1. Formulário ── store.salvarDespesa(despesa)
2. Store ─────── despesaRepo.inserir()  →  INSERT no SQLite (fonte da verdade)
3. Store ─────── despesas.value = [...lista, nova]      ← único signal escrito
4. Signals ───── despesasDoMes → totalPorCategoria → categoriasEstouradas ficam "sujos"
5. Effect ────── observarOrcamentosEstourados roda: Lazer não estava na lista antes
                 → chama a HomeScreen, que agenda o SnackBar para depois do frame
6. Formulário ── fecha e mostra "Despesa salva"
7. Próximo frame: o alerta substitui a mensagem: "Lazer passou do orçamento: R$ 220,00 de R$ 200,00"
8. SignalBuilders que leram esses valores reconstroem: lista, cartão do total,
   barra de Lazer (Categorias), indicadores, rosca e meses (Resumo)
```

Por que o alerta espera o frame? Se aparecesse na hora (passo 5), o
"Despesa salva" do passo 6 o esconderia.

**Como o effect sabe que é novidade?** Ele guarda o mês e as categorias que já
estavam estouradas na execução anterior. Avisa só as que entraram na lista
**no mesmo mês**. Trocar de mês só reinicia a referência, porque ver um estouro
antigo não é uma despesa nova.

## 7. Persistência

```sql
CREATE TABLE categorias (
  id                 INTEGER PRIMARY KEY AUTOINCREMENT,
  nome               TEXT    NOT NULL,
  cor                INTEGER NOT NULL,           -- ARGB
  orcamento_centavos INTEGER NOT NULL DEFAULT 0  -- 0 = sem orçamento
);
CREATE TABLE despesas (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  descricao      TEXT    NOT NULL,
  valor_centavos INTEGER NOT NULL CHECK (valor_centavos > 0),
  data           TEXT    NOT NULL,               -- 'AAAA-MM-DD'
  categoria_id   INTEGER NOT NULL REFERENCES categorias(id) ON DELETE CASCADE
);
```

- **Onde fica:** `cofrinho.db`, na pasta privada do app (`getDatabasesPath()`).
  Só some se o app for desinstalado ou os dados forem limpos.
- **Quando é lido:** uma vez, ao abrir (`main.dart` → `store.carregar()`, com
  `batch` para a tela não ver um estado "meio carregado").
- **Quando é escrito:** em toda ação de CRUD, **antes** de atualizar o signal.
- **Primeira abertura:** cria 4 categorias de exemplo.
- **Cascata:** excluir uma categoria apaga as despesas dela. Para isso o
  `PRAGMA foreign_keys = ON` é obrigatório, porque o SQLite vem com as chaves
  estrangeiras desligadas.
- **Repositórios com interface:** o store não conhece SQL. Nos testes, o SQLite
  é trocado por repositórios em memória (`test/fakes.dart`).

## 8. Decisões técnicas em uma linha

1. **Dinheiro em centavos (`int`)**, porque `0.1 + 0.2 != 0.3` em `double`.
2. **Modelos e listas imutáveis**, porque o signal só notifica quando recebe um
   valor novo; `lista.add()` não avisaria ninguém.
3. **Derivado é `computed`**: a tela nunca calcula, só desenha.
4. **Exclusão otimista** de despesa: o `Dismissible` exige que o item saia
   na hora. Se o banco falhar, a lista volta (testado).
5. **Desfazer = reinserir com o mesmo id.** O `AUTOINCREMENT` aceita um id
   explícito que não está em uso.
6. **Tudo em memória, filtros em computed**: centenas ou milhares de despesas
   pesam pouco. Com muito mais dados, o certo seria consultar por mês no SQL.
7. **Data como texto ISO** (`2026-12-02`): ordena certo como texto.
8. **InheritedWidget (`StoreScope`) em vez de pacote de injeção**: só entrega a
   referência. A reatividade vem dos signals.
9. **Gráficos sem biblioteca**: a rosca é um `CustomPainter` (arcos com
   `drawArc`) e as barras são `AnimatedContainer`. Menos dependências e mais
   fácil de explicar.
10. **SnackBar com ação usa `persist: false`**: nesta versão do Flutter, um
    SnackBar com botão fica na tela para sempre por padrão.
11. **Sem efeito ao rolar além da borda** (`overscroll: false` no
    `MaterialApp`): o esticamento do Android 12+ deformava a tela inteira com
    o trackpad do Mac no emulador. A lista agora só para na borda.

## 9. Perguntas prováveis

**O que é um signal?** Uma caixa reativa. Quem lê `.value` dentro de um
`computed`, `effect` ou `SignalBuilder` fica inscrito automaticamente e é
avisado quando o valor muda.

**Diferença entre signal e computed?** O `signal` é escrito por nós. O
`computed` é só leitura, derivado de outros signals, preguiçoso e em cache.

**E o effect? Onde vocês usam?** No alerta de orçamento
(`observarOrcamentosEstourados`). Ele observa `categoriasEstouradas` e
`mesSelecionado`. Quando uma categoria passa a estourar, chama a HomeScreen,
que mostra o aviso. A HomeScreen liga o effect no `initState` e o desliga no
`dispose`.

**Por que não `setState`?** O `setState` reconstrói o widget inteiro e só vale
dentro dele. Com signals o estado é compartilhado entre telas e só o trecho
que leu o valor reconstrói. A aba Resumo nunca é avisada "na mão" de que uma
despesa foi criada.

**E comparado a Provider, Riverpod ou BLoC?** Menos cerimônia (sem
`notifyListeners`, streams ou eventos), dependências rastreadas sozinhas e
rebuild granular. Em compensação, a organização fica a cargo da equipe. Aqui
ela está concentrada no `AppStore`.

**Como funciona a busca?** O campo escreve no signal `textoBusca`. O computed
`despesasVisiveis` combina mês, categoria e busca, e ignora maiúsculas e
acentos ("pao" acha "Pão"). A cada letra, só a lista e o cartão do total
reconstroem.

**O "Desfazer" grava no banco?** Sim. A exclusão já apagou do SQLite.
"Desfazer" chama `restaurarDespesa`, que reinsere com o mesmo id e devolve à
lista. Os totais voltam sozinhos.

**Por que tocar numa barra do gráfico muda todas as abas?** Porque a barra
escreve em `mesSelecionado`, um signal **global** do store, lido pelo seletor
de mês das três abas.

**Computed pode depender de computed?** Pode, e é o que forma o grafo da
seção 5. `variacaoSobreMesAnterior` lê `totalDoMes` e `totalMesAnterior`, que
por sua vez lê `totaisUltimosMeses`.

**Por que não aparece percentual quando o mês anterior não teve gasto?**
Seria divisão por zero. O computed devolve `null` e a tela não mostra a linha.

**Para que serve o `batch`?** Agrupa escritas numa notificação só. Em
`removerCategoria` mudam três signals. Sem `batch` a tela poderia reconstruir
três vezes e passar por um estado inconsistente.

**O que acontece ao excluir uma categoria com despesas?** O app avisa quantas
despesas vão junto. O SQLite apaga por `ON DELETE CASCADE` e o store remove as
mesmas despesas do signal, dentro de um `batch`.

**Onde ficam os dados e quando são lidos?** Seção 7.

**Como vocês verificaram o código gerado com IA?** Seção 10 e seção 12.

## 10. Testes e como sabemos que funciona

`flutter test` → **41 testes, todos passando** · `flutter analyze` → sem problemas.

| Arquivo | O que protege |
|---|---|
| `test/app_store_test.dart` (25) | computeds do mês, troca de mês e virada de ano, filtro, busca, CRUD das duas entidades, cascata, rollback da exclusão otimista, restaurar, histórico de 6 meses, variação, ranking, **effect** do alerta |
| `test/formatadores_test.dart` (8) | R$, leitura de valores digitados, datas, nomes de mês, normalização da busca |
| `test/widget_test.dart` (1) | a tela reage a mudanças no store sem `setState` |
| `test/telas_entrega_2_test.dart` (6) | busca na tela, desfazer, alerta + "Ver resumo", Resumo sem overflow **no tamanho de um celular**, toque na barra troca o mês |
| `test/rolagem_test.dart` (1) | puxar além do topo do Resumo não estica nem move o conteúdo |

**Teste que testa de verdade (mutação manual).** Estragamos de propósito as
linhas mais delicadas para ver se algum teste ficava vermelho:

| Linha estragada | Resultado |
|---|---|
| tirar a guarda de mês do effect | teste vermelho ✔ |
| esquecer quais categorias já estavam estouradas | teste vermelho ✔ |
| buscar sem normalizar acentos | teste vermelho ✔ |
| tirar um `untracked` do effect | nada mudou → o `untracked` era desnecessário e **foi removido** |

**Verificação visual.** Sem emulador na máquina de desenvolvimento, as telas
foram renderizadas pelo motor de testes do Flutter em tamanho de celular
(360 × 780), com as fontes reais, e conferidas imagem por imagem.

**Teste manual que falta (fazer antes de gravar):** cada CRUD no celular e
fechar/reabrir o app para conferir a persistência.

## 11. Histórico do desenvolvimento

| Data | Quem | O quê |
|---|---|---|
| 24/11/2026 | Gabriel | Commit inicial: estrutura completa com 2 CRUDs, SQLite, store com signals, 3 abas, 18 testes, `README`, `PROPOSTA`, `ENTREGAS_2_E_3` |
| 25/11/2026 | equipe | Entrega 1 (proposta) |
| 02/12/2026 | Ian (com Claude Code) | Branch `ian/desenvolvimento`. Análise do projeto, `CLAUDE.md` (regras para o agente de IA), plano `.planning/001`, 6 funcionalidades novas com testes primeiro, rolagem sem distorção nas bordas (18 → 41 testes), este guia |

## 12. Relato do uso de IA

Texto completo, pronto para colar na entrega: `docs/entregas.md`, Entrega 2.
Para a arguição, o essencial em três frases:

- **Ferramenta:** Claude Code (agente de programação no terminal), seguindo as
  regras do `CLAUDE.md`, numa branch separada; a equipe aprova escopo e commits.
- **Verificação:** teste escrito antes do código, 41 testes e `flutter analyze`
  a cada mudança, teste do teste (seção 10), telas conferidas em tamanho de
  celular e no aparelho.
- **O que a verificação pegou:** o bug do `SignalBuilder` da primeira versão,
  uma conta errada num teste, um `untracked` inútil e o SnackBar que nunca
  sumiria.

## 13. Roteiro dos vídeos

Roteiro da Entrega 2 (até 3 min), com o preparo, as falas e o que conferir em
cada cena: `docs/roteiro-video-entrega-2.md`. Roteiro provisório da Entrega 3
(até 2 min): `docs/entregas.md`.

## 14. Limitações e próximos passos

- O alerta olha o **mês exibido**. Despesa lançada em outro mês que estoure o
  orçamento daquele mês não gera aviso.
- A busca procura só no mês selecionado.
- Não há teste automático contra o SQLite de verdade (os testes usam
  repositórios em memória). A persistência é verificada à mão.
- **Próximas ideias (mudam o banco, precisam de decisão da equipe):**
  receitas e saldo, despesas fixas/recorrentes, ícone por categoria.
- **Customização visual** (próxima fase): um tema único, documentado em
  `docs/design.md` antes de aplicado (ver `CLAUDE.md` §6).
