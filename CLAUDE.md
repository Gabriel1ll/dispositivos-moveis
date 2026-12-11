# Cofrinho — regras do projeto

App Flutter de controle de gastos pessoais, trabalho em equipe da disciplina
**MATC89 — Aplicações para Dispositivos Móveis**. Este arquivo vale para todo
o repositório e é lido pelo agente (Claude Code) no início de cada tarefa.

O que ficou de fora está na §9 — omissão registrada é decisão; omissão
silenciosa é esquecimento.

## 1. O trabalho e o que ele cobra

**Requisitos obrigatórios** (enunciado da disciplina):

- pelo menos **dois CRUDs** completos, de entidades diferentes — aqui,
  **Categoria** e **Despesa**;
- **persistência**: os dados sobrevivem a fechar e reabrir o app — aqui, SQLite
  (`sqflite`);
- **recurso técnico do seminário da equipe: Flutter Signals** (pacote
  `signals`). Não é opcional e não pode ser substituído.

**Entregas**

| Entrega | Prazo | O que vai |
|---|---|---|
| 1 — Proposta | 25/11/2026 | `PROPOSTA.md` (entregue) |
| 2 — Acompanhamento | 02/12/2026, antes da aula | relato do uso de IA + vídeo de até **3 min**, sem código-fonte |
| 3 — Final | 09/12/2026 | vídeo de até **2 min** (CRUDs + Signals) + arguição em 09/12 ou 11/12 |

**Consequência prática:** na arguição, cada integrante responde sozinho sobre
arquitetura, código, persistência e Signals. **Código que a equipe não consegue
explicar é dívida, mesmo funcionando.** Entre a solução esperta e a explicável,
escolha a explicável. Toda funcionalidade nova entra no guia
(`docs/guia-do-projeto.md`) no mesmo ciclo em que entra no código, e toda
mudança de estrutura ou de padrão entra em `docs/arquitetura.md`.

## 2. Mapa do repositório

```
├── CLAUDE.md                este arquivo
├── README.md                visão geral, como rodar, arquitetura
├── PROPOSTA.md              Entrega 1
├── ENTREGAS_2_E_3.md        registro original do modelo de relato e dos roteiros
├── docs/entregas.md         ★ o que cada entrega pede, roteiros e relato de IA (versão atual)
├── docs/roteiro-video-entrega-2.md  roteiro do vídeo da Entrega 2: preparo, falas e conferências
├── docs/guia-do-projeto.md  ★ consulta rápida para o vídeo e a arguição
├── docs/arquitetura.md      ★ camadas, padrões e decisões: como o app foi construído
├── docs/resumo-arguicao.md  resumo de 10 minutos do guia e da arquitetura
├── .planning/               planos NNN-nome.md, um por funcionalidade
├── lib/
│   ├── main.dart            abre o banco, cria o store, carrega, runApp
│   ├── app.dart             MaterialApp, tema, pt-BR
│   ├── models/              Categoria e Despesa (imutáveis, toMap/fromMap)
│   ├── data/                SQLite: criação do banco e repositórios
│   ├── state/app_store.dart ★ todos os signals, computeds, effects e ações
│   ├── state/store_scope.dart  InheritedWidget que entrega o store
│   ├── screens/             abas e formulários
│   ├── widgets/             componentes reutilizáveis (seletor de mês, gráficos, diálogos)
│   └── util/formatadores.dart  R$, datas, leitura de valores, busca
└── test/                    store (com fakes), formatadores e telas
```

## 3. Regras duras

### Signals é o gerenciador de estado — o único

- Estado compartilhado mora no `AppStore`, como `signal` (origem) ou `computed`
  (derivado). Nada de `setState`, `ChangeNotifier`, Provider, Riverpod ou BLoC.
- Estado local de tela também é `signal`, criado no `State` e **descartado no
  `dispose()`** (signals, computeds e o `EffectCleanup` dos effects).
- **Derivado é `computed`, nunca cálculo na tela.** Se um número aparece na
  interface, ele vem pronto do store — é isso que faz as abas se atualizarem
  sozinhas e é isso que o professor vai perguntar.
- **`SignalBuilder` só rastreia o que é lido dentro do `builder`.** Leia os
  `.value` ali e passe valores prontos para os widgets filhos. Filho que lê
  `.value` no próprio `build` não se inscreve e a tela para de atualizar — foi
  o primeiro bug do projeto.
