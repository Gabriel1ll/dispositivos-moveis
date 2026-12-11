import 'package:cofrinho/app.dart';
import 'package:cofrinho/models/categoria.dart';
import 'package:cofrinho/models/despesa.dart';
import 'package:cofrinho/state/app_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// Rolar além do começo ou do fim de uma lista não pode distorcer a tela.
///
/// No Android 12+ com Material 3, o Flutter estica o conteúdo quando a rolagem
/// passa da borda. Com o trackpad do Mac no emulador o esticamento ficava
/// exagerado e a tela inteira se deformava, então a equipe decidiu tirar o
/// efeito do app todo: a lista simplesmente para na borda.
void main() {
  testWidgets(
    'puxar além do topo do Resumo não estica nem move o conteúdo',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      final hoje = DateTime.now();
      final categoriasRepo = FakeCategoriaRepository(const [
        Categoria(
          id: 1,
          nome: 'Mercado',
          cor: 0xFF2E7D32,
          orcamentoCentavos: 50000,
        ),
      ]);
      final despesasRepo = FakeDespesaRepository([
        Despesa(
          id: 1,
          descricao: 'Feira',
          valorCentavos: 4590,
          data: DateTime(hoje.year, hoje.month, 1),
          categoriaId: 1,
        ),
      ]);
      categoriasRepo.despesas = despesasRepo;
      final store = AppStore(
        categoriaRepo: categoriasRepo,
        despesaRepo: despesasRepo,
      );
      await store.carregar();

      await tester.pumpWidget(CofrinhoApp(store: store));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.pie_chart_outline));
      await tester.pumpAndSettle();

      final secao = find.text('Gastos por categoria');
      final posicaoAntesDoGesto = tester.getRect(secao);

      // Arrasta para baixo estando no topo: é a rolagem "além da borda".
      // A posição é medida com o dedo ainda na tela, enquanto o efeito
      // estaria ativo.
      final gesto = await tester.startGesture(
        tester.getCenter(find.text('Gasto no mês')),
      );
      for (var passo = 0; passo < 10; passo++) {
        await gesto.moveBy(const Offset(0, 40));
        await tester.pump(const Duration(milliseconds: 16));
      }

      expect(tester.getRect(secao), posicaoAntesDoGesto);

      await gesto.up();
      await tester.pumpAndSettle();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
