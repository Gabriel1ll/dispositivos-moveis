# Entregas do trabalho

Tudo o que cada entrega pede, o que já foi entregue e o material pronto para
gravar, colar e estudar. Atualizado em 02/12/2026. Substitui, como referência
da equipe, o `ENTREGAS_2_E_3.md` do commit inicial (que fica como registro).

| Entrega | Prazo | O que vai | Situação |
|---|---|---|---|
| 1 — Proposta | 25/11/2026 | nome, objetivo, funcionalidades, entidades do CRUD, recurso técnico | entregue — [§ Entrega 1](#entrega-1--proposta) |
| 2 — Acompanhamento | 02/12/2026, antes da aula | link de vídeo de até **3 min** + relato do uso de IA | [§ Entrega 2](#entrega-2--acompanhamento) |
| 3 — Final | 09/12/2026 | vídeo de até **2 min** + arguição em 09/12 ou 11/12 | [§ Entrega 3](#entrega-3--aplicativo-final) |

Regras que valem para os vídeos: respeitar o tempo, **mostrar o app
funcionando, sem slides nem código-fonte**. Os vídeos são exibidos na aula.

---

## Entrega 1 — Proposta

Duas versões do mesmo escopo: a completa (`PROPOSTA.md`, também em PDF) e uma
resumida, com as mesmas funcionalidades. Tudo o que foi proposto está
implementado:

| Proposto | No app hoje |
|---|---|
| Cadastro de categorias (nome, cor, orçamento mensal opcional) | feito |
| Lançamento de despesas (descrição, valor, data, categoria) | feito |
| Lista por mês, navegação entre meses, filtro por categoria | feito, mais a busca por descrição |
| Barra de progresso por categoria e alerta de orçamento ultrapassado | feito, mais o aviso automático na hora em que a despesa estoura |
| Resumo: total, saldo do orçamento, média diária, maior despesa, ranking | feito, mais comparação com o mês anterior, rosca e últimos 6 meses |
| Dados em SQLite, disponíveis depois de fechar e reabrir | feito |
| Signals: `signal`, `computed`, `batch`, `SignalBuilder` | feito, mais `effect` |

Pontos de atenção para a arguição:

- O **recurso técnico** é o Flutter Signals. A versão resumida cita o SQLite
  junto, mas ele atende ao requisito de **persistência**, não ao de recurso
  técnico.
- "Alerta de limite" quer dizer alerta de orçamento **ultrapassado**. Não há
  aviso de "chegando perto do limite".
- O PDF da proposta ficou com "Equipe: (nomes dos integrantes)" sem preencher.

---

## Entrega 2 — Acompanhamento

> "Cole o link de um vídeo, de até 3 minutos, mostrando o aplicativo em seu
> estágio atual de desenvolvimento. O vídeo deverá demonstrar as
> funcionalidades já implementadas, sem apresentar código-fonte. Além disso,
> descreva quais ferramentas de IA estão sendo usadas no desenvolvimento, e
> como estão sendo usadas, incluindo as atividades em que foram empregadas e
> como a equipe está verificando os resultados produzidos."

### Antes de gravar

1. Instalar no celular a versão da branch `ian/desenvolvimento` (`flutter run --release`).
2. Lançar as despesas abaixo (o seletor de data aceita meses passados). A
   comparação com novembro e o gráfico de 6 meses aparecem cheios, e Lazer
   fica em R$ 180,00 de R$ 200,00, pronto para estourar ao vivo.
3. Conferir que **não** existe a categoria "Academia": ela é criada no vídeo.
4. Celular em "Não perturbe", brilho alto, bateria carregada.
5. Ensaiar uma vez com cronômetro. Alvo: 2 min 50 s.

| Mês | Despesa | Categoria | Valor (R$) |
|---|---|---|---|
| Dezembro | Supermercado | Alimentação | 320,50 |
| Dezembro | Uber | Transporte | 23,90 |
| Dezembro | Conta de luz | Contas da casa | 187,44 |
| Dezembro | Cinema | Lazer | 60,00 |
| Dezembro | Show | Lazer | 120,00 |
| Novembro | Mercado do mês | Alimentação | 510,00 |
| Novembro | Gasolina | Transporte | 250,00 |
| Novembro | Internet | Contas da casa | 99,90 |
| Outubro | Mercado | Alimentação | 470,00 |
| Outubro | Gasolina | Transporte | 150,00 |
| Setembro | Mercado | Alimentação | 390,00 |

### Roteiro (cerca de 2 min 55 s)

1. **Abertura — 0:00 a 0:15**
   - Mostrar: o app na aba Despesas; tocar em Categorias e Resumo e voltar.
   - Falar: "Este é o Cofrinho, um app de controle de gastos em Flutter. Tem
     dois cadastros, categorias e despesas, salva tudo em SQLite e usa Flutter
     Signals para as telas se atualizarem sozinhas."
2. **CRUD de categoria — 0:15 a 0:45**
   - Mostrar: Categorias → "Nova categoria" → digitar "Academia" (a prévia
     acompanha) → orçamento 100 → uma cor → "Criar categoria". Tocar em
     Academia → trocar a cor → "Salvar alterações". Lixeira → "Excluir".
   - Falar: "Na aba Categorias eu crio a Academia, com orçamento de cem reais.
     A prévia acompanha o que eu digito. Toco nela para editar a cor e salvo. E
     excluo pela lixeira: o app avisa quantas despesas iriam junto. Aqui,
     nenhuma."
3. **CRUD de despesa e Desfazer — 0:45 a 1:15**
   - Mostrar: Despesas → "Nova despesa" → "Almoço", 35, Alimentação → "Salvar
     despesa". Tocar em Almoço → valor 42 → "Salvar alterações". Deslizar
     Almoço para a esquerda → "Excluir" → "Desfazer".
   - Falar: "Agora as despesas. Lanço um almoço de trinta e cinco reais. Toco
     nele e corrijo para quarenta e dois. Para excluir, deslizo e confirmo. Se
     foi engano, toco em Desfazer e ela volta, com o total junto."
4. **Busca e filtro — 1:15 a 1:35**
   - Mostrar: lupa → digitar "mer" → lista e total mudam → chip Alimentação →
     X para fechar a busca → "Todas".
   - Falar: "A busca filtra enquanto eu digito, sem ligar para acentos, e o
     total acompanha. Ela combina com o filtro por categoria e com o mês
     escolhido."
5. **Orçamento estourado ao vivo — 1:35 a 1:55**
   - Mostrar: "Nova despesa" → "Teatro", 40, Lazer → "Salvar despesa" → aviso
     "Lazer passou do orçamento: R$ 220,00 de R$ 200,00" → "Ver resumo".
   - Falar: "Lazer estava em cento e oitenta de duzentos. Lanço um teatro de
     quarenta e o aviso aparece sozinho: é um effect do Signals reagindo à
     mudança nos dados."
6. **Resumo — 1:55 a 2:35**
   - Mostrar: indicadores (gasto do mês com "x% acima/abaixo de novembro"),
     alerta, rosca e ranking; rolar até "Últimos 6 meses"; tocar em "out"; ir à
     aba Despesas, que já está em outubro.
   - Falar: "O Resumo traz o gasto do mês comparado ao anterior, o alerta de
     orçamento, a divisão por categoria e os últimos seis meses. Nada é
     recalculado na tela: são valores derivados que se atualizam quando os
     dados mudam. Se toco em outubro, o mês muda em todas as abas, porque elas
     leem o mesmo estado."
7. **Persistência e encerramento — 2:35 a 2:55**
   - Mostrar: fechar o app pelos recentes → abrir de novo → dezembro continua
     com o Teatro.
   - Falar: "Por fim, fecho o app por completo e abro de novo: tudo continua
     aqui, porque os dados ficam no SQLite do celular. Esse é o Cofrinho no
     estágio atual."

Se o ensaio passar de 2 min 55 s, corte a troca de cor na cena 2.

### Gravar e enviar

- Gravador de tela do próprio celular, com o microfone ligado (Samsung: painel
  rápido → "Gravador de tela" → "Som da mídia e microfone"). Também dá para
  gravar sem áudio e narrar por cima num editor.
- Conferir: até 3:00, nenhum código-fonte, voz audível.
- YouTube como "Não listado" (ou Google Drive com "Qualquer pessoa com o
  link"). Testar o link numa janela anônima.

### Relato do uso de IA (texto para colar)

> Trechos entre colchetes: a equipe confirma e tira as marcações antes de
> enviar. O relato só pode afirmar o que aconteceu de fato.

**Ferramentas**

- **Claude Code** (Anthropic, modelo Claude Opus 5.5): agente de programação
  que roda no terminal. Lê o repositório, executa os testes e o analisador do
  Flutter e edita o código. Em uso desde 02/12/2026.
- **[Ferramenta usada na primeira versão — confirmar com o Gabriel]**: gerou a
  estrutura inicial do projeto, em 24/11/2026.

**Como a IA está sendo usada**

- O agente segue regras escritas para este projeto (`CLAUDE.md`), que ele lê
  antes de cada tarefa: estado só com Signals, dinheiro em centavos inteiros,
  teste antes do código, nenhum pacote novo nem mudança no banco sem
  aprovação, nenhum commit sem pedido.
- O trabalho acontece numa branch separada (`ian/desenvolvimento`). Nada vai
  para a branch principal sem revisão.
- Antes de cada funcionalidade, a IA escreve um plano curto (`.planning/`):
  objetivo, critérios de aceitação em forma de teste e limitações. A equipe lê
  e aprova o escopo.
- A IA propõe, a equipe decide. Na Entrega 2, por exemplo, escolhemos
  funcionalidades sem pacote novo e sem mudar o banco, para manter tudo
  explicável.

**Atividades em que foi empregada**

| Atividade | O que a IA fez | O que a equipe fez |
|---|---|---|
| Estrutura inicial | Gerou modelos, banco SQLite, estado com Signals, as 3 abas e 18 testes | Revisou e corrigiu o erro de reatividade descrito abaixo [confirmar] |
| Estudo de Signals | Explicou `signal`, `computed`, `batch` e `effect` com exemplos do próprio app | Conferiu na documentação do pacote e discutiu entre os integrantes [confirmar] |
| Análise do projeto | Leu o código, a documentação e o histórico antes de qualquer mudança | Conferiu o resumo da análise |
| Planejamento | Escreveu o plano da Entrega 2 com os critérios de aceitação | Escolheu e aprovou o escopo |
| Implementação | Busca, desfazer exclusão, alerta de orçamento, comparação mensal e dois gráficos, sempre com o teste escrito antes | Revisou o código e testou no celular [confirmar] |
| Documentação | Guia de estudo para a arguição, roteiro do vídeo e rascunho deste relato | Revisou e completou os textos |

**Como a equipe verifica os resultados**

- **Testes automatizados:** 40 testes (18 da primeira versão e 22 novos) cobrem
  as regras do estado, os cálculos e as telas. Rodam a cada mudança, e o
  analisador do Flutter não aponta nenhum problema.
- **Teste antes do código:** o comportamento esperado é definido no teste
  antes de a IA implementar.
- **Teste do teste:** estragamos de propósito as linhas mais delicadas (alerta
  de orçamento e busca) para confirmar que algum teste falha. Os três estragos
  foram pegos.
- **Telas conferidas** em tamanho de celular, por imagens geradas pelo próprio
  Flutter, e depois no aparelho: cada CRUD e fechar e reabrir o app para checar
  a persistência [confirmar o teste no aparelho].
- **Versão das bibliotecas:** conferimos a versão do pacote `signals` instalada
  no projeto, porque a IA costuma sugerir API antiga.
- **Revisão humana:** cada integrante lê e explica uma parte do código
  [preencher quem ficou com qual parte — ver a divisão na Entrega 3].

**Problemas que a verificação pegou**

1. Na primeira versão, um componente lia o estado fora do trecho que o Signals
   acompanha, e a tela não atualizava. Corrigido lendo os valores dentro do
   `SignalBuilder`.
2. A IA errou uma conta ao escrever um teste: somou R$ 86,90 em vez de
   R$ 85,90. O teste falhou, a conta foi refeita e o teste corrigido.
3. A IA incluiu uma proteção (`untracked`) que não mudava comportamento
   nenhum. O teste do teste mostrou isso, e ela foi removida para o código
   ficar mínimo.
4. Lendo o código do Flutter, vimos que um aviso com botão nunca sumiria
   sozinho nesta versão. O problema foi evitado antes de chegar ao app.

**Cuidados que adotamos**

- A IA pode usar versão antiga de uma biblioteca e errar contas. Por isso nada
  entra sem teste passando.
- O que nenhum integrante consegue explicar não entra no projeto.
- Este relato foi rascunhado com o Claude Code a partir do histórico do
  projeto e revisado pela equipe antes do envio.

### Checklist antes de enviar

- [ ] Confirmar com o Gabriel a ferramenta da primeira versão e quem corrigiu o erro de reatividade
- [ ] Preencher a divisão da arguição (Entrega 3)
- [ ] Testar no celular cada CRUD e o fechar e reabrir; só então tirar os "[confirmar]"
- [ ] Gravar e conferir o vídeo: até 3:00, sem código-fonte, voz audível
- [ ] Testar o link do vídeo numa janela anônima
- [ ] Colar o link e o relato na entrega, sem as marcações entre colchetes

---

## Entrega 3 — Aplicativo final

> Vídeo de até 2 minutos com a versão final, evidenciando as operações CRUD e a
> utilização do recurso técnico. Depois da exibição (09/12 ou 11/12), cada
> integrante responde individualmente às perguntas do professor sobre
> arquitetura, código, persistência, recurso técnico e decisões.

### Roteiro provisório (até 2 min)

Revisar quando as funcionalidades da versão final estiverem fechadas.

| Tempo | Cena | O que mostrar |
|---|---|---|
| 0:00–0:10 | Abertura | as 3 abas; "dois CRUDs, SQLite, Flutter Signals" |
| 0:10–0:35 | CRUD de categoria | criar, editar e excluir (com o aviso das despesas que vão junto) |
| 0:35–1:05 | CRUD de despesa | criar, editar, excluir deslizando e desfazer; lançar uma que estoura o orçamento → alerta |
| 1:05–1:35 | Signals em ação | Resumo já atualizado (comparação, rosca, 6 meses); tocar num mês → todas as abas mudam; busca filtrando ao vivo |
| 1:35–1:55 | Persistência | fechar por completo e reabrir |
| 1:55–2:00 | Encerramento | — |

### Divisão para a arguição

Cada integrante domina uma parte, mas todos precisam saber o fluxo geral
(`docs/guia-do-projeto.md`, seções 5 e 6).

| Parte | Arquivos | O que precisa saber explicar | Quem |
|---|---|---|---|
| Signals e estado | `lib/state/app_store.dart`, `lib/state/store_scope.dart`, `lib/screens/home_screen.dart` | signal × computed × effect, `batch`, `peek`, o grafo de dependências, o effect do alerta | [preencher] |
| Persistência | `lib/data/*`, `lib/models/*` | as tabelas, `ON DELETE CASCADE` e o `PRAGMA`, centavos, quando o banco é lido e escrito, desfazer com o mesmo id | [preencher] |
| Telas e componentes | `lib/screens/*`, `lib/widgets/*` | a regra do `SignalBuilder`, signals locais e `dispose`, busca, gráficos sem biblioteca | [preencher] |
| Testes e validações | `test/*`, `lib/util/formatadores.dart` | repositórios falsos, teste antes do código, teste do teste, testes no tamanho de celular | [preencher] |

Perguntas prováveis e respostas: `docs/guia-do-projeto.md`, seção 9.
