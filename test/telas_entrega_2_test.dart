import 'package:cofrinho/app.dart';
import 'package:cofrinho/models/categoria.dart';
import 'package:cofrinho/models/despesa.dart';
import 'package:cofrinho/state/app_store.dart';
import 'package:cofrinho/util/formatadores.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// Testes de tela das funcionalidades do vídeo da Entrega 2
/// (`.planning/001-funcionalidades-entrega-2.md`).
void main() {
  final hoje = DateTime.now();
  final inicioDoMes = DateTime(hoje.year, hoje.month, 1);

  late FakeCategoriaRepository categoriasRepo;
  late FakeDespesaRepository despesasRepo;
  late AppStore store;

  setUp(() async {
    categoriasRepo = FakeCategoriaRepository(const [
      Categoria(id: 1, nome: 'Mercado', cor: 0xFF2E7D32),
      Categoria(id: 2, nome: 'Lazer', cor: 0xFF6A1B9A, orcamentoCentavos: 5000),
    ]);
    despesasRepo = FakeDespesaRepository([
      Despesa(
        id: 1,
        descricao: 'Feira',
        valorCentavos: 4590,
        data: inicioDoMes,
        categoriaId: 1,
      ),
      Despesa(
        id: 2,
        descricao: 'Padaria',
        valorCentavos: 1000,
        data: inicioDoMes,
        categoriaId: 1,
      ),
      Despesa(
        id: 3,
        descricao: 'Cinema',
        valorCentavos: 3000,
        data: inicioDoMes,
        categoriaId: 2,
      ),
      Despesa(
        id: 4,
        descricao: 'Feira do mês passado',
        valorCentavos: 6000,
        data: DateTime(hoje.year, hoje.month - 1, 10),
        categoriaId: 1,
      ),
    ]);
    categoriasRepo.despesas = despesasRepo;
    store = AppStore(categoriaRepo: categoriasRepo, despesaRepo: despesasRepo);
    await store.carregar();
  });

  /// Tela de um celular comum (360 x 780 pontos), para pegar overflow que a
  /// tela padrão de teste (800 x 600) esconderia.
  void usarTamanhoDeCelular(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  Future<void> abrirApp(WidgetTester tester) async {
    await tester.pumpWidget(CofrinhoApp(store: store));
    await tester.pumpAndSettle();
  }

  testWidgets('buscar filtra a lista e o total enquanto se digita',
      (tester) async {
    await abrirApp(tester);

    await tester.tap(find.byTooltip('Buscar despesa'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'pad');
    await tester.pumpAndSettle();

    expect(find.text('Padaria'), findsOneWidget);
    expect(find.text('Feira'), findsNothing);
    expect(find.text('Total da busca'), findsOneWidget);
    expect(find.text(r'R$ 10,00'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'xyz');
    await tester.pumpAndSettle();
    expect(find.textContaining('Nenhuma despesa com "xyz"'), findsOneWidget);

    // Fechar a busca limpa o texto no store: a lista volta inteira.
    await tester.tap(find.byTooltip('Fechar busca'));
    await tester.pumpAndSettle();
    expect(store.textoBusca.value, '');
    expect(find.text('Feira'), findsOneWidget);
    expect(find.text('Total do mês'), findsOneWidget);
  });

  testWidgets('excluir deslizando e tocar em "Desfazer" devolve a despesa',
      (tester) async {
    await abrirApp(tester);

    await tester.drag(find.text('Padaria'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Excluir'));
    await tester.pumpAndSettle();

    expect(find.text('Padaria'), findsNothing);
    expect(despesasRepo.dados.containsKey(2), isFalse);

    await tester.tap(find.text('Desfazer'));
    await tester.pumpAndSettle();

    expect(find.text('Padaria'), findsOneWidget);
    expect(despesasRepo.dados[2]?.descricao, 'Padaria');
  });

  testWidgets(
      'lançar uma despesa que estoura o orçamento mostra o alerta, '
      'e "Ver resumo" abre o Resumo', (tester) async {
    await abrirApp(tester);

    await tester.tap(find.text('Nova despesa'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Descrição'),
      'Teatro',
    );
    await tester.enterText(find.widgetWithText(TextFormField, 'Valor'), '25');
    await tester.tap(find.widgetWithText(ChoiceChip, 'Lazer'));
    await tester.tap(find.text('Salvar despesa'));
    await tester.pumpAndSettle();

    // Lazer: 30,00 + 25,00 = 55,00 de 50,00. Quem mostra o aviso é um
    // effect registrado na HomeScreen; o formulário não sabe de nada.
    expect(
      find.text(r'Lazer passou do orçamento: R$ 55,00 de R$ 50,00'),
      findsOneWidget,
    );

    await tester.tap(find.text('Ver resumo'));
    await tester.pumpAndSettle();
    expect(find.text('Gasto no mês'), findsOneWidget);
  });

  testWidgets('despesa que não estoura o orçamento não mostra alerta',
      (tester) async {
    await abrirApp(tester);

    await store.salvarDespesa(Despesa(
      descricao: 'Pipoca',
      valorCentavos: 500,
      data: inicioDoMes,
      categoriaId: 2,
    ));
    await tester.pumpAndSettle();

    expect(find.textContaining('passou do orçamento'), findsNothing);
  });

  testWidgets('Resumo mostra comparação, rosca e meses num celular',
      (tester) async {
    usarTamanhoDeCelular(tester);
    await abrirApp(tester);

    await tester.tap(find.byIcon(Icons.pie_chart_outline));
    await tester.pumpAndSettle();

    // 85,90 neste mês contra 60,00 no anterior: +43%
    final mesAnterior = DateTime(hoje.year, hoje.month - 1);
    expect(
      find.text('43% acima de ${formatarNomeDoMes(mesAnterior)}'),
      findsOneWidget,
    );
    expect(find.text('Gastos por categoria'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Últimos 6 meses'), 200);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('tocar numa barra do histórico troca o mês em todas as abas',
      (tester) async {
    usarTamanhoDeCelular(tester);
    await abrirApp(tester);

    await tester.tap(find.byIcon(Icons.pie_chart_outline));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Últimos 6 meses'), 200);
    await tester.pumpAndSettle();

    final mesAnterior = DateTime(hoje.year, hoje.month - 1);
    await tester.tap(find.text(formatarMesCurto(mesAnterior)));
    await tester.pumpAndSettle();

    expect(store.mesSelecionado.value, mesAnterior);

    await tester.tap(find.byIcon(Icons.receipt_long_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Feira do mês passado'), findsOneWidget);
  });
}
