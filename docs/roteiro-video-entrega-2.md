# Roteiro do vídeo — Entrega 2

Vídeo de até **3 minutos** mostrando o app no estágio atual, **sem código-fonte**.
O vídeo é sobre o **andamento** do projeto, então não precisa usar os 3 minutos.
Há duas versões, com o mesmo preparo de dados:

- **Versão curta, cerca de 2 min** (seção 3): o essencial. Apresentação, os
  dois cadastros, o Signals em ação, a persistência e o que vem a seguir.
- **Versão completa, cerca de 2 min 53 s** (seção 2): mostra todas as
  funcionalidades, uma por vez.

Tabela da versão completa:

| #   | Cena                        | Tempo     | O que prova                                      |
| --- | --------------------------- | --------- | ------------------------------------------------ |
| 1   | Apresentação e proposta     | 0:00–0:33 | o que o app resolve e com o quê foi feito        |
| 2   | Categorias                  | 0:33–1:01 | CRUD 1: criar, editar, excluir                   |
| 3   | Despesas                    | 1:01–1:26 | CRUD 2: criar, editar, excluir e desfazer        |
| 4   | Busca e filtro              | 1:26–1:46 | Signals: só o que depende da busca é redesenhado |
| 5   | Alerta de orçamento         | 1:46–2:06 | Signals: `effect`                                |
| 6   | Resumo                      | 2:06–2:36 | Signals: `computed` e um estado compartilhado    |
| 7   | Persistência e encerramento | 2:36–2:53 | SQLite                                           |

Requisitos do trabalho cobertos: dois CRUDs (cenas 2 e 3), persistência
(cena 7) e o recurso técnico, Flutter Signals (citado na cena 1 e mostrado nas
cenas 4, 5 e 6).

---

## 1. Preparar

### Onde gravar

- **Emulador no Mac** (os dados de preparo já estão lançados nele): grave com
  `Cmd + Shift + 5` → **Gravar parte selecionada** → selecione só a janela do
  emulador → **Opções → Microfone** → **Gravar**. Nada de terminal ou editor
  dentro da área gravada. O teclado do Mac digita direto no emulador.
- **Samsung**: painel rápido → **Gravador de tela** → **Som da mídia e
  microfone**. Antes, lance as despesas da tabela abaixo no celular.

### Despesas de preparo

| Mês      | Despesa        | Categoria      | Valor (R$) |
| -------- | -------------- | -------------- | ---------- |
| Dezembro | Supermercado   | Alimentação    | 320,50     |
| Dezembro | Uber           | Transporte     | 23,90      |
| Dezembro | Conta de luz   | Contas da casa | 187,44     |
| Dezembro | Cinema         | Lazer          | 60,00      |
| Dezembro | Show           | Lazer          | 120,00     |
| Novembro | Mercado do mês | Alimentação    | 510,00     |
| Novembro | Gasolina       | Transporte     | 250,00     |
| Novembro | Internet       | Contas da casa | 99,90      |
| Outubro  | Mercado        | Alimentação    | 470,00     |
| Outubro  | Gasolina       | Transporte     | 150,00     |
| Setembro | Mercado        | Alimentação    | 390,00     |

### Estado inicial — conferir antes de cada ensaio e da gravação

- [ ] Aba **Despesas**, **Dezembro de 2026**, chip **Todas** marcado
- [ ] **Total do mês R$ 711,84**, **5 despesas**
- [ ] Aba **Categorias**: Alimentação, Transporte, Lazer e Contas da casa;
      Lazer em **R$ 180,00 de R$ 200,00**; **não** existe "Academia"
- [ ] "Não perturbe" ligado, brilho alto, bateria carregada

### Depois de cada ensaio

O ensaio deixa despesas novas em dezembro. Na aba Despesas, deslize e exclua:

- **versão completa:** **Teatro** e **Almoço**;
- **versão curta:** só o **Teatro**.

O total volta a **R$ 711,84**, com 5 despesas.

---

## 2. Cenas — versão completa (cerca de 2 min 53 s)

### Cena 1 — Apresentação e proposta · 0:00–0:33

**Comece em:** aba Despesas, dezembro.

