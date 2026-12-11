import 'package:cofrinho/models/categoria.dart';
import 'package:cofrinho/models/despesa.dart';
import 'package:cofrinho/state/app_store.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  late FakeCategoriaRepository categoriasRepo;
  late FakeDespesaRepository despesasRepo;
  late AppStore store;

  const mercado = Categoria(
    id: 1,
    nome: 'Mercado',
    cor: 0xFF2E7D32,
    orcamentoCentavos: 10000, // R$ 100,00
  );
  const lazer = Categoria(id: 2, nome: 'Lazer', cor: 0xFF6A1B9A);

  setUp(() async {
    categoriasRepo = FakeCategoriaRepository([mercado, lazer]);
    despesasRepo = FakeDespesaRepository([
      Despesa(
        id: 1,
        descricao: 'Feira',
        valorCentavos: 6000,
        data: DateTime(2026, 11, 3),
        categoriaId: 1,
      ),
      Despesa(
        id: 2,
        descricao: 'Supermercado',
        valorCentavos: 5000,
        data: DateTime(2026, 11, 10),
        categoriaId: 1,
      ),
      Despesa(
        id: 3,
        descricao: 'Cinema',
        valorCentavos: 3000,
        data: DateTime(2026, 11, 12),
        categoriaId: 2,
      ),
      Despesa(
        id: 4,
        descricao: 'Show',
        valorCentavos: 2800,
        data: DateTime(2026, 2, 20),
        categoriaId: 2,
      ),
    ]);
    categoriasRepo.despesas = despesasRepo;

    store = AppStore(categoriaRepo: categoriasRepo, despesaRepo: despesasRepo);
    await store.carregar();
    store.irParaMes(DateTime(2026, 11));
  });

  test('carrega categorias em ordem alfabética', () {
    expect(store.categorias.value.map((c) => c.nome), ['Lazer', 'Mercado']);
  });

  test('computeds do mês: total, por categoria e maior despesa', () {
    expect(store.despesasDoMes.value.length, 3);
    expect(store.totalDoMes.value, 14000);
    expect(store.totalPorCategoria.value, {1: 11000, 2: 3000});
    expect(store.maiorDespesa.value?.descricao, 'Feira');
  });

  test('despesas ficam da mais recente para a mais antiga', () {
    expect(
      store.despesasDoMes.value.map((d) => d.descricao),
      ['Cinema', 'Supermercado', 'Feira'],
    );
  });

  test('trocar o mês recalcula tudo sozinho', () {
    store.irParaMes(DateTime(2026, 2));
    expect(store.totalDoMes.value, 2800);
    expect(store.maiorDespesa.value?.descricao, 'Show');
    // fevereiro/2026 tem 28 dias: 2800 / 28 = 100
    expect(store.mediaDiaria.value, 100);

    store.mudarMes(-3); // novembro/2025
    expect(store.despesasDoMes.value, isEmpty);
    expect(store.maiorDespesa.value, isNull);
  });

  test('mudarMes atravessa a virada de ano', () {
    store.irParaMes(DateTime(2026, 12));
    store.mudarMes(1);
    expect(store.mesSelecionado.value, DateTime(2027, 1));
  });

  test('filtro por categoria afeta só a lista visível', () {
    store.alternarFiltro(2);
    expect(store.despesasVisiveis.value.map((d) => d.descricao), ['Cinema']);
    expect(store.totalVisivel.value, 3000);
    expect(store.totalDoMes.value, 14000); // o total do mês não muda

    store.alternarFiltro(2); // tocar de novo remove o filtro
    expect(store.filtroCategoriaId.value, isNull);
  });

  test('orçamento estourado é detectado', () {
    // Mercado: gastou 110,00 de 100,00
    expect(store.categoriasEstouradas.value.map((c) => c.nome), ['Mercado']);
  });

  test('CRUD de despesa atualiza os computeds', () async {
    await store.salvarDespesa(Despesa(
      descricao: 'Pipoca',
      valorCentavos: 1500,
      data: DateTime(2026, 11, 12),
      categoriaId: 2,
    ));
    expect(store.totalDoMes.value, 15500);
    expect(despesasRepo.dados.length, 5);

    final pipoca =
        store.despesas.value.firstWhere((d) => d.descricao == 'Pipoca');
    await store.salvarDespesa(pipoca.copyWith(valorCentavos: 2000));
    expect(store.totalPorCategoria.value[2], 5000);

    await store.removerDespesa(pipoca.id!);
    expect(store.totalDoMes.value, 14000);
    expect(despesasRepo.dados.containsKey(pipoca.id), isFalse);
  });

  test('remover despesa desfaz a mudança se o banco falhar', () async {
    despesasRepo.falharAoRemover = true;
    await expectLater(store.removerDespesa(1), throwsException);
    expect(store.despesas.value.length, 4);
  });

  test('CRUD de categoria', () async {
    await store.salvarCategoria(
      const Categoria(nome: 'Academia', cor: 0xFF1565C0),
    );
    expect(store.categorias.value.map((c) => c.nome),
        ['Academia', 'Lazer', 'Mercado']);

    await store.salvarCategoria(mercado.copyWith(orcamentoCentavos: 20000));
    expect(store.orcamentoTotal.value, 20000);
    expect(store.categoriasEstouradas.value, isEmpty);
  });

  test('excluir categoria leva junto as despesas dela', () async {
    store.alternarFiltro(1);
    await store.removerCategoria(1);

    expect(store.categorias.value.map((c) => c.nome), ['Lazer']);
    expect(store.despesas.value.every((d) => d.categoriaId == 2), isTrue);
    expect(store.filtroCategoriaId.value, isNull);
    expect(despesasRepo.dados.values.any((d) => d.categoriaId == 1), isFalse);
  });

  test('nome de categoria repetido é detectado', () {
    expect(store.nomeDeCategoriaEmUso('  mercado '), isTrue);
    expect(store.nomeDeCategoriaEmUso('Mercado', ignorarId: 1), isFalse);
    expect(store.nomeDeCategoriaEmUso('Viagem'), isFalse);
  });

  group('busca por descrição', () {
    // Quem digita no celular raramente acerta maiúscula e acento: "pao" tem
    // que achar "Pão". A busca só restringe a lista, nunca o total do mês.
    test('ignora maiúsculas e acentos', () async {
      store.definirBusca('SUPER');
      expect(
        store.despesasVisiveis.value.map((d) => d.descricao),
        ['Supermercado'],
      );

      store.definirBusca('cinéma');
      expect(store.despesasVisiveis.value.map((d) => d.descricao), ['Cinema']);

      await store.salvarDespesa(Despesa(
        descricao: 'Pão de queijo',
        valorCentavos: 800,
        data: DateTime(2026, 11, 15),
        categoriaId: 1,
      ));
      store.definirBusca('  pao ');
      expect(
        store.despesasVisiveis.value.map((d) => d.descricao),
        ['Pão de queijo'],
      );
    });

    test('combina com o filtro de categoria e o total visível acompanha', () {
      store.definirBusca('r');
      expect(
        store.despesasVisiveis.value.map((d) => d.descricao),
        ['Supermercado', 'Feira'],
      );
      expect(store.totalVisivel.value, 11000);

      store.alternarFiltro(2);
      expect(store.despesasVisiveis.value, isEmpty);
      expect(store.totalVisivel.value, 0);

      store.definirBusca('');
      expect(store.despesasVisiveis.value.map((d) => d.descricao), ['Cinema']);
      expect(store.totalDoMes.value, 14000);
    });

    test('procura só dentro do mês selecionado', () {
      store.definirBusca('show');
      expect(store.despesasVisiveis.value, isEmpty);

      store.irParaMes(DateTime(2026, 2));
      expect(store.despesasVisiveis.value.map((d) => d.descricao), ['Show']);
    });
  });

  test('restaurar uma despesa excluída a devolve à lista e ao banco', () async {
    // É o "Desfazer" do SnackBar: a despesa volta com o mesmo id, no mesmo
    // lugar da lista, e os totais voltam a contar com ela.
    final cinema = store.despesas.value.firstWhere((d) => d.id == 3);
    await store.removerDespesa(3);
    expect(store.totalDoMes.value, 11000);

    await store.restaurarDespesa(cinema);

    expect(despesasRepo.dados[3], cinema);
    expect(store.totalDoMes.value, 14000);
    expect(
      store.despesasDoMes.value.map((d) => d.descricao),
      ['Cinema', 'Supermercado', 'Feira'],
    );
  });

  group('comparação entre meses', () {
    test('últimos 6 meses terminam no mês selecionado, com zero nos vazios',
        () {
      expect(store.totaisUltimosMeses.value, [
        (mes: DateTime(2026, 6), total: 0),
        (mes: DateTime(2026, 7), total: 0),
        (mes: DateTime(2026, 8), total: 0),
        (mes: DateTime(2026, 9), total: 0),
        (mes: DateTime(2026, 10), total: 0),
        (mes: DateTime(2026, 11), total: 14000),
      ]);
    });

    test('a janela de 6 meses atravessa a virada de ano', () {
      store.irParaMes(DateTime(2026, 2));
      expect(
        store.totaisUltimosMeses.value.map((item) => item.mes),
        [
          DateTime(2025, 9),
          DateTime(2025, 10),
          DateTime(2025, 11),
          DateTime(2025, 12),
          DateTime(2026, 1),
          DateTime(2026, 2),
        ],
      );
      expect(store.totaisUltimosMeses.value.last.total, 2800);
    });

    test('variação percentual sobre o mês anterior', () async {
      await store.salvarDespesa(Despesa(
        descricao: 'Gasolina',
        valorCentavos: 10000,
        data: DateTime(2026, 10, 15),
        categoriaId: 2,
      ));
      store.irParaMes(DateTime(2026, 11));

      expect(store.totalMesAnterior.value, 10000);
      // (140,00 - 100,00) / 100,00 = +40%
      expect(store.variacaoSobreMesAnterior.value, 40);

      store.irParaMes(DateTime(2026, 3));
      // março sem gastos, fevereiro com 28,00: caiu 100%
      expect(store.variacaoSobreMesAnterior.value, -100);
    });

    test('sem gasto no mês anterior não há variação para mostrar', () {
      // Dividir por zero daria infinito; a tela mostra outro texto.
      expect(store.totalMesAnterior.value, 0);
      expect(store.variacaoSobreMesAnterior.value, isNull);
    });
  });

  test('ranking do mês tem só categorias com gasto, da maior para a menor',
      () {
    expect(
      store.rankingDoMes.value
          .map((item) => (item.categoria.nome, item.total)),
      [('Mercado', 11000), ('Lazer', 3000)],
    );

    store.irParaMes(DateTime(2026, 3));
    expect(store.rankingDoMes.value, isEmpty);
  });

  group('observador de orçamento estourado (effect)', () {
    late List<List<String>> avisos;

    void registrarAviso(List<Categoria> novas) {
      avisos.add(novas.map((c) => c.nome).toList());
    }

    setUp(() => avisos = []);

    test('avisa só quando uma categoria PASSA a estourar', () async {
      // Mercado já começa estourado (110,00 de 100,00): isso não é novidade,
      // então registrar o observador não pode gerar aviso.
      final parar = store.observarOrcamentosEstourados(registrarAviso);
      addTearDown(parar);
      expect(avisos, isEmpty);

      await store.salvarCategoria(lazer.copyWith(orcamentoCentavos: 5000));
      expect(avisos, isEmpty, reason: 'Lazer gastou 30,00 de 50,00');

      await store.salvarDespesa(Despesa(
        descricao: 'Teatro',
        valorCentavos: 2500,
        data: DateTime(2026, 11, 20),
        categoriaId: 2,
      ));
      expect(avisos, [
        ['Lazer'],
      ]);

      await store.salvarDespesa(Despesa(
        descricao: 'Sorvete',
        valorCentavos: 100,
        data: DateTime(2026, 11, 21),
        categoriaId: 2,
      ));
      expect(avisos.length, 1, reason: 'Lazer já estava estourado');
    });

    test('volta a avisar se a categoria sai do estouro e estoura de novo',
        () async {
      final parar = store.observarOrcamentosEstourados(registrarAviso);
      addTearDown(parar);

      final feira = store.despesas.value.firstWhere((d) => d.id == 1);
      await store.removerDespesa(1);
      expect(avisos, isEmpty, reason: 'Mercado caiu para 50,00 de 100,00');

      await store.restaurarDespesa(feira);
      expect(avisos, [
        ['Mercado'],
      ]);
    });

    test('trocar de mês não dispara aviso', () {
      final parar = store.observarOrcamentosEstourados(registrarAviso);
      addTearDown(parar);

      // Em fevereiro o Mercado não estoura; voltar para novembro "mostra" de
      // novo um estouro que já existia. Não é uma despesa nova: sem aviso.
      store.irParaMes(DateTime(2026, 2));
      store.irParaMes(DateTime(2026, 11));
      expect(avisos, isEmpty);
    });

    test('depois de parado, o observador não avisa mais', () async {
      final parar = store.observarOrcamentosEstourados(registrarAviso);
      parar();

      await store.salvarCategoria(lazer.copyWith(orcamentoCentavos: 1000));
      expect(avisos, isEmpty);
    });
  });
}
