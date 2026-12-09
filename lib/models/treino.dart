import 'exercicio.dart';

class Treino {
  final String id;
  final String titulo;
  final String grupoMuscular; // Ex: Peito, Costas, Pernas, Ombros, Full Body
  final DateTime dataCriacao;
  final List<Exercicio> exercicios;

  Treino({
    required this.id,
    required this.titulo,
    required this.grupoMuscular,
    required this.dataCriacao,
    required this.exercicios,
  });

  // Método utilitário para exibir o progresso na interface (ex: "2/5 concluídos")
  int get exerciciosConcluidos =>
      exercicios.where((ex) => ex.concluido).length;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'grupoMuscular': grupoMuscular,
      'dataCriacao': dataCriacao.toIso8601String(),
      'exercicios': exercicios.map((e) => e.toMap()).toList(),
    };
  }

  factory Treino.fromMap(Map<String, dynamic> map) {
    return Treino(
      id: map['id'] ?? '',
      titulo: map['titulo'] ?? '',
      grupoMuscular: map['grupoMuscular'] ?? 'Geral',
      dataCriacao: DateTime.tryParse(map['dataCriacao'] ?? '') ?? DateTime.now(),
      exercicios: (map['exercicios'] as List<dynamic>?)
              ?.map((item) => Exercicio.fromMap(item as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}