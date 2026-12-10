import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/exercicio.dart';
import '../models/treino.dart';

class EvolucaoGraficoScreen extends StatefulWidget {
  final List<Treino> treinos;

  const EvolucaoGraficoScreen({super.key, required this.treinos});

  @override
  State<EvolucaoGraficoScreen> createState() => _EvolucaoGraficoScreenState();
}

class _EvolucaoGraficoScreenState extends State<EvolucaoGraficoScreen> {
  late List<Exercicio> _todosExercicios;
  Exercicio? _exercicioSelecionado;

  @override
  void initState() {
    super.initState();
    _todosExercicios =
        widget.treinos.expand((treino) => treino.exercicios).toList();
    if (_todosExercicios.isNotEmpty) {
      _exercicioSelecionado = _todosExercicios.first;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Evolução de Cargas'),
      ),
      body: _todosExercicios.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Cadastre um treino com exercícios para visualizar os gráficos de evolução.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Selecione o exercício:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<Exercicio>(
                    value: _exercicioSelecionado,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: _todosExercicios.map((ex) {
                      return DropdownMenuItem(
                        value: ex,
                        child: Text(ex.nome),
                      );
                    }).toList(),
                    onChanged: (novo) {
                      setState(() => _exercicioSelecionado = novo);
                    },
                  ),
                  const SizedBox(height: 24),
                  if (_exercicioSelecionado != null)
                    _buildCardGrafico(_exercicioSelecionado!),
                ],
              ),
            ),
    );
  }

  Widget _buildCardGrafico(Exercicio exercicio) {
    final historico = exercicio.historicoCargas;
    final spots = historico.asMap().entries.map((entry) {
      return FlSpot(entry.key.toDouble() + 1, entry.value.cargaKg);
    }).toList();

    final cargas = historico.map((h) => h.cargaKg).toList();
    final minCarga = cargas.reduce((a, b) => a < b ? a : b);
    final maxCarga = cargas.reduce((a, b) => a > b ? a : b);

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Histórico: ${exercicio.nome}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Carga inicial: ${historico.first.cargaKg.toStringAsFixed(1)} kg  •  Atual: ${historico.last.cargaKg.toStringAsFixed(1)} kg',
              style: TextStyle(color: Colors.grey[700]),
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 240,
              child: LineChart(
                LineChartData(
                  minY: (minCarga - 5).clamp(0, double.infinity),
                  maxY: maxCarga + 5,
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      axisNameWidget: const Text('Sessão / Registro'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) =>
                            Text('#${value.toInt()}'),
                      ),
                    ),
                    leftTitles: AxisTitles(
                      axisNameWidget: const Text('Carga (kg)'),
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        getTitlesWidget: (value, meta) =>
                            Text('${value.toInt()}'),
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Theme.of(context).colorScheme.primary,
                      barWidth: 4,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (historico.length == 1)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'Dica: Atualize a carga deste exercício durante a execução do treino para ver a linha de evolução crescer!',
                  style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                ),
              ),
          ],
        ),
      ),
    );
  }
}