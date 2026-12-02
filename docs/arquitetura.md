# Arquitetura e construção do Cofrinho

Como o app foi construído, camada por camada, para consultar antes e durante a
arguição. A arquitetura é **simples de propósito**: quatro camadas, cada uma
com uma responsabilidade, e um único lugar para o estado.

Complementos no `docs/guia-do-projeto.md`: o grafo dos signals (seção 5), uma
ação de ponta a ponta (seção 6), o banco (seção 7) e as perguntas sobre Signals
(seção 9).

---

## 1. A resposta curta

> **Qual é a arquitetura do app?**
> Uma arquitetura em camadas com fluxo de dados em um sentido só. A tela chama
> uma ação do store. O store grava no SQLite através de um repositório e
> atualiza um signal. Os valores derivados (`computed`) se recalculam, e só os
> trechos de tela que dependem deles são redesenhados.

```
  toque do usuário
        │
        ▼
┌──────────────────┐   ação (ex.: salvarDespesa)   ┌──────────────────┐
│ Telas e widgets  │ ─────────────────────────────►│ Estado: AppStore │
│ lib/screens      │                               │ lib/state        │
│ lib/widgets      │ ◄──── signals e computeds ─── │ signals, computed│
└──────────────────┘   (SignalBuilder redesenha)   │ effect, ações    │
                                                   └────────┬─────────┘
                                                            │ inserir / atualizar /
                                                            │ remover / listar
                                                            ▼
                                                   ┌──────────────────┐
                                                   │ Dados:           │
                                                   │ repositórios     │
                                                   │ lib/data         │──► SQLite (cofrinho.db)
                                                   └──────────────────┘
        Modelos (lib/models) e formatadores (lib/util) são usados por todas.
```

**Se perguntarem "é MVC, MVVM…?"**: o mais próximo é **MVVM**.
- **Model:** os modelos e os repositórios.
- **ViewModel:** o `AppStore`, que guarda o estado observável e as ações.
- **View:** as telas.

A diferença é que existe **um único store para o app inteiro**, e não um
ViewModel por tela. Com duas entidades e três abas que compartilham o mesmo
mês, isso é mais simples.

---

## 2. As camadas e quem conhece quem

Cada camada só usa as que estão abaixo dela. Isso foi conferido nos imports:

| Camada | Pasta | Responsabilidade | Usa |
|---|---|---|---|
| Telas | `lib/screens` | desenhar, ler o estado, chamar ações | estado, widgets, modelos, util |
| Componentes | `lib/widgets` | peças reutilizáveis de tela | util (e o `SeletorMes` lê o store) |
| Estado | `lib/state` | signals, computeds, effect e ações | dados, modelos, util |
| Dados | `lib/data` | abrir o banco e fazer o CRUD em SQL | modelos |
| Modelos | `lib/models` | as entidades `Categoria` e `Despesa` | nada |
| Utilitários | `lib/util` | formatar e ler dinheiro, datas e texto | nada |

Consequências práticas:
- **A tela não sabe que existe SQLite.** Ela chama `store.salvarDespesa(...)`
  e pronto.
- **O store não sabe SQL.** Ele fala com uma interface
  (`DespesaRepository`), não com o banco.
- **Os modelos não dependem de nada**, nem do Flutter. São classes Dart puras.

---

## 3. Mapa dos arquivos

```
lib/
├── main.dart                     inicialização: abre o banco, cria o store, carrega os dados
├── app.dart                      MaterialApp: tema Material 3, português, StoreScope
├── models/
│   ├── categoria.dart            entidade 1 + paleta de cores + categorias iniciais
│   └── despesa.dart              entidade 2 + conversão de data para texto
├── data/
│   ├── app_database.dart         abre o SQLite, cria as tabelas e as categorias iniciais
│   ├── categoria_repository.dart interface do CRUD de categorias + versão SQLite
│   ├── despesa_repository.dart   interface do CRUD de despesas + versão SQLite
│   └── desktop_sqlite.dart       liga o SQLite no Windows/Linux (só para testar no PC)
├── state/
│   ├── app_store.dart            ★ o estado do app: signals, computeds, effect e ações
│   └── store_scope.dart          entrega o store a qualquer tela (InheritedWidget)
├── screens/
│   ├── home_screen.dart          as 3 abas + liga o alerta de orçamento (effect)
│   ├── despesas_screen.dart      lista do mês, total, filtro, busca, deslizar para excluir
│   ├── despesa_form_screen.dart  criar e editar despesa
│   ├── categorias_screen.dart    lista de categorias com a barra de orçamento
│   ├── categoria_form_screen.dart criar e editar categoria, com prévia ao vivo
│   └── resumo_screen.dart        indicadores, alerta, rosca, ranking, últimos 6 meses
├── widgets/
│   ├── seletor_mes.dart          "‹ Dezembro de 2026 ›", usado nas abas
│   ├── grafico_rosca.dart        rosca desenhada à mão (CustomPainter)
│   ├── grafico_meses.dart        barras dos últimos meses (AnimatedContainer)
│   └── dialogos.dart             confirmação de exclusão e mensagens (com "Desfazer")
└── util/
    └── formatadores.dart         R$, valores digitados, datas, nomes de mês, busca sem acento

test/
├── fakes.dart                    repositórios em memória (substituem o SQLite nos testes)
├── app_store_test.dart           regras do store (25 testes)
├── formatadores_test.dart        formatação e leitura de valores (8)
├── widget_test.dart              a tela reage ao store sem setState (1)
├── telas_entrega_2_test.dart     telas da Entrega 2 no tamanho de um celular (6)
└── rolagem_test.dart             rolar além da borda não distorce a tela (1)
```