**Faça:** enquanto fala, toque devagar em **Categorias** (em "separar por
categoria") e em **Resumo** (em "mês a mês"). Fique no Resumo.

**Fale:**

> Olá, eu sou o Ian, e esta é a nossa aplicação, chamada de Cofrinho, um app de controle de gastos pessoais que está sendo desenvolvida pela nossa equipe.
> A ideia é registrar os gastos do dia a dia, separar
> por categoria e acompanhar o orçamento de cada mês.
> Ele é feito em Flutter, com SQLite e Flutter Signals, o recurso técnico que complementa o tema do do nosso seminário,
> que foi sobre publicação nas lojas digitais.

### Cena 2 — Categorias (CRUD 1) · 0:33–1:01

**Faça:**

1. Aba **Categorias**. Aponte a barra do Lazer.
2. **Nova categoria** → Nome **Academia** (a prévia no topo acompanha) →
   Orçamento mensal **100** → escolha uma cor → **Criar categoria**.
3. Toque em **Academia** → troque a cor → **Salvar alterações**.
4. Lixeira na linha da Academia → **Excluir**.

**Fale:**

> Primeiro cadastro: categorias. Cada uma mostra quanto já foi gasto do
> orçamento do mês. O Lazer está em cento e oitenta de duzentos reais.
> Crio a Academia, com orçamento de cem reais, e a prévia acompanha o que eu
> digito. Toco nela para trocar a cor e salvo.
> Para excluir, o app avisa quantas despesas iriam junto. Aqui, nenhuma.

**Confira:** o diálogo diz "Esta categoria não tem despesas."

### Cena 3 — Despesas (CRUD 2) · 1:01–1:26

**Faça:**

1. Aba **Despesas** → **Nova despesa** → Descrição **Almoço**, Valor **35**,
   Categoria **Alimentação** (a data já vem com hoje) → **Salvar despesa**.
2. Toque em **Almoço** → Valor **42** → **Salvar alterações**.
3. Deslize **Almoço** para a esquerda → **Excluir** → no aviso de baixo,
   **Desfazer**.

**Fale:**

> Segundo cadastro: despesas. Lanço um almoço de trinta e cinco reais em
> Alimentação, e o total do mês já sobe. Toco nele e corrijo para quarenta e
> dois. Para excluir, basta deslizar e confirmar. E, se foi engano, toco em
> Desfazer: a despesa volta, com o total junto.

**Confira:** no fim, Almoço de R$ 42,00 na lista e total **R$ 753,84**.

### Cena 4 — Busca e filtro · 1:26–1:46

**Faça:**

1. Lupa → digite **almoco**, sem cedilha e sem espaço depois (o espaço pode
   acionar o corretor).
2. **X** para fechar a busca.
3. Chip **Alimentação** → chip **Todas**.

**Fale:**

> Na busca, digito almoço sem cedilha e ele aparece mesmo assim: a busca
> ignora acentos. A lista e o total mudam a cada letra, e só eles: é o Signals
> redesenhando apenas o que depende da busca. O filtro por categoria funciona
> do mesmo jeito.

**Confira:** durante a busca, "Total da busca" R$ 42,00; com Alimentação,
"Total em Alimentação" R$ 362,50. Termine com **Todas** marcado.

### Cena 5 — Alerta de orçamento · 1:46–2:06

**Faça:**

1. **Nova despesa** → **Teatro**, **40**, **Lazer** → **Salvar despesa**.
2. Aparece o aviso **"Lazer passou do orçamento: R$ 220,00 de R$ 200,00"**.
   Ele fica **6 segundos**: toque em **Ver resumo** enquanto fala.

**Fale:**

> O Lazer estava em cento e oitenta de duzentos. Lanço um teatro de quarenta
> reais… e o aviso aparece sozinho. Quem reage não é o formulário: é um effect
> do Signals, que observa os dados e avisa quando uma categoria passa do limite.

### Cena 6 — Resumo · 2:06–2:36

**Faça:**

1. No Resumo, mostre **Gasto no mês** com "8% abaixo de novembro".
2. Role devagar: orçamento estourado, rosca, ranking, **Últimos 6 meses**.
3. Toque na barra **out**. A tela passa para outubro.
4. Toque na aba **Despesas**: já está em outubro (Mercado e Gasolina).

**Fale:**

> O Resumo junta tudo: o gasto do mês comparado ao anterior, o orçamento
> estourado, a divisão por categoria e os últimos seis meses. Nenhum desses
> números é calculado na tela: são valores derivados, os computed do Signals,
> que se recalculam quando os dados mudam. E, se eu toco em outubro, as três
> abas mudam juntas, porque leem o mesmo estado.

**Confira:** dezembro com **R$ 793,84**; outubro com **R$ 620,00** e 2 despesas.

### Cena 7 — Persistência e encerramento · 2:36–2:53

**Faça:** abra os apps recentes → deslize o Cofrinho para fechar → abra de
novo pelo ícone. Ele volta em dezembro, com Teatro e Almoço na lista.

**Fale:**

> Por último, a persistência: fecho o app por completo e abro de novo.
> Tudo continua aqui, salvo no SQLite do celular.
> Esse é o Cofrinho no estágio atual: dois cadastros completos, busca, alertas
> e resumo. Próxima etapa: identidade visual. Obrigado!

---

## 3. Cenas — versão curta (cerca de 2 min)

| #   | Cena                     | Tempo     | O que prova                                          |
| --- | ------------------------ | --------- | ---------------------------------------------------- |
| 1   | Apresentação e proposta  | 0:00–0:24 | o que o app resolve e com o quê foi feito            |
| 2   | Categorias               | 0:24–0:47 | CRUD 1: criar, editar, excluir                       |
| 3   | Despesas e alerta        | 0:47–1:14 | CRUD 2: criar, excluir e desfazer; Signals: `effect` |
| 4   | Resumo                   | 1:14–1:39 | Signals: `computed` e um estado compartilhado        |
| 5   | Persistência e andamento | 1:39–1:57 | SQLite e o que vem a seguir                          |

Ficam de fora a busca (citada na fala final), a edição de despesa e o filtro
por categoria.

### Curta 1 — Apresentação e proposta · 0:00–0:24

**Comece em:** aba Despesas, dezembro.

**Faça:** enquanto fala, toque em **Categorias** (em "separar por categoria") e
em **Resumo** (em "acompanhar o orçamento").

**Fale:**

> Olá, eu sou o Ian, e esta é a nossa aplicação, chamada de Cofrinho, um app de controle de gastos pessoais que está sendo desenvolvida pela nossa equipe.
> A ideia é registrar os gastos do dia a dia, separar
> por categoria e acompanhar o orçamento de cada mês.
> Ele é feito em Flutter, com SQLite e Flutter Signals, o recurso técnico que complementa o tema do do nosso seminário,
> que foi sobre publicação nas lojas digitais.

### Curta 2 — Categorias · 0:24–0:47

**Faça:**

1. Aba **Categorias** → **Nova categoria** → Nome **Academia** → Orçamento
   mensal **100** → uma cor → **Criar categoria**.
2. Toque em **Academia** → outra cor → **Salvar alterações**.
3. Lixeira na linha da Academia → **Excluir**.
4. Aponte a barra do Lazer.

**Fale:**

> Primeiro cadastro: categorias, cada uma com seu orçamento mensal. Crio a
> Academia com cem reais, toco nela para trocar a cor e, se não preciso mais,
> excluo. O Lazer, aqui, já está em cento e oitenta de duzentos.

### Curta 3 — Despesas e alerta · 0:47–1:14

**Faça:**

1. Aba **Despesas** → **Nova despesa** → **Teatro**, **40**, **Lazer** →
   **Salvar despesa**.
2. Aparece **"Lazer passou do orçamento: R$ 220,00 de R$ 200,00"**. Deixe o
   aviso na tela enquanto fala; não precisa tocar nele.
3. Deslize o **Uber** para a esquerda → **Excluir** → **Desfazer**. O aviso de
   exclusão substitui o de orçamento.

**Fale:**

> Segundo cadastro: despesas. Lanço um teatro de quarenta reais em Lazer… e o
> aviso de orçamento aparece sozinho: é um effect do Signals reagindo à mudança
> nos dados. Para excluir, deslizo; e, se foi engano, toco em Desfazer.

**Confira:** Uber de volta e total **R$ 751,84**.

### Curta 4 — Resumo · 1:14–1:39

**Faça:**

1. Aba **Resumo**: mostre **Gasto no mês** com "13% abaixo de novembro".
2. Role até **Últimos 6 meses** → toque na barra **out**.
3. Aba **Despesas**: já está em outubro.

**Fale:**

> O Resumo mostra o gasto do mês comparado ao anterior, a divisão por
> categoria e os últimos seis meses. São valores derivados, os computed do
> Signals: ninguém recalcula nada na mão. E, se toco em outubro, todas as abas
> mudam juntas, porque leem o mesmo estado.

**Confira:** outubro com **R$ 620,00** e 2 despesas.

### Curta 5 — Persistência e andamento · 1:39–1:57

**Faça:** apps recentes → deslize o Cofrinho para fechar → abra de novo. Ele
volta em dezembro, com o Teatro na lista.

**Fale:**

> Fecho o app e abro de novo: tudo continua, salvo no SQLite. Hoje o Cofrinho
> já tem os dois cadastros, busca, alertas e resumo. Os próximos passos são a
> identidade visual e os ajustes finais. Obrigado!

---

## 4. Gravar

- Fale devagar. Entre uma cena e outra, pare **1 segundo**: facilita cortar.
- Errou uma frase? Pare, respire e repita a frase inteira. O trecho ruim sai na
  edição.
- Versão completa: se o ensaio passar de **2 min 55 s**, corte nesta ordem: o
  filtro por categoria da cena 4 (só a busca já mostra o recurso) e a frase "Próxima etapa:
  identidade visual". Não corte a edição de categoria: sem ela o
  CRUD fica incompleto.

## 5. Conferir e enviar

- [ ] Duração até **3:00**
- [ ] Nenhum código-fonte, terminal ou editor aparece
- [ ] A voz está audível do começo ao fim
- [ ] Os dois cadastros aparecem funcionando (na versão completa: criar, ver,
      editar e excluir cada um)
- [ ] Publicado no YouTube como **Não listado** (ou no Google Drive com
      "Qualquer pessoa com o link")
- [ ] Link testado numa janela anônima
- [ ] Link e relato do uso de IA colados na entrega (relato em
      `docs/entregas.md`)

---

## Cola da versão completa: só as falas

**1.** Olá, eu sou o Ian, e este é o Cofrinho, o app de controle de gastos
pessoais que nossa equipe está desenvolvendo em Flutter. A proposta é
simples: registrar o que você gasta no dia a dia, separar por categoria e
acompanhar, mês a mês, se está dentro do orçamento. Os dados ficam salvos no
próprio celular, em SQLite, e as telas se atualizam sozinhas com Flutter
Signals, o recurso técnico do nosso seminário.

**2.** Primeiro cadastro: categorias. Cada uma mostra quanto já foi gasto do
orçamento do mês. O Lazer está em cento e oitenta de duzentos reais. Crio a
Academia, com orçamento de cem reais, e a prévia acompanha o que eu digito.
Toco nela para trocar a cor e salvo. Para excluir, o app avisa quantas
despesas iriam junto. Aqui, nenhuma.

**3.** Segundo cadastro: despesas. Lanço um almoço de trinta e cinco reais em
Alimentação, e o total do mês já sobe. Toco nele e corrijo para quarenta e
dois. Para excluir, basta deslizar e confirmar. E, se foi engano, toco em
Desfazer: a despesa volta, com o total junto.

**4.** Na busca, digito almoço sem cedilha e ele aparece mesmo assim: a busca
ignora acentos. A lista e o total mudam a cada letra, e só eles: é o Signals
redesenhando apenas o que depende da busca. O filtro por categoria funciona do
mesmo jeito.

**5.** O Lazer estava em cento e oitenta de duzentos. Lanço um teatro de
quarenta reais… e o aviso aparece sozinho. Quem reage não é o formulário: é um
effect do Signals, que observa os dados e avisa quando uma categoria passa do
limite.

**6.** O Resumo junta tudo: o gasto do mês comparado ao anterior, o orçamento
estourado, a divisão por categoria e os últimos seis meses. Nenhum desses
números é calculado na tela: são valores derivados, os computed do Signals,
que se recalculam quando os dados mudam. E, se eu toco em outubro, as três abas
mudam juntas, porque leem o mesmo estado.

**7.** Por último, a persistência: fecho o app por completo e abro de novo.
Tudo continua aqui, salvo no SQLite do celular. Esse é o Cofrinho no estágio
atual: dois cadastros completos, busca, alertas e resumo. Próxima etapa:
identidade visual. Obrigado!

---

## Cola da versão curta: só as falas

**1.** Olá, eu sou o Ian, e este é o Cofrinho, o app de controle de gastos
pessoais que está sendo desenvolvida pela nossa equipe nossa equipe.
A ideia é registrar os gastos do dia a dia, separar
por categoria e acompanhar o orçamento de cada mês. Ele é feito em Flutter, com
SQLite e Flutter Signals, o recurso técnico que complementa o tema do do nosso seminário,
que foi sobre publicação nas lojas digitais.

**2.** Primeiro cadastro: categorias, cada uma com seu orçamento mensal. Crio a
Academia com cem reais, toco nela para trocar a cor e, se não preciso mais,
excluo. O Lazer, aqui, já está em cento e oitenta de duzentos.

**3.** Segundo cadastro: despesas. Lanço um teatro de quarenta reais em Lazer…
e o aviso de orçamento aparece sozinho: é um effect do Signals reagindo à
mudança nos dados. Para excluir, deslizo; e, se foi engano, toco em Desfazer.

**4.** O Resumo mostra o gasto do mês comparado ao anterior, a divisão por
categoria e os últimos seis meses. São valores derivados, os computed do
Signals: ninguém recalcula nada na mão. E, se toco em outubro, todas as abas
mudam juntas, porque leem o mesmo estado.

**5.** Fecho o app e abro de novo: tudo continua, salvo no SQLite. Hoje o
Cofrinho já tem os dois cadastros, busca, alertas e resumo. Os próximos passos
são a identidade visual e os ajustes finais. Obrigado!
