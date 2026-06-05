import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';
import '../dashboard.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  CampoTab — Vista Cenital Realista del Plantío
// ─────────────────────────────────────────────────────────────────────────────

class CampoTab extends StatefulWidget {
  final SimResult? result;
  const CampoTab({Key? key, this.result}) : super(key: key);
  @override
  State<CampoTab> createState() => _CampoTabState();
}

class _CampoTabState extends State<CampoTab> with TickerProviderStateMixin {
  double _dia = 0;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  int? _getCriticalDay(SimResult r) {
    for (int i = 0; i < r.data.length; i++) {
      if (r.K > 0 && (r.data[i][1] / r.K) > 0.8) return r.data[i][0].toInt();
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.result;
    final maxDia = r?.dias.toDouble() ?? 100.0;
    if (_dia > maxDia) _dia = maxDia;

    double pobDia = 0;
    double nivelPlaga = 0.0;
    String pctK = '0.0';
    String estado = 'CONTROLADO';
    String trend = '→';
    double kEfectivo = 0.0;

    if (r != null) {
      final idx = _dia.toInt().clamp(0, r.data.length - 1);
      pobDia = r.data[idx][1];
      nivelPlaga = (pobDia / (r.K == 0 ? 1.0 : r.K)).clamp(0.0, 1.0);
      pctK = (nivelPlaga * 100).toStringAsFixed(1);
      estado = nivelPlaga > 0.8
          ? 'CRÍTICO'
          : nivelPlaga > 0.6
              ? 'SEVERO'
              : nivelPlaga > 0.4
                  ? 'MODERADO'
                  : nivelPlaga > 0.2
                      ? 'LEVE'
                      : 'CONTROLADO';
      kEfectivo = r.kEfectivo;
      final prevIdx = (idx - 1).clamp(0, r.data.length - 1);
      final prevPob = r.data[prevIdx][1];
      trend = pobDia > prevPob ? '↑' : (pobDia < prevPob ? '↓' : '→');
    }

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          // ── CANVAS CENITAL (70%) ──────────────────────────────────────────
          Expanded(
            flex: 70,
            child: _FieldCanvas(
              dia: _dia.toInt(),
              nivelPlaga: nivelPlaga,
              maxDia: maxDia,
              pulseController: _pulseController,
              result: r,
              estado: estado,
            ),
          ),

          const SizedBox(height: 10),

          // ── PANEL INFERIOR (30%) ──────────────────────────────────────────
          Expanded(
            flex: 30,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Slider de días
                _DaySlider(
                  dia: _dia,
                  maxDia: maxDia,
                  nivelPlaga: nivelPlaga,
                  critDay: r != null ? _getCriticalDay(r) : null,
                  onChanged: (v) => setState(() => _dia = v),
                ),
                // Métricas
                Row(
                  children: [
                    _MetricTile(
                      icon: Icons.pest_control,
                      label: 'POBLACIÓN',
                      value: r != null ? '${pobDia.round()} ind/ha' : '—',
                      accent: Colors.white,
                      trend: r != null ? trend : '',
                    ),
                    _MetricTile(
                      icon: Icons.percent,
                      label: '% DE K',
                      value: r != null ? '$pctK%' : '—',
                      accent: r != null
                          ? (nivelPlaga < 0.2
                              ? kVerdeBrillante
                              : nivelPlaga < 0.5
                                  ? kAmber
                                  : kRojo)
                          : Colors.white30,
                      trend: r != null ? trend : '',
                    ),
                    _MetricTile(
                      icon: Icons.warning_amber_rounded,
                      label: 'ESTADO',
                      value: r != null ? estado : '—',
                      accent: r != null
                          ? _estadoColor(estado)
                          : Colors.white30,
                      trend: '',
                    ),
                    _MetricTile(
                      icon: Icons.bolt,
                      label: 'k EFECTIVO',
                      value: r != null ? kEfectivo.toStringAsFixed(4) : '—',
                      accent: kAzul,
                      trend: '',
                    ),
                  ],
                ),
                // Barra de infestación
                _InfestBar(nivelPlaga: nivelPlaga),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _estadoColor(String estado) {
    switch (estado) {
      case 'CRÍTICO':  return kRojo;
      case 'SEVERO':   return Colors.deepOrange;
      case 'MODERADO': return kAmber;
      case 'LEVE':     return const Color(0xFFB8D43A);
      default:         return kVerdeBrillante;
    }
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  CANVAS CENITAL
// ─────────────────────────────────────────────────────────────────────────────

class _FieldCanvas extends StatelessWidget {
  final int dia;
  final double nivelPlaga;
  final double maxDia;
  final AnimationController pulseController;
  final SimResult? result;
  final String estado;

  const _FieldCanvas({
    required this.dia,
    required this.nivelPlaga,
    required this.maxDia,
    required this.pulseController,
    required this.result,
    required this.estado,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kVerdeBorde, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Fondo cenital
          Positioned.fill(
            child: AnimatedBuilder(
              animation: pulseController,
              builder: (_, __) => CustomPaint(
                painter: _TopDownPainter(
                  dia: dia,
                  nivelPlaga: nivelPlaga,
                  maxDia: maxDia,
                  pulseValue: pulseController.value,
                ),
              ),
            ),
          ),

          // Overlay estado nulo
          if (result == null)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.55),
                child: Center(
                  child: _EmptyState(),
                ),
              ),
            ),

          // HUD superior — título + coordenadas
          Positioned(
            top: 12,
            left: 14,
            child: _HudHeader(dia: dia, nivelPlaga: nivelPlaga),
          ),

          // Leyenda — inferior izquierda
          Positioned(
            bottom: 12,
            left: 14,
            child: _Legend(),
          ),

          // Panel propagación — inferior derecha
          if (result != null)
            Positioned(
              bottom: 12,
              right: 14,
              child: _PropagationBadge(nivelPlaga: nivelPlaga, dia: dia),
            ),

          // Banner alerta crítica
          if (nivelPlaga > 0.8)
            Positioned(
              top: 12,
              left: 100,
              right: 14,
              child: _CriticalBanner(dia: dia),
            ),

          // Escala de mapa
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Center(child: _MapScale()),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  PAINTER CENITAL REALISTA
// ─────────────────────────────────────────────────────────────────────────────

class _TopDownPainter extends CustomPainter {
  final int dia;
  final double nivelPlaga;
  final double maxDia;
  final double pulseValue;

  // Epicentro de propagación (fracción de W/H)
  static const double _epicX = 0.35;
  static const double _epicY = 0.42;

  _TopDownPainter({
    required this.dia,
    required this.nivelPlaga,
    required this.maxDia,
    required this.pulseValue,
  });

  double _hash(int n) {
    final x = math.sin(n * 127.1 + 311.7) * 43758.5453;
    return x - x.floor();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final W = size.width;
    final H = size.height;

    _drawSoilBase(canvas, W, H);
    _drawCornRows(canvas, W, H);
    _drawPropagationField(canvas, W, H);
    _drawPropagationDots(canvas, W, H);
    _drawEpicenter(canvas, W, H);
    _drawCornDetailOverlay(canvas, W, H);
    _drawGridOverlay(canvas, W, H);
    _drawVignette(canvas, W, H);
  }

  // ── Suelo base con textura realista ──────────────────────────────────────
  void _drawSoilBase(Canvas canvas, double W, double H) {
    // Fondo suelo marrón oscuro tipo drone/satélite
    final baseRect = Rect.fromLTWH(0, 0, W, H);

    // Gradiente base — simula iluminación natural desde arriba-izquierda
    final basePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF1C1208), Color(0xFF261808), Color(0xFF1A1006)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(baseRect);
    canvas.drawRect(baseRect, basePaint);

    // Textura de suelo con variación sutil
    final rng = math.Random(42);
    final soilDotPaint = Paint();
    for (int i = 0; i < 600; i++) {
      final tx = rng.nextDouble() * W;
      final ty = rng.nextDouble() * H;
      final shade = 0.12 + rng.nextDouble() * 0.08;
      soilDotPaint.color = Color.fromRGBO(
        (180 * shade).toInt(),
        (110 * shade).toInt(),
        (40 * shade).toInt(),
        0.35 + rng.nextDouble() * 0.3,
      );
      canvas.drawCircle(Offset(tx, ty), 0.8 + rng.nextDouble() * 1.2, soilDotPaint);
    }
  }

  // ── Hileras de maíz vistas desde arriba ──────────────────────────────────
  void _drawCornRows(Canvas canvas, double W, double H) {
    const int rows = 22;
    final rowSpacing = H / rows;

    for (int row = 0; row < rows; row++) {
      final rowY = row * rowSpacing + rowSpacing * 0.5;

      // Cada hilera es una franja de plantas
      // Calculamos si esta hilera está afectada según la propagación
      final distFromEpicX = 0.0; // hileras son horizontales, X no importa para hilera
      final distFromEpicY = ((row / rows.toDouble()) - _epicY).abs();
      final distNorm = math.sqrt(
            math.pow(distFromEpicX, 2) + math.pow(distFromEpicY, 2),
          )
          .clamp(0.0, 1.0);

      // Propagación radial: el radio crece con el nivel de plaga
      final propagRadius = nivelPlaga * 0.75;

      // Plantas individuales en la hilera
      const int plantsPerRow = 28;
      final plantSpacing = W / plantsPerRow;

      for (int p = 0; p < plantsPerRow; p++) {
        final px = p * plantSpacing + plantSpacing * 0.5;
        final py = rowY;

        // Distancia normalizada desde el epicentro
        final dx = (px / W) - _epicX;
        final dy = (py / H) - _epicY;
        final dist = math.sqrt(dx * dx + dy * dy);

        // Determinar si esta planta está afectada
        final affected = dist < propagRadius;
        final affectRatio = affected
            ? ((propagRadius - dist) / propagRadius).clamp(0.0, 1.0)
            : 0.0;

        // Hash para variación natural
        final h = _hash(row * 100 + p);

        _drawTopDownPlant(
          canvas: canvas,
          cx: px + (h - 0.5) * 3,
          cy: py + (h * 2 - 1) * 2,
          affectRatio: affectRatio * nivelPlaga,
          hash: h,
        );
      }
    }
  }

  // ── Planta vista desde arriba (roseta de hojas) ───────────────────────────
  void _drawTopDownPlant(
      {required Canvas canvas,
      required double cx,
      required double cy,
      required double affectRatio,
      required double hash}) {
    final int numLeaves = 6 + (hash * 3).toInt();
    final double plantRadius = 7.0 + hash * 4.0;

    // Color según estado
    Color leafColor;
    if (affectRatio > 0.7) {
      leafColor = Color.lerp(
        const Color(0xFF7A3010),
        const Color(0xFF3A1808),
        (affectRatio - 0.7) / 0.3,
      )!;
    } else if (affectRatio > 0.35) {
      leafColor = Color.lerp(
        const Color(0xFF8E9A20),
        const Color(0xFF7A3010),
        (affectRatio - 0.35) / 0.35,
      )!;
    } else if (affectRatio > 0.1) {
      leafColor = Color.lerp(
        const Color(0xFF2E8B3A),
        const Color(0xFF8E9A20),
        affectRatio / 0.35,
      )!;
    } else {
      leafColor = Color.lerp(
        const Color(0xFF1A6B2A),
        const Color(0xFF2E8B3A),
        hash,
      )!;
    }

    final leafPaint = Paint()
      ..color = leafColor
      ..style = PaintingStyle.fill;

    // Sombra de la planta
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.4)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);

    for (int l = 0; l < numLeaves; l++) {
      final angle = (l / numLeaves) * math.pi * 2 + hash * 0.6;
      final len = plantRadius * (0.7 + hash * 0.3);
      final ex = cx + math.cos(angle) * len;
      final ey = cy + math.sin(angle) * len;

      // Sombra
      final shadowPath = Path()
        ..moveTo(cx + 1.5, cy + 1.5)
        ..quadraticBezierTo(
          cx + math.cos(angle) * len * 0.5 + 1.5,
          cy + math.sin(angle) * len * 0.5 + 2.0,
          ex + 1.5,
          ey + 2.0,
        );
      canvas.drawPath(
        shadowPath,
        Paint()
          ..color = Colors.black.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..strokeCap = StrokeCap.round,
      );

      // Hoja
      final leafPath = Path()
        ..moveTo(cx, cy)
        ..quadraticBezierTo(
          cx + math.cos(angle) * len * 0.5,
          cy + math.sin(angle) * len * 0.5,
          ex,
          ey,
        );
      canvas.drawPath(
        leafPath,
        Paint()
          ..color = leafColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.0 + hash * 1.5
          ..strokeCap = StrokeCap.round,
      );
    }

    // Centro de la planta
    canvas.drawCircle(
      Offset(cx, cy),
      2.0 + hash * 1.0,
      Paint()..color = leafColor.withOpacity(0.9),
    );
  }

  // ── Campo de propagación (heatmap radial) ─────────────────────────────────
  void _drawPropagationField(Canvas canvas, double W, double H) {
    if (nivelPlaga < 0.05) return;

    final epicX = W * _epicX;
    final epicY = H * _epicY;
    final maxRadius = math.sqrt(W * W + H * H) * 0.75 * nivelPlaga;

    // Gradiente radial de calor — muy sutil para no tapar las plantas
    final zones = [
      (0.0, const Color(0x00FF2200)),
      (0.3, const Color(0x08FF4400)),
      (0.6, const Color(0x14FF6600)),
      (0.85, const Color(0x1AFF8800)),
      (1.0, const Color(0x22FFAA00)),
    ];

    for (int z = zones.length - 1; z >= 0; z--) {
      final radius = maxRadius * zones[z].$1;
      if (radius <= 0) continue;
      canvas.drawCircle(
        Offset(epicX, epicY),
        radius,
        Paint()..color = zones[z].$2,
      );
    }
  }

  // ── Puntos de propagación (partículas de plaga) ────────────────────────────
  void _drawPropagationDots(Canvas canvas, double W, double H) {
    if (nivelPlaga < 0.03) return;

    final epicX = W * _epicX;
    final epicY = H * _epicY;
    final spreadRadius = math.min(W, H) * 0.85 * nivelPlaga;

    // Número de puntos según nivel
    final numDots = (nivelPlaga * 320).toInt().clamp(0, 320);

    for (int i = 0; i < numDots; i++) {
      // Distribución de Poisson-disk aproximada con hash
      final angle = _hash(i * 7 + dia * 3) * math.pi * 2;
      final rawDist = _hash(i * 13 + 7) * spreadRadius;
      // Concentración hacia el epicentro
      final dist = rawDist * math.sqrt(rawDist / spreadRadius);

      final dotX = epicX + math.cos(angle) * dist;
      final dotY = epicY + math.sin(angle) * dist;

      if (dotX < 0 || dotX > W || dotY < 0 || dotY > H) continue;

      // Distancia relativa al epicentro → define color y tamaño
      final distNorm = (dist / spreadRadius).clamp(0.0, 1.0);

      // Color del punto: rojo brillante en centro → naranja → amarillo en borde
      final Color dotColor;
      final double dotSize;

      if (distNorm < 0.25) {
        // Núcleo activo — rojo intenso
        dotColor = Color.lerp(
          const Color(0xFFFF1A00),
          const Color(0xFFFF4400),
          distNorm / 0.25,
        )!;
        dotSize = 2.8 + _hash(i) * 1.4;
      } else if (distNorm < 0.55) {
        // Zona de expansión — naranja
        dotColor = Color.lerp(
          const Color(0xFFFF5500),
          const Color(0xFFFF8800),
          (distNorm - 0.25) / 0.30,
        )!;
        dotSize = 2.0 + _hash(i) * 1.0;
      } else {
        // Frente de avance — amarillo tenue
        dotColor = Color.lerp(
          const Color(0xFFFFAA00),
          const Color(0xFFFFCC44),
          (distNorm - 0.55) / 0.45,
        )!.withOpacity(0.65 - distNorm * 0.4);
        dotSize = 1.4 + _hash(i) * 0.8;
      }

      // Glow suave
      canvas.drawCircle(
        Offset(dotX, dotY),
        dotSize * 2.2,
        Paint()..color = dotColor.withOpacity(0.12),
      );
      // Punto sólido
      canvas.drawCircle(
        Offset(dotX, dotY),
        dotSize,
        Paint()..color = dotColor.withOpacity(0.88),
      );
    }

    // Pulso animado en el epicentro
    if (nivelPlaga > 0.1) {
      final pulseRadius = 8.0 + pulseValue * 28.0;
      final pulseOpacity = (1.0 - pulseValue) * 0.45;
      canvas.drawCircle(
        Offset(epicX, epicY),
        pulseRadius,
        Paint()
          ..color = const Color(0xFFFF2200).withOpacity(pulseOpacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }
  }

  // ── Epicentro marcado ─────────────────────────────────────────────────────
  void _drawEpicenter(Canvas canvas, double W, double H) {
    if (nivelPlaga < 0.03) return;

    final epicX = W * _epicX;
    final epicY = H * _epicY;

    // Cruz de mira
    const crossSize = 8.0;
    final crossPaint = Paint()
      ..color = const Color(0xFFFF2200).withOpacity(0.9)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(epicX - crossSize, epicY),
      Offset(epicX + crossSize, epicY),
      crossPaint,
    );
    canvas.drawLine(
      Offset(epicX, epicY - crossSize),
      Offset(epicX, epicY + crossSize),
      crossPaint,
    );
    canvas.drawCircle(
      Offset(epicX, epicY),
      5.5,
      Paint()
        ..color = const Color(0xFFFF2200).withOpacity(0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    canvas.drawCircle(
      Offset(epicX, epicY),
      2.0,
      Paint()..color = const Color(0xFFFF4400),
    );
  }

  // ── Overlay de brillo de hojas (micro-detalle) ────────────────────────────
  void _drawCornDetailOverlay(Canvas canvas, double W, double H) {
    // Líneas de brillo en las hileras para dar sensación de volumen
    const int rows = 22;
    final rowSpacing = H / rows;
    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.03)
      ..strokeWidth = 1.0;

    for (int row = 0; row < rows; row++) {
      final rowY = row * rowSpacing + rowSpacing * 0.3;
      canvas.drawLine(Offset(0, rowY), Offset(W, rowY), highlightPaint);
    }
  }

  // ── Grid de coordenadas (estilo GIS) ──────────────────────────────────────
  void _drawGridOverlay(Canvas canvas, double W, double H) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.04)
      ..strokeWidth = 0.6;

    const int gridLines = 8;
    for (int i = 1; i < gridLines; i++) {
      final x = W * i / gridLines;
      final y = H * i / gridLines;
      canvas.drawLine(Offset(x, 0), Offset(x, H), gridPaint);
      canvas.drawLine(Offset(0, y), Offset(W, y), gridPaint);
    }
  }

  // ── Viñeta perimetral ─────────────────────────────────────────────────────
  void _drawVignette(Canvas canvas, double W, double H) {
    final rect = Rect.fromLTWH(0, 0, W, H);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.transparent,
            Colors.black.withOpacity(0.45),
          ],
          radius: 0.85,
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _TopDownPainter old) =>
      old.dia != dia ||
      old.nivelPlaga != nivelPlaga ||
      old.pulseValue != pulseValue;
}

// ─────────────────────────────────────────────────────────────────────────────
//  HUD SUPERIOR
// ─────────────────────────────────────────────────────────────────────────────

class _HudHeader extends StatelessWidget {
  final int dia;
  final double nivelPlaga;
  const _HudHeader({required this.dia, required this.nivelPlaga});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kVerdeBorde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'VISTA CENITAL — CAMPO EXPERIMENTAL',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 9,
              color: kVerdeBrillante,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'DÍA ${dia.toString().padLeft(3, '0')}  |  ZOOM 1:2500  |  ALT ~80m',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 8,
              color: kTextoSec,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  LEYENDA
// ─────────────────────────────────────────────────────────────────────────────

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.65),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kVerdeBorde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'LEYENDA',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 8,
              color: kTextoSec,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          _row(const Color(0xFF2E8B3A), 'Planta sana'),
          _row(const Color(0xFF8E9A20), 'Infest. leve'),
          _row(const Color(0xFF7A3010), 'Infest. severa'),
          _row(const Color(0xFF3A1808), 'Planta muerta'),
          _dotRow(const Color(0xFFFF2200), 'Epicentro activo'),
          _dotRow(const Color(0xFFFF8800), 'Frente propagación'),
          _dotRow(const Color(0xFFFFCC44), 'Borde de avance'),
        ],
      ),
    );
  }

  Widget _row(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 4,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 8.5,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dotRow(Color color, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 9,
            height: 9,
            margin: const EdgeInsets.only(right: 4, left: 4),
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: color.withOpacity(0.5), blurRadius: 4),
              ],
            ),
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 8.5,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BADGE DE PROPAGACIÓN
// ─────────────────────────────────────────────────────────────────────────────