---

## 4. Como o app começa (`main.dart`)

1. `WidgetsFlutterBinding.ensureInitialized()`: o plugin do SQLite precisa do
   Flutter pronto antes do `runApp`.
2. `configurarSqliteNoDesktop()`: no Windows e no Linux troca para a versão FFI
   do SQLite. No Android, iOS e macOS não faz nada.
3. `AppDatabase.abrir()`: abre o `cofrinho.db`. Na primeira vez cria as tabelas
   e as 4 categorias iniciais.
4. `AppStore(categoriaRepo: ..., despesaRepo: ...)`: o store recebe os
   repositórios **pelo construtor** (injeção de dependência). Nos testes, ele
   recebe os repositórios em memória.
5. `await store.carregar()`: lê tudo do banco **antes** da primeira tela, com
   `batch`, para não aparecer uma tela "meio carregada".
6. `runApp(CofrinhoApp(store: store))`: `StoreScope` → `MaterialApp` →
   `HomeScreen`.

---

## 5. Modelos (`lib/models`)

`Categoria` (nome, cor, orçamento) e `Despesa` (descrição, valor, data,
categoria). As duas seguem o mesmo molde:

- **Imutáveis**: campos `final` e construtor `const`. Para alterar, cria-se
  uma cópia com `copyWith`. Isso combina com Signals: o signal só avisa os
  dependentes quando recebe um valor **novo**.
- **`==` e `hashCode` por valor**: duas categorias com os mesmos dados são
  iguais. Isso serve para comparar e para os testes.
- **`id` nulo = ainda não salvo.** O store usa isso para decidir entre inserir
  e atualizar.
- **`toMap` e `fromMap`**: convertem de e para uma linha da tabela. Só os
  modelos conhecem os nomes das colunas.
- **Dinheiro em centavos (`int`)**: R$ 12,34 vira `1234`. Em `double`,
  `0.1 + 0.2` não dá `0.3`.
- **Data como texto `AAAA-MM-DD`**: ordena certo no SQLite mesmo sendo texto.
- **Relacionamento 1:N**: `Despesa.categoriaId` aponta para `Categoria.id`.

---

## 6. Dados (`lib/data`)

**`AppDatabase`**
- Abre o banco na versão 1.
- Liga as chaves estrangeiras (`PRAGMA foreign_keys = ON`) em toda abertura,
  porque o SQLite vem com elas desligadas.
- Na criação, monta as duas tabelas, um índice por data e as categorias
  iniciais.
- As tabelas estão na seção 7 do guia.

**Repositórios: uma interface e uma implementação**

```dart
abstract class DespesaRepository {        // o contrato que o store conhece
  Future<List<Despesa>> listar();
  Future<Despesa> inserir(Despesa despesa);
  Future<void> atualizar(Despesa despesa);
  Future<void> remover(int id);
}
class SqliteDespesaRepository implements DespesaRepository { ... }  // o app
class FakeDespesaRepository implements DespesaRepository { ... }    // os testes
```

Por que a interface:
- **Testes rápidos e confiáveis.** Os testes do store rodam com listas em
  memória, sem banco.
- **Troca de armazenamento sem mexer no store.** Se um dia os dados fossem
  para um servidor, bastaria outra implementação.

Detalhes que costumam cair na arguição:
- **Consultas parametrizadas** (`where: 'id = ?', whereArgs: [id]`): o valor
  nunca é colado no texto do SQL, o que evita SQL injection.
- **Ordenação no banco**: categorias por nome sem diferenciar maiúsculas e
  despesas da mais recente para a mais antiga.
