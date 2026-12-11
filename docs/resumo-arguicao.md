# Resumo para a arguição

Leitura de cerca de 10 minutos. Para aprofundar: `docs/arquitetura.md` (como o
app foi construído) e `docs/guia-do-projeto.md` (Signals e persistência).

## 1. O app em três frases

- **Cofrinho**: controle de gastos pessoais. Registra despesas, separa por
  categoria e acompanha o orçamento de cada mês.
- **Dois CRUDs**: Categoria (nome, cor, orçamento mensal) e Despesa
  (descrição, valor, data, categoria). Uma categoria tem muitas despesas.
- **Flutter**, com **SQLite** para guardar os dados e **Flutter Signals** para
  o estado (o recurso técnico do seminário).

## 2. Arquitetura: quatro camadas, cada uma só usa as de baixo

```
Telas e widgets   lib/screens, lib/widgets   desenham e chamam ações
       ↓
Estado: AppStore  lib/state                  signals, computeds, effect e ações
       ↓
Repositórios      lib/data                   o SQL do CRUD → SQLite
       ↓
Modelos           lib/models                 Categoria e Despesa, imutáveis
```

- **Fluxo em um sentido só:** tela → ação do store → grava no banco → troca o
  signal → os computeds recalculam → só o pedaço de tela afetado redesenha.
- **"É MVVM?"** É o mais próximo:
  - Model = modelos + repositórios;
  - ViewModel = `AppStore`;
  - View = telas.

  A diferença é que existe um store só para o app todo, e não um por tela.
- **Quem não sabe de quem:**
  - a tela não sabe que existe SQLite;
  - o store não escreve SQL, fala com uma interface (`DespesaRepository`);
  - os modelos não dependem de nada.
- **Como a tela acha o store:** pelo `StoreScope`, um `InheritedWidget`. Usa-se
  `StoreScope.of(context)` dentro do `build` e `.read(context)` fora dele.

## 3. O que acontece quando salvo uma despesa

1. O formulário valida os campos e chama `store.salvarDespesa(despesa)`.
2. O store grava no SQLite pelo repositório. **O banco vem primeiro.**
3. O store troca a lista:
   `despesas.value = _ordenarDespesas([...despesas.value, nova])`. É sempre
   uma lista nova, já ordenada; um `add()` não avisaria ninguém.
4. Os computeds que dependem da lista recalculam: total do mês, gasto por
   categoria, categorias estouradas…
5. Se uma categoria passou do orçamento, o **effect** avisa a `HomeScreen`, que
   mostra o alerta.
6. Só os `SignalBuilder` que leram esses valores redesenham.

**Nenhuma tela avisa a outra.**

## 4. Signals: o que é e onde usamos

**Signal** é uma caixa reativa: quem lê `.value` fica inscrito e é avisado
quando o valor muda.

| Recurso | Para quê | No Cofrinho |
|---|---|---|
| `signal` | estado de origem, escrito por nós | no store: despesas, categorias, mês, filtro, busca. Nas telas: aba atual, "salvando" |
| `computed` | valor derivado; guarda o resultado e só recalcula se uma dependência mudar | 15 no store: total do mês, estouradas, ranking, últimos 6 meses… |
| `effect` | reação automática a uma mudança | alerta de orçamento estourado |
| `batch` | várias escritas viram uma notificação | `carregar()` e `removerCategoria()` |
| `peek()` | ler sem se inscrever | valores iniciais dos formulários |
| `SignalBuilder` | redesenha só o seu pedaço da tela | 18 no app |

O app não usa `setState`, `ChangeNotifier` nem Provider.

## 5. Persistência

- **Onde:** SQLite, no arquivo `cofrinho.db`, na pasta privada do app.
- **Tabelas:** duas. `despesas.categoria_id` é chave estrangeira com
  `ON DELETE CASCADE`: excluir uma categoria apaga as despesas dela. Para isso
  funcionar é preciso `PRAGMA foreign_keys = ON`.
- **Leitura:** uma vez, ao abrir (`main.dart` → `store.carregar()`).
- **Escrita:** em toda ação, antes de atualizar o signal.
- **Formatos:** dinheiro em centavos (`int`); data como texto `AAAA-MM-DD`.
- **Primeira abertura:** o app cria 4 categorias.

