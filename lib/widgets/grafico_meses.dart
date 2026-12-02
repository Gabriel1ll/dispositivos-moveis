import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../util/formatadores.dart';

class GraficoMeses extends StatelessWidget {
  const GraficoMeses({
    super.key,
    required this.meses,
    required this.mesSelecionado,
    required this.aoEscolherMes,
  });

  final List<({DateTime mes, int total})> meses;
  final DateTime mesSelecionado;
  final void Function(DateTime mes) aoEscolherMes;

  static const _alturaMaximaDaBarra = 120.0;
  static const _alturaMinimaDaBarra = 3.0;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final maiorTotal =
        meses.fold<int>(0, (maior, item) => math.max(maior, item.total));

    return SizedBox(
      height: _alturaMaximaDaBarra + 56,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final item in meses)
            Expanded(
              child: _BarraDoMes(
                rotulo: formatarMesCurto(item.mes),
                valor: item.total == 0 ? '' : formatarMoeda(item.total),
                altura: maiorTotal == 0
                    ? _alturaMinimaDaBarra
                    : math.max(
                        _alturaMinimaDaBarra,
                        item.total / maiorTotal * _alturaMaximaDaBarra,
                      ),
                selecionada: item.mes == mesSelecionado,
                cor: tema.colorScheme.primary,
                aoTocar: () => aoEscolherMes(item.mes),
              ),
            ),
        ],
      ),
    );
  }
}

class _BarraDoMes extends StatelessWidget {
  const _BarraDoMes({
    required this.rotulo,
    required this.valor,
    required this.altura,
    required this.selecionada,
    required this.cor,
    required this.aoTocar,
  });

  final String rotulo;
  final String valor;
  final double altura;
  final bool selecionada;
  final Color cor;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final estiloDoRotulo = tema.textTheme.labelMedium?.copyWith(
      fontWeight: selecionada ? FontWeight.bold : FontWeight.normal,
      color: selecionada ? cor : tema.colorScheme.onSurfaceVariant,
    );

    return InkWell(
      onTap: aoTocar,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(valor, style: tema.textTheme.labelSmall),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
              height: altura,
              decoration: BoxDecoration(
                color: selecionada ? cor : cor.withAlpha(70),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(6)),
              ),
            ),
            const SizedBox(height: 6),
            Text(rotulo, style: estiloDoRotulo),
          ],
        ),
      ),
    );
  }
}