- **Excluir categoria apaga as despesas dela** por `ON DELETE CASCADE`. O
  repositório só apaga a categoria; o banco faz o resto.
- **Dois "batch" diferentes:**
  - `db.batch()` do sqflite junta **comandos SQL** (usado ao criar as
    categorias iniciais).
  - `batch()` do Signals junta **atualizações de estado** numa notificação só.

---

## 7. Estado (`lib/state`)

### `AppStore`, o centro do app

Organizado em três blocos, nesta ordem no arquivo:

1. **Signals de origem**: o estado que muda por ação do usuário.
   - `categorias` e `despesas`: as listas carregadas do banco.
   - `mesSelecionado`, `filtroCategoriaId` e `textoBusca`.
2. **Computeds**: tudo o que é calculado a partir dos de origem.
   - Do mês: despesas do mês, visíveis, totais, por categoria, estouradas,
     maior despesa, média diária.
   - Do histórico: últimos 6 meses, mês anterior, variação, ranking.
   - O grafo completo está na seção 5 do guia.
3. **Ações**: os únicos métodos que mudam o estado.

| Ação | O que faz |
|---|---|
| `carregar()` | lê categorias e despesas do banco e preenche os signals com `batch` |
| `salvarCategoria(c)` / `salvarDespesa(d)` | sem id: insere; com id: atualiza. Grava no banco e depois troca a lista |
| `removerCategoria(id)` | apaga no banco e, num `batch`, tira a categoria, as despesas dela e o filtro se apontava para ela |
| `removerDespesa(id)` | **exclusão otimista**: tira da lista na hora e apaga no banco. Se o banco falhar, a lista volta ao que era |
| `restaurarDespesa(d)` | o "Desfazer": reinsere com o mesmo id |
| `nomeDeCategoriaEmUso(nome)` | usado pela validação do formulário de categoria |
| `mudarMes(±1)` / `irParaMes(data)` | navegação entre meses |
| `alternarFiltro(id)` / `definirBusca(texto)` | filtro e busca da aba Despesas |
| `observarOrcamentosEstourados(callback)` | cria o `effect` do alerta de orçamento e devolve a função que o desliga |

**Regras que o store sempre segue:**
- **Banco primeiro, signal depois.** Se a gravação falhar, a tela não mostra
  algo que não foi salvo. A exceção é a exclusão otimista, que tem o caminho
  de volta.
- **Sempre uma lista nova** (`[...lista, nova]`), nunca `lista.add()`. Alterar
  a lista existente não avisaria ninguém.
- **A ordenação fica no store**: depois de cada inserção, a lista é reordenada.
  As telas só desenham.

**Por que um store só?** O app tem duas entidades e as três abas compartilham
o mesmo estado (mês, despesas, categorias). Um lugar só para procurar qualquer
regra. Se o app crescesse, o natural seria dividir por assunto, por exemplo um
store de despesas e outro de categorias.

### `StoreScope`: como as telas encontram o store

Um `InheritedWidget` no topo do app que só **entrega a referência** do store. A
reatividade não vem dele, vem dos signals.

- `StoreScope.of(context)`: dentro do `build`.
- `StoreScope.read(context)`: fora do `build` (`initState`, botões, callbacks).
  Não registra dependência.

Por que não Provider ou get_it: para entregar uma referência, o próprio Flutter
já resolve, sem dependência a mais.

---

## 8. Telas (`lib/screens`) e componentes (`lib/widgets`)

### Navegação

- `HomeScreen` tem uma `NavigationBar` com 3 abas e um **`IndexedStack`**,
  que mantém as três telas vivas: a rolagem e a busca não se perdem ao trocar
  de aba.
- A aba atual é um **signal local** (`_aba`). Tocar numa aba muda o signal e o
  `SignalBuilder` redesenha, sem `setState`.
- Os formulários abrem com `Navigator.push` e fecham com `pop`. Com três abas e
  dois formulários, rotas nomeadas seriam cerimônia demais.

### Padrão das telas de lista

- Pegam o store com `StoreScope.of(context)`.
- São divididas em **widgets privados**, cada um com seu `SignalBuilder`:
  `_CartaoTotal`, `_FiltroCategorias`, `_ListaDespesas`, `_ListaVazia`. É isso
  que torna a atualização granular: ao digitar na busca, só a lista e o cartão
  do total redesenham.
- `CategoriasScreen` e `ResumoScreen` são `StatelessWidget`. `DespesasScreen` é
  `StatefulWidget` só por causa da busca: o controller do campo e o signal
  `_buscando` precisam de `dispose`.

### Padrão dos formulários