- `effect` é para efeito colateral (SnackBar, aviso, persistência de
  preferência), nunca para calcular valor. Não escreva num signal do qual o
  próprio effect depende.
- **Listas e modelos imutáveis.** Sempre atribuir uma lista nova
  (`[...antiga, nova]`); `lista.add()` no valor de um signal não notifica.
- Várias escritas seguidas que formam um estado só: `batch()`.
- Ler sem se inscrever: `peek()`.
- Antes de usar uma API do pacote, confira a versão do `pubspec.lock` e a
  documentação daquela versão — IA costuma sugerir API antiga.

### Dinheiro

- **Centavos em `int`.** Nunca `double` para somar, comparar ou guardar.
- Texto digitado vira centavos por `lerValorEmCentavos`; centavos viram texto
  por `formatarMoeda`. Não criar caminho paralelo.
- Toda conta com divisão (percentual, média) tem teste.

### Persistência

- **O SQLite é a fonte da verdade; os signals são a cópia que a tela observa.**
  Toda ação grava no repositório primeiro e depois atualiza o signal (exceção
  documentada: a exclusão otimista de despesa, com rollback testado).
- **Mudança de schema: perguntar antes.** Quando aprovada, sobe
  `AppDatabase._versao` e entra um `onUpgrade` — editar só o `_criarTabelas`
  não chega a quem já tem o app instalado.
- `PRAGMA foreign_keys = ON` fica. Sem ele o `ON DELETE CASCADE` não funciona.
- Web não é suportado (o SQLite é nativo). Não "consertar" isso.

### Sempre perguntar antes

Dependência nova no `pubspec.yaml` · mudança de schema · troca de abordagem de
estado ou de persistência · apagar código ou arquivo que não foi criado na
tarefa atual · qualquer coisa que mude o que já foi mostrado num vídeo
entregue.

## 4. Método de trabalho

**Descoberta antes de agir.** Ler este arquivo, o `README.md`, o guia e o
`.planning/` da área. Conferir `git log` do que vai ser tocado. Padrão
estranho no código pode ser intencional: perguntar antes de "consertar".

**Planejar antes de implementar.** Funcionalidade nova começa com
`.planning/NNN-nome.md`: contexto, objetivos, critérios de aceitação escritos
como testes, design técnico (quais signals/computeds), passos, limitações e
questões em aberto. Na dúvida, criar o plano.

**TDD.** Teste primeiro, vermelho pelo motivo certo, código mínimo, refatorar
com tudo verde.

| Camada | Onde | Para quê |
|---|---|---|
| Store | `test/app_store_test.dart` com `test/fakes.dart` | regra de negócio, computeds, effects — sem SQLite |
| Funções puras | `test/formatadores_test.dart` | formatação, leitura de valores, busca |
| Tela | `test/widget_test.dart`, `test/telas_*_test.dart` | a tela reage aos signals; fluxos de toque |

- Teste de tela que depende de layout roda também no **tamanho de um celular**
  (`tester.view.physicalSize`), para pegar overflow que a tela padrão de teste
  esconde.
- **Teste é a fonte da verdade.** Nunca editar um teste existente para o código
  passar. Teste antigo que fica vermelho é sinal de regressão: parar,
  diagnosticar e avisar antes de mexer nele.
- Regra delicada (effect, cálculo, filtro): provar que o teste pega o erro com
  uma **mutação manual** — estragar a linha, ver o teste ficar vermelho,
  desfazer. Mutante que sobrevive é linha sem proteção: ou ganha teste, ou é
  código que não faz diferença e sai.

**Propor, não impor.** Quando houver mais de um caminho razoável, mostrar as
opções e os trade-offs; a decisão é da equipe.

## 5. Código

- **Idioma:** identificadores em **português**, como já está no projeto
  (`salvarDespesa`, `totalDoMes`). É uma escolha deliberada: a base nasceu
  assim e a equipe estuda por ela.
  Textos para o usuário em português do Brasil.
- **Nomes descritivos**, sem abreviação opaca em código novo (`categoria`, não
  `c`; `despesa`, não `d`).
