import 'dart:math' as math;

import 'package:flutter/material.dart';

typedef FatiaDaRosca = ({Color cor, int valor});

class GraficoRosca extends StatelessWidget {
  const GraficoRosca({
    super.key,
    required this.fatias,
    required this.rotuloCentral,
    required this.valorCentral,
  });

  final List<FatiaDaRosca> fatias;
  final String rotuloCentral;
  final String valorCentral;

  static const _diametro = 184.0;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return SizedBox.square(
      dimension: _diametro,
      child: CustomPaint(
        painter: _PintorDaRosca(
          fatias: fatias,
          corDaTrilha: tema.colorScheme.surfaceContainerHighest,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(rotuloCentral, style: tema.textTheme.labelMedium),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    valorCentral,
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PintorDaRosca extends CustomPainter {
  _PintorDaRosca({required this.fatias, required this.corDaTrilha});

  final List<FatiaDaRosca> fatias;
  final Color corDaTrilha;

  static const _espessura = 24.0;
  static const _espacoEntreFatias = 0.03;

  @override
  void paint(Canvas canvas, Size size) {
    final raio = (size.shortestSide - _espessura) / 2;
    final area =
        Rect.fromCircle(center: size.center(Offset.zero), radius: raio);
    final pincel = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _espessura;

    canvas.drawArc(area, 0, 2 * math.pi, false, pincel..color = corDaTrilha);

    final total = fatias.fold<int>(0, (soma, fatia) => soma + fatia.valor);
    if (total == 0) return;

    final espaco = fatias.length > 1 ? _espacoEntreFatias : 0.0;
    var anguloInicial = -math.pi / 2;
    for (final fatia in fatias) {
      final abertura = 2 * math.pi * fatia.valor / total;
      canvas.drawArc(
        area,
        anguloInicial + espaco / 2,
        math.max(abertura - espaco, 0.001),
        false,
        pincel..color = fatia.cor,
      );
      anguloInicial += abertura;
    }
  }

  @override
  bool shouldRepaint(_PintorDaRosca anterior) =>
      anterior.fatias != fatias || anterior.corDaTrilha != corDaTrilha;
}
