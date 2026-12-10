import 'package:flutter/material.dart';
import '../models/exercicio.dart';

class ExercicioTile extends StatelessWidget {
  final Exercicio exercicio;
  final ValueChanged<bool?> onToggleConcluido;
  final VoidCallback onAtualizarCarga;

  const ExercicioTile({
    super.key,
    required this.exercicio,
    required this.onToggleConcluido,
    required this.onAtualizarCarga,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: Checkbox(
          value: exercicio.concluido,
          onChanged: onToggleConcluido,
        ),
        title: Text(
          exercicio.nome,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration:
                exercicio.concluido ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Text(
          '${exercicio.series} séries × ${exercicio.repeticoes} reps • Carga: ${exercicio.cargaKg.toStringAsFixed(1)} kg',
        ),
        trailing: IconButton(
          icon: const Icon(Icons.fitness_center),
          tooltip: 'Registrar nova carga',
          onPressed: onAtualizarCarga,
        ),
      ),
    );
  }
}