## 6. Por que assim

- **Centavos:** em `double`, `0.1 + 0.2` não dá `0.3`.
- **Modelos imutáveis e lista nova:** o signal só avisa quando recebe um valor
  novo.
- **Repositório com interface:** permite testar sem banco, e o store não sabe
  SQL.
- **Um store só:** as três abas compartilham o mesmo estado, e o app é pequeno.
- **`InheritedWidget` em vez de Provider:** só precisamos entregar a
  referência do store.
- **Tudo em memória, filtros em `computed`:** poucas centenas de despesas cabem
  com folga. Com muito mais dados, a consulta por mês iria para o SQL.
- **Exclusão otimista:** deslizar para excluir exige tirar o item da lista na
  hora. Se o banco falhar, a lista volta.
- **Gráficos sem biblioteca:** `CustomPainter` e `AnimatedContainer`.
- **Sem efeito ao rolar além da borda:** o esticamento do Android distorcia a
  tela no emulador.

## 7. Perguntas mais prováveis

**Onde ficam as regras de negócio?**
- No store: cálculos e ações.
- No formulário: validação dos campos.
- No banco: chave estrangeira, `CASCADE` e `CHECK` de valor maior que zero.

**Como o Resumo sabe de uma despesa nova?**
Ninguém avisa. Os números dele são computeds que dependem de `despesas`.

**E se o banco falhar ao salvar?**
O store grava antes de mudar o signal. Se der erro, aparece a mensagem, o
formulário continua aberto e a tela não mostra nada que não foi salvo.

**Diferença entre signal e computed?**
O signal é escrito por nós. O computed é só leitura: derivado e guardado em
cache.

**Para que serve o `batch`?**
No `removerCategoria` mudam três signals. Sem `batch`, a tela passaria por
estados intermediários.

**Por que existem `StatefulWidget` se não usam `setState`?**
Pelo ciclo de vida: `initState` e `dispose` criam e liberam controllers, signals
locais e o effect.

**Como evitam vazamento de memória?**
`dispose` em todo controller e signal local. O effect devolve uma função de
limpeza, chamada no `dispose` da `HomeScreen`.

**Como o effect sabe que o estouro é novo?**
Ele guarda o mês e as categorias que já estavam estouradas. Só avisa as que
entraram na lista no mesmo mês.

**O "Desfazer" grava no banco?**
Sim: reinsere a despesa com o mesmo id.

**E SQL injection?**
As consultas são parametrizadas (`whereArgs`).

**Comparado a Provider ou BLoC?**
Menos cerimônia, dependências rastreadas sozinhas e redesenho só do necessário.
Em troca, a organização fica a cargo da equipe; aqui ela está concentrada no
`AppStore`.

**Se o app crescesse?**
Buscaria as despesas por mês no SQL, dividiria o store por assunto e criaria
migrações com `onUpgrade`.

## 8. Se pedirem para mostrar no código

| Arquivo | O que mostrar |
|---|---|
| `lib/main.dart` | a inicialização: abre o banco, cria o store, carrega, `runApp` |
| `lib/state/app_store.dart` | `signal<`, `computed<`, `batch` em `carregar`, o effect em `observarOrcamentosEstourados`, a exclusão otimista em `removerDespesa` |
| `lib/screens/home_screen.dart` | as abas e onde o effect é ligado e desligado |
| `lib/screens/despesa_form_screen.dart` | o formulário: validação, salvar, `peek` |
| `lib/data/despesa_repository.dart` | a interface e o SQL |
| `lib/data/app_database.dart` | as tabelas e o `PRAGMA` |

## 9. Testes e uso de IA

- **41 testes:**
  - regras do store com repositórios em memória (25);
  - formatadores (8);
  - telas no tamanho de um celular (8).

  `flutter analyze` não aponta problemas.
- **Teste escrito antes do código.** Depois, o "teste do teste": estragamos
  linhas de propósito para confirmar que algum teste falha.
- **IA:** usamos o Claude Code no terminal, seguindo as regras do `CLAUDE.md`,
  numa branch separada.
  - A equipe aprova o escopo e os commits.
  - Nada entra sem teste passando e sem alguém da equipe conseguir explicar.
