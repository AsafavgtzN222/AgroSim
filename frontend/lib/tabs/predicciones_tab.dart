import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../api_service.dart';
import '../dashboard.dart';

class PrediccionesTab extends StatelessWidget {
  final SimResult? result;
  const PrediccionesTab({Key? key, this.result}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (result == null) {
      return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Text('📊', style: TextStyle(fontSize: 50)),
        const SizedBox(height: 16),
        Text('Las predicciones aparecerán después de ejecutar la simulación',
          style: TextStyle(color: kTextoDim, fontSize: 13), textAlign: TextAlign.center),
      ]));
    }

    final r = result!;
    final alertas = <_Alerta>[];
    final cond = 'T=${r.temp.toStringAsFixed(0)}°C · H=${r.hum.toStringAsFixed(0)}% · P₁₅=${r.lluv.toStringAsFixed(0)}mm';

    if (r.diaCritico != null) {
      alertas.add(_Alerta('critica', '🚨', 'La plaga alcanzará el 50% de K en el día ${r.diaCritico}. Condición: $cond'));
    }
    if (r.fT > 0.85) {
      alertas.add(_Alerta('advertencia', '🌡️', 'Temperatura (${r.temp.toStringAsFixed(0)}°C) en rango óptimo. f_T = ${(r.fT*100).toStringAsFixed(1)}% — motor al máximo.'));
    } else if (r.fT < 0.4) {
      alertas.add(_Alerta('info', '🌡️', 'Temperatura alejada del óptimo. f_T = ${(r.fT*100).toStringAsFixed(1)}% — ciclo inhibido.'));
    }
    if (r.fH > 0.8) {
      alertas.add(_Alerta('advertencia', '💧', 'Humedad (${r.hum.toStringAsFixed(0)}%) cercana al óptimo. f_H = ${(r.fH*100).toStringAsFixed(1)}%.'));
    } else if (r.fH < 0.4) {
      alertas.add(_Alerta('info', '💧', 'Humedad baja. f_H = ${(r.fH*100).toStringAsFixed(1)}% — aire seco deshidrata huevos.'));
    }
    if (r.lluv > 80) {
      alertas.add(_Alerta('info', '🌧️', 'Precipitación alta (${r.lluv.toStringAsFixed(0)} mm). f_P = ${(r.fP*100).toStringAsFixed(1)}% — lluvias limpian larvas.'));
    } else if (r.lluv < 15) {
      alertas.add(_Alerta('advertencia', '🌧️', 'Precipitación baja (${r.lluv.toStringAsFixed(0)} mm). f_P = ${(r.fP*100).toStringAsFixed(1)}% — sin filtro natural.'));
    }
    if (r.porcK < 20) {
      alertas.add(_Alerta('info', '✅', 'Infestación baja (${r.porcK.toStringAsFixed(1)}% de K). Monitoreo preventivo.'));
    }
    if (r.porcK > 80) {
      alertas.add(_Alerta('critica', '☠️', 'Infestación crítica — ${r.porcK.toStringAsFixed(1)}% de K. Pérdida severa esperada.'));
    }
    alertas.add(_Alerta('info', '∑', 'Coefs: C₀=${r.coefs["C0"]!.toStringAsFixed(1)}, C₁=${r.coefs["C1"]!.toStringAsFixed(3)}, C₂=${r.coefs["C2"]!.toStringAsFixed(5)}, C₃=${r.coefs["C3"]!.toStringAsFixed(7)}, C₄=${r.coefs["C4"]!.toStringAsFixed(9)}'));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('ANÁLISIS PREDICTIVO — D. SACCHARALIS', style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kVerde, letterSpacing: 2.5)),
        const SizedBox(height: 12),
        ...alertas.map((a) => _alertaWidget(a)),
      ]),
    );
  }

  Widget _alertaWidget(_Alerta a) {
    Color border, bg;
    if (a.tipo == 'critica') { border = kRojo.withOpacity(0.4); bg = kRojo.withOpacity(0.05); }
    else if (a.tipo == 'advertencia') { border = kAmber.withOpacity(0.4); bg = kAmber.withOpacity(0.05); }
    else { border = kAzul.withOpacity(0.3); bg = kAzul.withOpacity(0.04); }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(9),
        border: Border(left: BorderSide(color: border, width: 3), top: BorderSide(color: border), right: BorderSide(color: border), bottom: BorderSide(color: border)),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(a.ico, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 10),
        Expanded(child: Text(a.texto, style: const TextStyle(fontSize: 12, height: 1.55))),
      ]),
    );
  }
}

class _Alerta {
  final String tipo, ico, texto;
  _Alerta(this.tipo, this.ico, this.texto);
}