- **Comentários: zero por padrão em código novo de produção.** A explicação do
  código mora no `docs/guia-do-projeto.md`, não no fonte. Os comentários
  didáticos que vieram no commit inicial ficam como estão — não remover nem
  reescrever, só corrigir quando ficarem falsos. **Testes podem e devem ter
  comentários** dizendo qual regra protegem.
- **Texto da interface:** verbo da ação mantido no fluxo inteiro ("Excluir" →
  "Despesa excluída" → "Desfazer"); erro diz o que aconteceu e o que fazer;
  estado vazio explica e convida a agir; sem ponto de exclamação.
- Linha em branco entre blocos lógicos (preparação → lógica → retorno).
- Desempenho: `computed` em vez de recalcular na tela; `const` onde der; listas
  com `ListView.builder`; chave estável (`ValueKey('despesa-$id')`), nunca o
  índice.
- Sem pacote para o que se faz em poucas linhas e se explica fácil (os gráficos
  são `CustomPainter` e `Container`, não biblioteca).

## 6. Consistência visual

Até a fase de customização, **nada de cor ou estilo solto**: cores vêm do
`Theme.of(context).colorScheme` (a semente fica em `app.dart`) e as cores de
categoria vêm da `paletaCategorias`. Cada tela nova reusa os padrões que já
existem (cartão de total, `SeletorMes`, `ListTile` com avatar colorido,
SnackBar via `mostrarMensagem`).

**Fase de customização (planejada, ainda não começada).** Direção prevista:
base de neutros quentes, uma única cor de destaque usada com parcimônia,
hierarquia feita por peso e espaço em vez de tamanho, poucas sombras, seções
definidas por título e espaço em vez de cards. Antes de aplicar, a direção
vira `docs/design.md` com os tokens (cores, tipografia, espaçamento, raio) e
um `ThemeData` único em `lib/` — a partir daí, nenhuma tela inventa estilo
fora dele.

## 7. Git

- **Branch de trabalho do Ian: `ian/desenvolvimento`.** Todo o trabalho dele
  acontece nela. Nunca trabalhar direto na `main`.
- **Nunca commitar sem pedido explícito na mensagem.** Aprovar um plano
  aprova a intenção, não o commit. Implementar, propor os commits, esperar a
  revisão.
- Conventional commits, curtos e autocontidos, um por assunto lógico:
  `feat (despesas): ...`, `fix (store): ...`, `docs: ...`, `test (resumo): ...`.
- `git add` arquivo por arquivo; conferir o stage antes de commitar.
- **Nada de push sem pedido**; nunca force push; nunca reescrever histórico
  já enviado. PR para a `main` só quando pedido, com `--base main` explícito.
- `pubspec.lock` alterado só porque o SDK local é outro **não vai para o
  commit** — evita briga de versão entre as máquinas da equipe.
- O repositório é **público**: nenhum dado pessoal, caminho da máquina de
  alguém, token ou senha em código, doc ou commit.

## 8. Antes de dizer que terminou

- [ ] Plano em `.planning/` criado e atualizado
- [ ] Testes escritos primeiro; `flutter test` inteiro verde
- [ ] `flutter analyze` sem nenhum problema
- [ ] Regra delicada coberta por mutação manual (mutante morto ou código removido)
- [ ] Layout novo verificado no tamanho de um celular
- [ ] Diff de `lib/` revisado: nenhum comentário novo que ninguém pediu
- [ ] Nenhum cálculo de valor exibido feito fora de um `computed`
- [ ] Signals e effects locais descartados no `dispose()`
- [ ] `README.md` e `docs/guia-do-projeto.md` atualizados (funcionalidade, onde
      está o Signals, pergunta provável); `docs/arquitetura.md` se a estrutura
      ou um padrão mudou
- [ ] Limitações e próximos passos comunicados

## 9. O que ficou de fora — e por quê

- **CI, deploy, ambientes, backups:** app local de disciplina, sem servidor.
- **Auditoria de segurança completa (OWASP):** não há rede, login nem dado de
  terceiros. Fica a regra do repositório público (§7).
- **Ferramental automatizado de qualidade de teste:** a mutação é manual (§4).
- **Código em inglês:** ver §5.
- **Normalização de fim de linha:** o repositório inteiro está em LF; o
  `.editorconfig` mantém assim.
