import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';
import '../dashboard.dart';

class DatosTab extends StatelessWidget {
  final SimResult? result;
  const DatosTab({Key? key, this.result}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (result == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('📋', style: TextStyle(fontSize: 50)),
        const SizedBox(height: 16),
        Text('La tabla aparecerá después de ejecutar la simulación',
          style: TextStyle(color: kTextoDim, fontSize: 13), textAlign: TextAlign.center),
      ]));
    }
    final r = result!;
    final paso = (r.data.length / 20).ceil().clamp(1, r.data.length);
    final filas = <List<double>>[];
    for (int i = 0; i < r.data.length; i++) {
      if (i % paso == 0 || i == r.data.length - 1) filas.add(r.data[i]);
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.03), borderRadius: BorderRadius.circular(7),
            border: Border.all(color: kVerdeBorde)),
          child: Text(
            'k = ${r.kEfectivo.toStringAsFixed(6)}  ·  f_T = ${(r.fT*100).toStringAsFixed(1)}%  ·  f_H = ${(r.fH*100).toStringAsFixed(1)}%  ·  f_P = ${(r.fP*100).toStringAsFixed(1)}%',
            style: GoogleFonts.jetBrainsMono(fontSize: 10, color: kTextoSec)),
        ),
        const SizedBox(height: 12),
        Table(
          border: TableBorder(horizontalInside: BorderSide(color: kVerde.withOpacity(0.07))),
          columnWidths: const {0: FlexColumnWidth(1), 1: FlexColumnWidth(2), 2: FlexColumnWidth(1.2), 3: FlexColumnWidth(2), 4: FlexColumnWidth(1.2)},
          children: [
            TableRow(
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.02)),
              children: ['Día', 'Larvas/ha', '% K', 'Nivel', 'ΔP/Δt'].map((h) =>
                Padding(padding: const EdgeInsets.all(8),
                  child: Text(h, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kTextoSec, letterSpacing: 1.5)))).toList(),
            ),
            for (int i = 0; i < filas.length; i++)
              _fila(filas[i], i > 0 ? filas[i-1][1] : filas[i][1], r.K),
          ],
        ),
      ]),
    );
  }

  TableRow _fila(List<double> row, double prev, double K) {
    final pct = row[1] / K * 100;
    final dp = row[1] - prev;
    Color nivelColor = pct > 80 ? kRojo : pct > 40 ? kAmber : kVerde;
    return TableRow(children: [
      Padding(padding: const EdgeInsets.all(7), child: Text(row[0].toInt().toString(), style: GoogleFonts.jetBrainsMono(fontSize: 11))),
      Padding(padding: const EdgeInsets.all(7), child: Text(row[1].round().toString(), style: GoogleFonts.jetBrainsMono(fontSize: 11))),
      Padding(padding: const EdgeInsets.all(7), child: Text('${pct.toStringAsFixed(1)}%', style: GoogleFonts.jetBrainsMono(fontSize: 11))),
      Padding(padding: const EdgeInsets.all(7), child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: LinearProgressIndicator(value: (pct / 100).clamp(0, 1), backgroundColor: Colors.white.withOpacity(0.08), color: nivelColor, minHeight: 4))),
      Padding(padding: const EdgeInsets.all(7), child: Text(
        '${dp >= 0 ? "+" : ""}${dp.toStringAsFixed(1)}',
        style: GoogleFonts.jetBrainsMono(fontSize: 11, color: dp >= 0 ? kVerde : kRojo))),
    ]);
  }
}