Os dois formulários (`DespesaFormScreen`, `CategoriaFormScreen`) seguem o mesmo
roteiro:

1. **Campos de texto** com `TextEditingController`. **O resto do estado local
   em signals**: data, categoria escolhida, cor, "salvando", erro de
   categoria.
2. **Valores iniciais com `peek()`**: o formulário de despesa já começa com o
   mês e o filtro atuais, sem se inscrever neles.
3. **`Form` + `validator`** em cada campo:
   - Nome: obrigatório, até 30 caracteres, sem repetir.
   - Descrição: obrigatória, até 60 caracteres.
   - Valor: maior que zero.
   - Categoria: obrigatória.
4. **Salvar:**
   1. valida;
   2. monta um modelo imutável;
   3. `_salvando = true`, e o botão fica desabilitado, o que evita toque duplo;
   4. `await store.salvar...`;
   5. fecha a tela e mostra "Despesa salva".
   - Se der erro, mostra "Erro ao salvar a despesa" e o formulário continua
     aberto.
   - Depois de cada `await`, confere `mounted` antes de usar o `context`.
5. **`dispose`** de todos os controllers e signals locais.

**A prévia da categoria** mostra o caminho completo de um signal local:
- O campo "Nome" escreve no signal `_nomeDigitado`.
- Um `computed` (`_rotuloPreview`) deriva o texto.
- Um `SignalBuilder` redesenha só o chip da prévia.

### Onde cada estado mora

| Pergunta | Mora em | Exemplos |
|---|---|---|
| Mais de uma tela lê? | store (global) | mês, despesas, categorias, filtro, busca |
| Só uma tela se importa? | signal local da tela | aba atual, busca aberta, "salvando", cor escolhida |

### Componentes

- **`GraficoRosca` e `GraficoMeses` não conhecem o store.** Recebem os dados e
  uma função por parâmetro, por exemplo `aoEscolherMes`. Quem decide o que
  fazer é a tela, o que deixa os gráficos fáceis de testar e reutilizar.
- **`SeletorMes` lê o store direto**, porque é o mesmo em todas as abas.
- **`dialogos.dart`** concentra a confirmação de exclusão (devolve
  `Future<bool>`) e as mensagens, com ou sem "Desfazer".
- **Gráficos sem biblioteca:** a rosca é um `CustomPainter` com `drawArc`, e as
  barras são `AnimatedContainer`.

### Tema, idioma e rolagem

Material 3 com cor-base verde (`colorSchemeSeed`), tema claro e escuro, e
`pt-BR` no calendário e nos textos padrão do Material.

A rolagem não tem efeito nas bordas: `MaterialScrollBehavior().copyWith(overscroll: false)`
no `MaterialApp`. O padrão do Android 12+ com Material 3 estica o conteúdo
quando a rolagem passa do fim, e com o trackpad do Mac no emulador a tela
inteira se deformava. Como fica no `MaterialApp`, vale para todas as listas.

---

## 9. Erros e casos de borda

| Situação | Como o app trata |
|---|---|
| Banco falha ao salvar | o store não atualiza o signal; o formulário mostra o erro e continua aberto |
| Banco falha ao excluir deslizando | a lista volta ao que era (rollback) e a tela mostra "Erro ao excluir a despesa" |
| "Desfazer" falha | mensagem "Não foi possível desfazer a exclusão." |
| Valor zero ou negativo | barrado no formulário **e** no banco (`CHECK (valor_centavos > 0)`) |
| Nome de categoria repetido | barrado no formulário (`nomeDeCategoriaEmUso`) |
| Mês anterior sem gasto | a variação seria divisão por zero: o computed devolve `null` e a linha some |
| Mês sem despesas | as telas mostram um estado vazio com a próxima ação |
| Tela fechada durante um `await` | `if (!mounted) return` antes de usar o `context` |

---

## 10. Testes como parte da arquitetura

A divisão em camadas é o que permite testar sem banco nem celular:

- **Regras do store** (`app_store_test.dart`): o store é criado com os
  repositórios em memória (`fakes.dart`). Muda-se um signal e confere-se o
  computed.
- **Formatadores** (`formatadores_test.dart`): funções puras, entrada → saída.
- **Telas** (`widget_test.dart`, `telas_entrega_2_test.dart`,
  `rolagem_test.dart`): o app inteiro
  com os repositórios em memória, inclusive no tamanho de um celular.

Os números e a verificação por mutação estão na seção 10 do guia.

---

## 11. Por que assim, e não de outro jeito

