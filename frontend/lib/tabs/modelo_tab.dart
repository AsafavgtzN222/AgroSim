import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../dashboard.dart';

class ModeloTab extends StatelessWidget {
  const ModeloTab({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _ecuacionBox(),
        const SizedBox(height: 16),
        _explicacionBox(),
        const SizedBox(height: 16),
        Wrap(spacing: 6, runSpacing: 6, children: [
          _chip('Series de Potencias'), _chip('Temperatura T'), _chip('Humedad H'),
          _chip('Precipitación P₁₅'), _chip('D. saccharalis'), _chip('Caña de azúcar'), _chip('Tamaulipas'),
        ]),
      ]),
    );
  }

  Widget _ecuacionBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        border: Border.all(color: kVerdeBorde),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('★ MODELO — Series de Potencias con Variables Climáticas · UAMMante 2026',
          style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kVerde, letterSpacing: 2)),
        const SizedBox(height: 10),
        Text('P(t) = C₀ + C₁·t + C₂·t² + C₃·t³ + C₄·t⁴ + ···',
          style: GoogleFonts.jetBrainsMono(fontSize: 15, fontWeight: FontWeight.bold, color: kVerdeBrillante)),
        const SizedBox(height: 12),
        _comentario('Los coeficientes se derivan de la EDO logística climática:'),
        _comentario('  dP/dt = k(T, H, P₁₅) · P · (1 − P/K)'),
        const SizedBox(height: 8),
        _comentario('Donde la tasa efectiva k integra los tres factores:'),
        _comentario('  k(T, H, P₁₅) = k₀ · f_T(T) · f_H(H) · f_P(P₁₅)'),
        const SizedBox(height: 8),
        _comentario('▸ f_T(T) = exp(−α·(T − T*)²)  →  Temperatura (motor)'),
        _comentario('    T* = 26°C, α = 0.005'),
        _comentario('▸ f_H(H) = exp(−β·(H − H*)²)  →  Humedad (escudo)'),
        _comentario('    H* = 75%, β = 0.0008'),
        _comentario('▸ f_P(P₁₅) = 1 / (1 + γ·P₁₅)  →  Precipitación 15 días (freno)'),
        _comentario('    γ = 0.012'),
        const SizedBox(height: 8),
        _comentario('Coeficientes de la serie (derivadas sucesivas en t=0):'),
        _comentario('  C₀ = P₀'),
        _comentario('  C₁ = k·P₀·(1 − P₀/K)'),
        _comentario('  C₂ = k·C₁·(1 − 2P₀/K) − k·C₁·P₀/K'),
        _comentario('  C₃ = [k·C₂·(1−2P₀/K) − 2k·C₁²/K] / 3'),
        _comentario('  C₄ = [k·C₃·(1−2P₀/K) − 6k·C₁·C₂/K] / 12'),
        const SizedBox(height: 12),
        Text('Ávila Gutiérrez Asaf · Castillo Díaz Rubí Alejandra · Ontiveros Rodríguez Karla · Sánchez Sandoval Deyanira\nGrupo: 4°E · Asesora: Karen Alejandra Serna Tello · UAM Mante, Tamaulipas',
          style: GoogleFonts.jetBrainsMono(fontSize: 10, color: kTextoDim, height: 1.5)),
      ]),
    );
  }

  Widget _explicacionBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        border: Border.all(color: kVerdeBorde),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('¿Por qué Precipitación acumulada 15 días (P₁₅)?',
          style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        _comentario('Ese es el tiempo que tarda la larva joven en perforar el tallo y quedar protegida de la lluvia en el interior. La lluvia actúa como freno de mortalidad externa: mata larvas antes de que puedan esconderse.'),
        const SizedBox(height: 10),
        Text('Interpretación del factor f_P',
          style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 4),
        _comentario('P₁₅ = 0 mm → f_P = 1.0 (sin freno)  ·  P₁₅ = 80 mm → f_P ≈ 0.51\nP₁₅ = 150 mm → f_P ≈ 0.36 (lluvia muy fuerte, alta mortalidad larvaria)'),
      ]),
    );
  }

  Widget _comentario(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Text(text, style: GoogleFonts.jetBrainsMono(fontSize: 11, color: kTextoSec, height: 1.8)),
    );
  }

  Widget _chip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: kVerde.withOpacity(0.1), border: Border.all(color: kVerde.withOpacity(0.2)),
        borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: kVerde, letterSpacing: 0.5)),
    );
  }
}
