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

### Vídeo

Roteiro pronto para ensaiar e gravar, com o preparo dos dados, o que fazer e o
que falar em cada cena e o que conferir:
[`docs/roteiro-video-entrega-2.md`](roteiro-video-entrega-2.md).

Duas versões com o mesmo preparo:

- **curta, cerca de 2 min:** apresentação e proposta, os dois cadastros, alerta
  de orçamento, Resumo, persistência e próximos passos;
- **completa, cerca de 2 min 53 s:** inclui também busca, filtro, edição de
  despesa e desfazer.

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

- **Testes automatizados:** 41 testes (18 da primeira versão e 23 novos) cobrem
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
(`docs/guia-do-projeto.md`, seções 5 e 6) e a arquitetura em camadas
(`docs/arquitetura.md`). O professor avisou que vai perguntar mais sobre
arquitetura e construção do código. Para revisar rápido:
`docs/resumo-arguicao.md`.

| Parte | Arquivos | O que precisa saber explicar | Quem |
|---|---|---|---|
| Signals e estado | `lib/state/app_store.dart`, `lib/state/store_scope.dart`, `lib/screens/home_screen.dart` | signal × computed × effect, `batch`, `peek`, o grafo de dependências, o effect do alerta | [preencher] |
| Persistência | `lib/data/*`, `lib/models/*` | as tabelas, `ON DELETE CASCADE` e o `PRAGMA`, centavos, quando o banco é lido e escrito, desfazer com o mesmo id | [preencher] |
| Telas e componentes | `lib/screens/*`, `lib/widgets/*` | a regra do `SignalBuilder`, signals locais e `dispose`, busca, gráficos sem biblioteca | [preencher] |
| Testes e validações | `test/*`, `lib/util/formatadores.dart` | repositórios falsos, teste antes do código, teste do teste, testes no tamanho de celular | [preencher] |

Perguntas prováveis e respostas: sobre Signals, `docs/guia-do-projeto.md`,
seção 9; sobre arquitetura, `docs/arquitetura.md`, seção 12.