| Escolha | Alternativa | Por quê |
|---|---|---|
| Um `AppStore` | um store por tela ou por entidade | estado compartilhado entre as abas; app pequeno |
| Repositório com interface | SQL direto no store | testes sem banco; o store não sabe SQL |
| Store sem camada de "serviços" ou "casos de uso" | Clean Architecture completa | as regras cabem no store; mais camadas seriam cerimônia para duas entidades |
| `InheritedWidget` | Provider, get_it | só precisamos entregar uma referência |
| `Navigator.push` | rotas nomeadas, go_router | três abas e dois formulários |
| `IndexedStack` | trocar a tela a cada aba | mantém rolagem e busca entre as abas |
| Tudo em memória, filtros em `computed` | consultar o banco a cada filtro | poucas centenas de despesas cabem com folga; com muito mais, o certo seria buscar por mês no SQL |
| Banco na versão 1, sem `onUpgrade` | migrações desde já | o esquema ainda não mudou; se mudar, sobe a versão e escreve o `onUpgrade` |

---

## 12. Perguntas prováveis sobre arquitetura

**Onde ficam as regras de negócio?**
Em três lugares, cada um com seu papel:
- **No store:** totais, estouro de orçamento e as ações.
- **No formulário:** validação de cada campo.
- **No banco:** integridade, com a chave estrangeira, o `CASCADE` e o
  `CHECK`.

**Por que separar o repositório do store?**
O store fica sem SQL e pode ser testado com repositórios em memória.

**Como a aba Resumo fica sabendo de uma despesa nova?**
Ela não é avisada por ninguém. Os números dela são `computed` que dependem do
signal `despesas`. Quando a lista muda, eles se recalculam e o `SignalBuilder`
redesenha. Ver seção 6 do guia.

**O que acontece se o banco falhar ao salvar?**
O store grava primeiro e só depois atualiza o signal. Se a gravação lança um
erro, o signal não muda, e o formulário mostra a mensagem e continua aberto.

**Se não usam `setState`, por que existem `StatefulWidget`?**
Por causa do ciclo de vida: `initState` e `dispose`.
- Eles criam e liberam os controllers de texto e os signals locais.
- A `HomeScreen` liga o effect do alerta ao abrir e desliga ao fechar.

**Como evitam vazamento de memória?**
- Todo controller e todo signal local tem `dispose`.
- O effect devolve uma função de limpeza, chamada no `dispose` da
  `HomeScreen`.

**Diferença entre `StoreScope.of` e `StoreScope.read`?**
- `of`: dentro do `build`; registra dependência no InheritedWidget.
- `read`: fora do `build`; só pega a referência.

Em ambos, a reatividade vem dos signals.

**Como é o relacionamento entre as entidades?**
Um para muitos. Cada despesa tem `categoria_id`, uma chave estrangeira com
`ON DELETE CASCADE`. O app avisa quantas despesas vão junto antes de excluir.

**Se o app crescesse, o que vocês mudariam primeiro?**
1. Buscar as despesas por mês no SQL, em vez de carregar tudo.
2. Dividir o store por assunto.
3. Migrações com `onUpgrade` quando o banco mudar.
4. Rotas nomeadas se surgirem mais telas.

**Como o app evita SQL injection?**
Consultas parametrizadas (`whereArgs`). Nenhum texto digitado é colado no SQL.

---

## 13. Para mostrar no código, abra…

| Assunto | Arquivo | Procure por |
|---|---|---|
| inicialização | `lib/main.dart` | `main` |
| camadas e injeção | `lib/state/store_scope.dart` | `StoreScope` |
| signals de origem | `lib/state/app_store.dart` | `signal<` |
| computeds | `lib/state/app_store.dart` | `computed<` |
| `batch` | `lib/state/app_store.dart` | `carregar`, `removerCategoria` |
| exclusão otimista | `lib/state/app_store.dart` | `removerDespesa` |
| `effect` | `lib/state/app_store.dart` e `lib/screens/home_screen.dart` | `observarOrcamentosEstourados` |
| `SignalBuilder` granular | `lib/screens/despesas_screen.dart` | `_CartaoTotal`, `_ListaDespesas` |
| signal local + computed local | `lib/screens/categoria_form_screen.dart` | `_rotuloPreview` |
| `peek()` | `lib/screens/despesa_form_screen.dart` | `_dataSugerida` |
| banco e `PRAGMA` | `lib/data/app_database.dart` | `abrir`, `_criarTabelas` |
| repositório | `lib/data/despesa_repository.dart` | `DespesaRepository` |
| modelo imutável | `lib/models/despesa.dart` | `copyWith`, `toMap` |
| repositório falso dos testes | `test/fakes.dart` | `FakeDespesaRepository` |
