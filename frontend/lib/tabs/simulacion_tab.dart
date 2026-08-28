import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';
import '../dashboard.dart';

class SimulacionTab extends StatelessWidget {
  final SimResult? result;
  const SimulacionTab({Key? key, this.result}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (result == null) return _vacio();
    final r = result!;
    final spots = r.data.map((d) => FlSpot(d[0], d[1])).toList();
    final maxY = (r.pMax > r.K ? r.pMax : r.K) * 1.1;

    final derivSpots = r.data.map((d) {
      final t = d[0];
      final p = d[1];
      final dpdt = (r.kEfectivo * p * (1.0 - (r.K > 0 ? (p / r.K) : 0.0))).clamp(0.0, double.infinity);
      return FlSpot(t, dpdt);
    }).toList();
    final maxDerivY = (derivSpots.fold(0.0, (m, s) => s.y > m ? s.y : m) * 1.15).clamp(1.0, double.infinity);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Factor cards
        Row(children: [
          _factorCard('🌡️ f_T — Temperatura', r.fT),
          const SizedBox(width: 8),
          _factorCard('💧 f_H — Humedad', r.fH),
          const SizedBox(width: 8),
          _factorCard('🌧️ f_P — Prec. 15d', r.fP, invertido: true),
        ]),
        const SizedBox(height: 12),
        // Metric cards
        Row(children: [
          _metrica('k efectivo', r.kEfectivo.toStringAsFixed(4), ''),
          const SizedBox(width: 10),
          _metrica('Pob. final', r.pFinal.round().toString(), r.porcK > 80 ? 'peligro' : r.porcK > 50 ? 'alerta' : ''),
          const SizedBox(width: 10),
          _metrica('% Cap. carga', '${r.porcK.toStringAsFixed(1)}%', r.porcK > 80 ? 'peligro' : r.porcK > 50 ? 'alerta' : ''),
          const SizedBox(width: 10),
          _metrica('Día crítico (50%K)', r.diaCritico != null ? 'día ${r.diaCritico}' : 'No alcanza',
            r.diaCritico != null ? 'alerta' : ''),
        ]),
        const SizedBox(height: 16),
        // Chart 1: Population
        _chartBox(
          'P(t) — Dinámica Poblacional [Integrador RK45]  |  T=${r.temp.toStringAsFixed(0)}°C · H=${r.hum.toStringAsFixed(0)}% · P₁₅=${r.lluv.toStringAsFixed(0)}mm',
          SizedBox(
            height: 260,
            child: LineChart(LineChartData(
              minY: 0, maxY: maxY,
              lineBarsData: [
                LineChartBarData(spots: spots, isCurved: true, color: kVerde, barWidth: 2.5,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(show: true, color: kVerde.withOpacity(0.08))),
                LineChartBarData(
                  spots: [FlSpot(0, r.K), FlSpot(r.dias.toDouble(), r.K)],
                  isCurved: false, color: kRojo.withOpacity(0.5), barWidth: 1.5,
                  dashArray: [6, 3], dotData: const FlDotData(show: false)),
              ],
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
                  getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: GoogleFonts.jetBrainsMono(fontSize: 10, color: kTextoSec)))),
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 50,
                  getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: GoogleFonts.jetBrainsMono(fontSize: 10, color: kTextoSec)))),
              ),
              gridData: FlGridData(show: true,
                getDrawingHorizontalLine: (_) => FlLine(color: kVerde.withOpacity(0.07), strokeWidth: 1),
                getDrawingVerticalLine: (_) => FlLine(color: kVerde.withOpacity(0.07), strokeWidth: 1)),
              borderData: FlBorderData(show: false),
            )),
          ),
        ),
        const SizedBox(height: 12),
        // Chart 2: Instantaneous rate dP/dt
        _chartBox(
          'TASA INSTANTÁNEA DE CRECIMIENTO: dP/dt = k·P·(1 − P/K) [Individuos/día]',
          SizedBox(
            height: 150,
            child: LineChart(LineChartData(
              minY: 0, maxY: maxDerivY,
              lineBarsData: [
                LineChartBarData(
                  spots: derivSpots,
                  isCurved: true,
                  color: kAmber,
                  barWidth: 2.0,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(show: true, color: kAmber.withOpacity(0.08)),
                ),
              ],
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 26,
                  getTitlesWidget: (v, _) => Text(v.toInt().toString(), style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kTextoSec)))),
                leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 50,
                  getTitlesWidget: (v, _) => Text(v.toStringAsFixed(1), style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kTextoSec)))),
              ),
              gridData: FlGridData(show: true,
                getDrawingHorizontalLine: (_) => FlLine(color: kVerde.withOpacity(0.05)),
                getDrawingVerticalLine: (_) => FlLine(color: kVerde.withOpacity(0.05))),
              borderData: FlBorderData(show: false),
            )),
          ),
        ),
      ]),
    );
  }

  Widget _factorCard(String label, double val, {bool invertido = false}) {
    Color c;
    if (invertido) {
      c = val < 0.6 ? kAzul : val < 0.8 ? kAmber : kVerdeBrillante;
    } else {
      c = val > 0.7 ? kVerdeBrillante : val > 0.4 ? kAmber : kRojo;
    }
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kVerdePanel, border: Border.all(color: kVerdeBorde),
          borderRadius: BorderRadius.circular(9)),
        child: Column(children: [
          Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 8, color: kTextoDim, letterSpacing: 1.5), textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text('${(val * 100).toStringAsFixed(1)}%', style: GoogleFonts.jetBrainsMono(fontSize: 16, fontWeight: FontWeight.w700, color: c)),
          const SizedBox(height: 5),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(value: val, backgroundColor: Colors.white.withOpacity(0.07), color: c, minHeight: 3),
          ),
        ]),
      ),
    );
  }

  Widget _metrica(String label, String value, String tipo) {
    Color c = tipo == 'peligro' ? kRojo : tipo == 'alerta' ? kAmber : kVerdeBrillante;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: kVerdePanel, border: Border.all(color: kVerdeBorde),
          borderRadius: BorderRadius.circular(10)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 8, color: kTextoDim, letterSpacing: 1.5)),
          const SizedBox(height: 6),
          Text(value, style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: c)),
        ]),
      ),
    );
  }

  Widget _chartBox(String titulo, Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kVerdePanel, border: Border.all(color: kVerdeBorde),
        borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(titulo, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kTextoSec, letterSpacing: 2)),
        const SizedBox(height: 14),
        child,
      ]),
    );
  }

  Widget _vacio() {
    return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('🌿', style: TextStyle(fontSize: 50)),
      const SizedBox(height: 16),
      Text('Configura las variables climáticas y ejecuta la simulación',
        style: TextStyle(color: kTextoDim, fontSize: 13), textAlign: TextAlign.center),
    ]));
  }
}
