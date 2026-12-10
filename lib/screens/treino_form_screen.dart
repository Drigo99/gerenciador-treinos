import 'package:flutter/material.dart';
import '../models/exercicio.dart';
import '../models/treino.dart';
import '../services/treino_service.dart';

class TreinoFormScreen extends StatefulWidget {
  final Treino? treinoParaEditar;

  const TreinoFormScreen({super.key, this.treinoParaEditar});

  @override
  State<TreinoFormScreen> createState() => _TreinoFormScreenState();
}

class _TreinoFormScreenState extends State<TreinoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _treinoService = TreinoService();

  late TextEditingController _tituloController;
  String _grupoSelecionado = 'Peito';
  final List<String> _gruposMusculares = [
    'Peito',
    'Costas',
    'Pernas',
    'Ombros',
    'Braços',
    'Full Body',
  ];

  // Controllers para adicionar um novo exercício à lista do treino
  final _nomeExController = TextEditingController();
  final _seriesExController = TextEditingController();
  final _repsExController = TextEditingController();
  final _cargaExController = TextEditingController();

  late List<Exercicio> _exercicios;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final t = widget.treinoParaEditar;
    _tituloController = TextEditingController(text: t?.titulo ?? '');
    if (t != null && _gruposMusculares.contains(t.grupoMuscular)) {
      _grupoSelecionado = t.grupoMuscular;
    }
    _exercicios = t != null
        ? t.exercicios
            .map((e) => Exercicio(
                  id: e.id,
                  nome: e.nome,
                  series: e.series,
                  repeticoes: e.repeticoes,
                  cargaKg: e.cargaKg,
                  concluido: e.concluido,
                  historicoCargas: List.from(e.historicoCargas),
                ))
            .toList()
        : [];
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _nomeExController.dispose();
    _seriesExController.dispose();
    _repsExController.dispose();
    _cargaExController.dispose();
    super.dispose();
  }

  void _adicionarExercicioNaLista() {
    final nome = _nomeExController.text.trim();
    final series = int.tryParse(_seriesExController.text.trim());
    final reps = int.tryParse(_repsExController.text.trim());
    final carga =
        double.tryParse(_cargaExController.text.trim().replaceAll(',', '.'));

    if (nome.isEmpty ||
        series == null ||
        series <= 0 ||
        reps == null ||
        reps <= 0 ||
        carga == null ||
        carga < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Preencha nome, séries (>0), repetições (>0) e carga (>=0) válidos.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _exercicios.add(
        Exercicio(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          nome: nome,
          series: series,
          repeticoes: reps,
          cargaKg: carga,
        ),
      );
      _nomeExController.clear();
      _seriesExController.clear();
      _repsExController.clear();
      _cargaExController.clear();
    });
  }

  Future<void> _salvarTreino() async {
    if (_salvando) return;
    if (!_formKey.currentState!.validate()) return;

    if (_exercicios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adicione pelo menos um exercício ao treino.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _salvando = true);

    try {
      final isEdicao = widget.treinoParaEditar != null;
      final treino = Treino(
        id: isEdicao
            ? widget.treinoParaEditar!.id
            : DateTime.now().millisecondsSinceEpoch.toString(),
        titulo: _tituloController.text.trim(),
        grupoMuscular: _grupoSelecionado,
        dataCriacao: isEdicao
            ? widget.treinoParaEditar!.dataCriacao
            : DateTime.now(),
        exercicios: _exercicios,
      );

      if (isEdicao) {
        await _treinoService.atualizarTreino(treino);
      } else {
        await _treinoService.adicionarTreino(treino);
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isEdicao
              ? 'Treino atualizado com sucesso!'
              : 'Treino cadastrado com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao salvar treino: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdicao = widget.treinoParaEditar != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdicao ? 'Editar Treino' : 'Novo Treino'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Nome do Treino *',
                  hintText: 'Ex: Treino A - Peito e Tríceps',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe o nome do treino.';
                  }
                  if (valor.trim().length < 3) {
                    return 'O nome deve ter pelo menos 3 caracteres.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _grupoSelecionado,
                decoration: const InputDecoration(
                  labelText: 'Grupo Muscular Principal',
                  border: OutlineInputBorder(),
                ),
                items: _gruposMusculares
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (valor) {
                  if (valor != null) {
                    setState(() => _grupoSelecionado = valor);
                  }
                },
              ),
              const Divider(height: 32),
              const Text(
                'Adicionar Exercícios',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _nomeExController,
                decoration: const InputDecoration(
                  labelText: 'Nome do Exercício (ex: Supino Reto)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _seriesExController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Séries',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _repsExController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Reps',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _cargaExController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Carga (kg)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _adicionarExercicioNaLista,
                icon: const Icon(Icons.add),
                label: const Text('Incluir Exercício no Treino'),
              ),
              const SizedBox(height: 16),
              if (_exercicios.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Nenhum exercício adicionado ainda.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _exercicios.length,
                  itemBuilder: (context, index) {
                    final ex = _exercicios[index];
                    return Card(
                      child: ListTile(
                        title: Text(ex.nome),
                        subtitle: Text(
                            '${ex.series}x${ex.repeticoes} • ${ex.cargaKg.toStringAsFixed(1)} kg'),
                        trailing: IconButton(
                          icon: const Icon(Icons.remove_circle_outline,
                              color: Colors.red),
                          onPressed: () {
                            setState(() => _exercicios.removeAt(index));
                          },
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _salvando ? null : _salvarTreino,
                icon: _salvando
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.save),
                label: Text(_salvando ? 'Salvando...' : 'Salvar Treino'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}