class _PropagationBadge extends StatelessWidget {
  final double nivelPlaga;
  final int dia;
  const _PropagationBadge({required this.nivelPlaga, required this.dia});

  @override
  Widget build(BuildContext context) {
    final pct = (nivelPlaga * 100).toStringAsFixed(0);
    final area = (nivelPlaga * nivelPlaga * 8500).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.65),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: nivelPlaga > 0.6
              ? kRojo.withOpacity(0.6)
              : kVerdeBorde,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'PROPAGACIÓN',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 8,
              color: kTextoSec,
              letterSpacing: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$pct% del campo',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 13,
              color: nivelPlaga > 0.6 ? kRojo : kAmber,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '~$area m² afectados',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 8,
              color: Colors.white.withOpacity(0.55),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ESCALA DEL MAPA
// ─────────────────────────────────────────────────────────────────────────────

class _MapScale extends StatelessWidget {
  const _MapScale();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.45),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 2,
            color: Colors.white.withOpacity(0.6),
          ),
          const SizedBox(width: 5),
          Text(
            '25 m',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 8,
              color: Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ESTADO VACÍO
// ─────────────────────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      decoration: BoxDecoration(
        color: kVerdePanel.withOpacity(0.95),
        border: Border.all(color: kVerdeBorde),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 24,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: kVerde.withOpacity(0.12),
              shape: BoxShape.circle,
              border: Border.all(color: kVerdeBorde),
            ),
            child: Icon(
              Icons.satellite_alt,
              color: kVerdeBrillante,
              size: 28,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'IMAGEN DE CAMPO NO DISPONIBLE',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 11,
              color: kVerdeBrillante,
              letterSpacing: 1.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Configura los parámetros y presiona ▶ Calcular\npara visualizar la propagación cenital',
            textAlign: TextAlign.center,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 10,
              color: kTextoSec,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BANNER CRÍTICO
// ─────────────────────────────────────────────────────────────────────────────

class _CriticalBanner extends StatefulWidget {
  final int dia;
  const _CriticalBanner({required this.dia});

  @override
  State<_CriticalBanner> createState() => _CriticalBannerState();
}

class _CriticalBannerState extends State<_CriticalBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      builder: (_, __) => Opacity(
        opacity: _opacity.value,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
          decoration: BoxDecoration(
            color: kRojo.withOpacity(0.88),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: kRojo.withOpacity(0.35),
                blurRadius: 10,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_rounded, color: Colors.white, size: 14),
              const SizedBox(width: 8),
              Text(
                'INFESTACIÓN CRÍTICA — DÍA ${widget.dia} — APLICAR CONTROL INMEDIATO',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  SLIDER DE DÍAS
// ─────────────────────────────────────────────────────────────────────────────

class _DaySlider extends StatelessWidget {
  final double dia;
  final double maxDia;
  final double nivelPlaga;
  final int? critDay;
  final ValueChanged<double> onChanged;

  const _DaySlider({
    required this.dia,
    required this.maxDia,
    required this.nivelPlaga,
    required this.critDay,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxDia > 0 ? dia / maxDia : 0.0;
    final trackColor = Color.lerp(kVerde, kRojo, progress)!;

    return LayoutBuilder(
      builder: (context, constraints) {
        final sliderWidth = constraints.maxWidth - 88;
        final double? flagLeft = critDay != null && maxDia > 0
            ? (critDay! / maxDia) * sliderWidth + 24
            : null;

        return Row(
          children: [
            Text(
              'DÍA',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 10,
                color: kTextoSec,
                letterSpacing: 1.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  SliderTheme(
                    data: SliderThemeData(
                      trackHeight: 3,
                      activeTrackColor: trackColor,
                      inactiveTrackColor: Colors.white.withOpacity(0.07),
                      thumbColor: trackColor,
                      overlayColor: trackColor.withOpacity(0.18),
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 7),
                    ),
                    child: Slider(
                      value: dia,
                      min: 0,
                      max: maxDia,
                      onChanged: onChanged,
                    ),
                  ),
                  if (flagLeft != null)
                    Positioned(
                      left: flagLeft - 38,
                      top: -20,
                      child: _CritFlag(dia: critDay!),
                    ),
                ],
              ),
            ),
            Container(
              width: 46,
              padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: trackColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: trackColor.withOpacity(0.35)),
              ),
              child: Text(
                dia.toInt().toString(),
                textAlign: TextAlign.center,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 13,
                  color: trackColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CritFlag extends StatelessWidget {
  final int dia;
  const _CritFlag({required this.dia});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            color: kRojo,
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: kRojo.withOpacity(0.4),
                blurRadius: 5,
              ),
            ],
          ),
          child: Text(
            '⚠ D$dia',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 8,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Container(width: 1.5, height: 8, color: kRojo),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  TARJETA DE MÉTRICA
// ─────────────────────────────────────────────────────────────────────────────

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  final String trend;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
    required this.trend,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 74,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: kVerdePanel,
          border: Border.all(color: kVerdeBorde),
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: accent.withOpacity(0.06),
              blurRadius: 6,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, size: 13, color: accent.withOpacity(0.7)),
                if (trend.isNotEmpty)
                  Text(
                    trend,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: trend == '↑'
                          ? kRojo
                          : trend == '↓'
                              ? kVerdeBrillante
                              : kTextoSec,
                    ),
                  ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.jetBrainsMono(
                    fontSize: 8,
                    color: kTextoSec,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  BARRA DE INFESTACIÓN
// ─────────────────────────────────────────────────────────────────────────────

class _InfestBar extends StatelessWidget {
  final double nivelPlaga;
  const _InfestBar({required this.nivelPlaga});

  @override
  Widget build(BuildContext context) {
    const segments = [
      ('CONTROLADO', Color(0xFF38A850)),
      ('LEVE',       Color(0xFF8E9A20)),
      ('MODERADO',   Color(0xFFF5A623)),
      ('SEVERO',     Colors.deepOrange),
      ('CRÍTICO',    Color(0xFFE53E3E)),
    ];

    final activeIdx = (nivelPlaga * 5).floor().clamp(0, 4);

    return Row(
      children: List.generate(5, (i) {
        final isActive = i == activeIdx;
        final col = segments[i].$2;
        return Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: isActive ? 26 : 22,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: col.withOpacity(isActive ? 0.88 : 0.12),
              border: Border.all(
                color: isActive ? Colors.white.withOpacity(0.5) : col.withOpacity(0.3),
                width: isActive ? 1.5 : 0.8,
              ),
              borderRadius: BorderRadius.circular(4),
              boxShadow: isActive
                  ? [BoxShadow(color: col.withOpacity(0.45), blurRadius: 8)]
                  : [],
            ),
            child: Center(
              child: Text(
                segments[i].$1,
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 8,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: isActive
                      ? Colors.white
                      : Colors.white.withOpacity(0.3),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
