import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api_service.dart';
import 'tabs/simulacion_tab.dart';
import 'tabs/predicciones_tab.dart';
import 'tabs/datos_tab.dart';
import 'tabs/modelo_tab.dart';
import 'tabs/campo_tab.dart';

const kVerde = Color(0xFF38A850);
const kVerdeBrillante = Color(0xFF5DE37A);
const kVerdeOscuro = Color(0xFF0B1F10);
const kVerdeMedio = Color(0xFF13301A);
const kVerdePanel = Color(0xFF162B1C);
const kVerdeBorde = Color(0x3338A850);
const kAmber = Color(0xFFF5A623);
const kRojo = Color(0xFFE53E3E);
const kAzul = Color(0xFF3B82F6);
const kTextoSec = Color(0xFF6EA87D);
const kTextoDim = Color(0xFF3D6347);

class Dashboard extends StatefulWidget {
  const Dashboard({Key? key}) : super(key: key);
  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  double temp = 28, hum = 75, lluv = 30, p0 = 50, K = 4000;
  int dias = 60;
  bool isSimulating = false;
  SimResult? result;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  Future<void> ejecutar() async {
    setState(() => isSimulating = true);
    try {
      final r = await ApiService.simularBarrenador(
        temp: temp, hum: hum, lluv: lluv, P0: p0, K: K, dias: dias,
      );
      setState(() { result = r; });
      _tabController.animateTo(0);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('$e'), backgroundColor: kRojo,
      ));
    } finally {
      setState(() => isSimulating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildHeader(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [kVerdeOscuro, kVerdeMedio],
          ),
        ),
        child: Row(
          children: [
            _buildSidebar(),
            Expanded(
              child: Column(
                children: [
                  TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    indicatorColor: kVerdeBrillante,
                    labelColor: kVerdeBrillante,
                    unselectedLabelColor: kTextoDim,
                    labelStyle: GoogleFonts.jetBrainsMono(fontSize: 11, letterSpacing: 1),
                    tabs: [
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.show_chart, size: 16),
                            SizedBox(width: 6),
                            Text('SIMULACIÓN'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.warning_amber, size: 16),
                            SizedBox(width: 6),
                            Text('PREDICCIONES'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.table_chart, size: 16),
                            SizedBox(width: 6),
                            Text('DATOS'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.functions, size: 16),
                            SizedBox(width: 6),
                            Text('MODELO'),
                          ],
                        ),
                      ),
                      Tab(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.grass, size: 16),
                            SizedBox(width: 6),
                            Text('CAMPO VISUAL'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        SimulacionTab(result: result),
                        PrediccionesTab(result: result),
                        DatosTab(result: result),
                        const ModeloTab(),
                        CampoTab(result: result),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildHeader() {
    return AppBar(
      backgroundColor: const Color(0xFF0D2412),
      elevation: 1,
      title: Row(
        children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [kVerde, kVerdeBrillante]),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [BoxShadow(color: kVerdeBrillante.withOpacity(0.25), blurRadius: 20)],
            ),
            child: const Center(child: Text('🌿', style: TextStyle(fontSize: 20))),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(TextSpan(children: [
                TextSpan(text: 'AgroSim ', style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                TextSpan(text: 'Barrenador', style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700, color: kVerdeBrillante)),
              ])),
              Text('Series de Potencias · T · H · P₁₅ · Caña de azúcar',
                style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kTextoSec, letterSpacing: 2)),
            ],
          ),
        ],
      ),
      actions: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PulsingDot(color: _getRiesgoColor()),
            const SizedBox(width: 8),
            Text(
              _getRiesgoText(),
              style: GoogleFonts.jetBrainsMono(
                fontSize: 9,
                color: _getRiesgoColor(),
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
          ],
        ),
        const SizedBox(width: 16),
        _badge('🐛 Diatraea saccharalis', kAmber),
        const SizedBox(width: 8),
        _badge('UAMMante 2026 · 4°E', kVerde),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _badge(String text, Color c) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withOpacity(0.12),
        border: Border.all(color: c.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: c, letterSpacing: 1.5)),
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 295,
      color: kVerdePanel,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _especieCard(),
                  const SizedBox(height: 12),
                  _seccion('🌡️ Temperatura — El Motor', [
                    _slider('Temperatura (°C)', temp, 10, 45, (v) => setState(() => temp = v), optMin: 24, optMax: 28),
                    _nota('↑ T → ↑ velocidad del ciclo reproductivo. Óptimo: 25–28 °C.'),
                  ]),
                  _seccion('💧 Humedad — El Escudo', [
                    _slider('Humedad relativa (%)', hum, 20, 100, (v) => setState(() => hum = v), optMin: 65, optMax: 80),
                    _nota('↑ H → ↑ supervivencia de huevos y larvas.'),
                  ]),
                  _seccion('🌧️ Precipitación — El Freno', [
                    _slider('Lluvia acum. 15 días (mm)', lluv, 0, 200, (v) => setState(() => lluv = v), optMin: 80, optMax: 120),
                    _nota('↑ P₁₅ → ↓ larvas jóvenes (lluvia las arrastra).'),
                  ]),
                  _seccion('Variables de población', [
                    _slider('Pob. inicial (ind/ha)', p0, 5, 500, (v) => setState(() => p0 = v)),
                    _slider('Capacidad de carga K', K, 500, 10000, (v) => setState(() => K = v)),
                    _slider('Días a simular', dias.toDouble(), 7, 180, (v) => setState(() => dias = v.toInt())),
                  ]),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity, height: 48,
              child: ShimmerButton(
                isSimulating: isSimulating,
                onPressed: isSimulating ? null : ejecutar,
                text: '▶  Calcular Series de Potencias',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _especieCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [kVerde.withOpacity(0.08), kVerde.withOpacity(0.03)]),
        border: Border.all(color: kVerde.withOpacity(0.25)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('🐛', style: TextStyle(fontSize: 30)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Gusano Barrenador', style: GoogleFonts.playfairDisplay(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
                Text('Diatraea saccharalis (Fabricius)', style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kVerde, fontStyle: FontStyle.italic)),
                const SizedBox(height: 4),
                Text('Plaga principal de la caña de azúcar. Las larvas perforan tallos causando "corazón muerto".',
                  style: TextStyle(fontSize: 11, color: kTextoSec, height: 1.5)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _seccion(String titulo, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        border: Border.all(color: kVerdeBorde),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(width: 14, height: 2, decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [kVerdeBrillante, kVerde]),
              borderRadius: BorderRadius.circular(1),
            )),
            const SizedBox(width: 7),
            Text(titulo, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kVerde, letterSpacing: 2.5)),
          ]),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _slider(String label, double value, double min, double max, ValueChanged<double> onChanged, {double? optMin, double? optMax}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 11, color: kTextoSec, fontWeight: FontWeight.w500)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                decoration: BoxDecoration(color: kVerdeBrillante.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                child: Text(value.toStringAsFixed(0), style: GoogleFonts.jetBrainsMono(fontSize: 11, color: kVerdeBrillante, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 3,
              activeTrackColor: kVerde,
              inactiveTrackColor: Colors.white.withOpacity(0.08),
              thumbColor: kVerdeBrillante,
              overlayColor: kVerdeBrillante.withOpacity(0.2),
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
            ),
            child: Slider(value: value, min: min, max: max, onChanged: onChanged),
          ),
          if (optMin != null && optMax != null) ...[
            const SizedBox(height: 1),
            Container(
              height: 3,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(1.5),
                gradient: LinearGradient(
                  colors: [
                    Colors.white.withOpacity(0.05),
                    Colors.white.withOpacity(0.05),
                    kVerdeBrillante.withOpacity(0.6),
                    kVerdeBrillante.withOpacity(0.6),
                    Colors.white.withOpacity(0.05),
                    Colors.white.withOpacity(0.05),
                  ],
                  stops: [
                    0.0,
                    ((optMin - min) / (max - min)).clamp(0.0, 1.0),
                    ((optMin - min) / (max - min)).clamp(0.0, 1.0) + 0.001,
                    ((optMax - min) / (max - min)).clamp(0.0, 1.0) - 0.001,
                    ((optMax - min) / (max - min)).clamp(0.0, 1.0),
                    1.0,
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }

  Widget _nota(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(text, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kTextoDim, height: 1.4)),
    );
  }

  Color _getRiesgoColor() {
    if (result == null) return Colors.grey;
    double maxPob = 0.0;
    for (var row in result!.data) {
      if (row.length > 1 && row[1] > maxPob) {
        maxPob = row[1];
      }
    }
    final targetK = result!.K == 0 ? 1.0 : result!.K;
    final maxNivel = (maxPob / targetK).clamp(0.0, 1.0);
    if (maxNivel > 0.8) return kRojo;
    if (maxNivel > 0.6) return Colors.deepOrange;
    if (maxNivel > 0.4) return kAmber;
    if (maxNivel > 0.2) return const Color(0xFF8E9A20);
    return kVerdeBrillante;
  }

  String _getRiesgoText() {
    if (result == null) return 'SIN SIMULAR';
    double maxPob = 0.0;
    for (var row in result!.data) {
      if (row.length > 1 && row[1] > maxPob) {
        maxPob = row[1];
      }
    }
    final targetK = result!.K == 0 ? 1.0 : result!.K;
    final maxNivel = (maxPob / targetK).clamp(0.0, 1.0);
    if (maxNivel > 0.8) return 'RIESGO: CRÍTICO';
    if (maxNivel > 0.6) return 'RIESGO: SEVERO';
    if (maxNivel > 0.4) return 'RIESGO: MODERADO';
    if (maxNivel > 0.2) return 'RIESGO: LEVE';
    return 'RIESGO: CONTROLADO';
  }
}

class PulsingDot extends StatefulWidget {
  final Color color;
  const PulsingDot({Key? key, required this.color}) : super(key: key);
  @override
  State<PulsingDot> createState() => _PulsingDotState();
}

class _PulsingDotState extends State<PulsingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: widget.color,
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.6 * _controller.value),
                blurRadius: 4 + 6 * _controller.value,
                spreadRadius: 2 * _controller.value,
              ),
            ],
          ),
        );
      },
    );
  }
}

