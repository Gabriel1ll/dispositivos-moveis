import 'package:flutter/material.dart';
import 'package:signals/signals_flutter.dart';

import '../models/categoria.dart';
import '../state/store_scope.dart';
import '../util/formatadores.dart';
import 'categorias_screen.dart';
import 'despesas_screen.dart';
import 'resumo_screen.dart';

/// Tela principal com três abas.
///
/// A aba selecionada é um signal **local** desta tela. Repare que não há
/// nenhum `setState`: trocar `_aba.value` já reconstrói o `SignalBuilder`.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _abaResumo = 2;

  final _aba = signal(0);
  late final EffectCleanup _pararAlertaDeOrcamento;

  @override
  void initState() {
    super.initState();
    _pararAlertaDeOrcamento = StoreScope.read(context)
        .observarOrcamentosEstourados(_agendarAlertaDeOrcamento);
  }

  @override
  void dispose() {
    _pararAlertaDeOrcamento();
    _aba.dispose();
    super.dispose();
  }

  void _agendarAlertaDeOrcamento(List<Categoria> novasEstouradas) {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => _mostrarAlertaDeOrcamento(novasEstouradas))
      ..ensureVisualUpdate();
  }

  void _mostrarAlertaDeOrcamento(List<Categoria> novasEstouradas) {
    if (!mounted) return;
    final store = StoreScope.read(context);
    final cores = Theme.of(context).colorScheme;

    final String texto;
    if (novasEstouradas.length == 1) {
      final categoria = novasEstouradas.single;
      final gasto = store.totalPorCategoria.peek()[categoria.id] ?? 0;
      texto = '${categoria.nome} passou do orçamento: '
          '${formatarMoeda(gasto)} de ${formatarMoeda(categoria.orcamentoCentavos)}';
    } else {
      final nomes = novasEstouradas.map((categoria) => categoria.nome);
      texto = '${nomes.join(', ')} passaram do orçamento';
    }

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          duration: const Duration(seconds: 6),
          backgroundColor: cores.errorContainer,
          content: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: cores.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  texto,
                  style: TextStyle(color: cores.onErrorContainer),
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: 'Ver resumo',
            textColor: cores.onErrorContainer,
            onPressed: () => _aba.value = _abaResumo,
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return SignalBuilder(
      builder: (context) {
        final aba = _aba.value;
        return Scaffold(
          // IndexedStack mantém as três abas vivas (preserva a rolagem).
          body: IndexedStack(
            index: aba,
            children: const [
              DespesasScreen(),
              CategoriasScreen(),
              ResumoScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: aba,
            onDestinationSelected: (i) => _aba.value = i,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long),
                label: 'Despesas',
              ),
              NavigationDestination(
                icon: Icon(Icons.category_outlined),
                selectedIcon: Icon(Icons.category),
                label: 'Categorias',
              ),
              NavigationDestination(
                icon: Icon(Icons.pie_chart_outline),
                selectedIcon: Icon(Icons.pie_chart),
                label: 'Resumo',
              ),
            ],
          ),
        );
      },
    );
  }
}