class ShimmerButton extends StatefulWidget {
  final bool isSimulating;
  final VoidCallback? onPressed;
  final String text;
  const ShimmerButton({
    Key? key,
    required this.isSimulating,
    required this.onPressed,
    required this.text,
  }) : super(key: key);

  @override
  State<ShimmerButton> createState() => _ShimmerButtonState();
}

class _ShimmerButtonState extends State<ShimmerButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final double slideValue = _controller.value;
        Gradient gradient;
        if (widget.isSimulating) {
          gradient = const LinearGradient(
            colors: [kRojo, Color(0xFFFF6B6B)],
          );
        } else {
          gradient = LinearGradient(
            colors: const [
              kVerde,
              kVerdeBrillante,
              Color(0xFF8EFF9E),
              kVerdeBrillante,
              kVerde,
            ],
            stops: [
              0.0,
              (slideValue - 0.25).clamp(0.0, 1.0),
              slideValue.clamp(0.0, 1.0),
              (slideValue + 0.25).clamp(0.0, 1.0),
              1.0,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          );
        }

        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(9),
            boxShadow: [
              BoxShadow(
                color: (widget.isSimulating ? kRojo : kVerde).withOpacity(0.3),
                blurRadius: 16,
                offset: const Offset(0, 4),
              )
            ],
          ),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
            ),
            onPressed: widget.onPressed,
            child: child,
          ),
        );
      },
      child: widget.isSimulating
          ? const SimulatingText()
          : Text(
              widget.text,
              style: GoogleFonts.spaceGrotesk(
                color: const Color(0xFF0B1F10),
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
    );
  }
}

class SimulatingText extends StatefulWidget {
  const SimulatingText({Key? key}) : super(key: key);
  @override
  State<SimulatingText> createState() => _SimulatingTextState();
}

class _SimulatingTextState extends State<SimulatingText> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _dotCount = 1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _controller.addListener(() {
      final newCount = (_controller.value * 3).floor() + 1;
      if (newCount != _dotCount) {
        setState(() {
          _dotCount = newCount;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dots = '.' * _dotCount;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          width: 14,
          height: 14,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Calculando$dots',
          style: GoogleFonts.spaceGrotesk(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
