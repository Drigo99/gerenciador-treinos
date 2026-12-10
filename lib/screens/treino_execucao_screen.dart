import 'package:flutter/material.dart';
import '../models/exercicio.dart';
import '../models/treino.dart';
import '../services/treino_service.dart';
import '../widgets/exercicio_tile.dart';
import 'treino_form_screen.dart';

class TreinoExecucaoScreen extends StatefulWidget {
  final Treino treino;

  const TreinoExecucaoScreen({super.key, required this.treino});

  @override
  State<TreinoExecucaoScreen> createState() => _TreinoExecucaoScreenState();
}

class _TreinoExecucaoScreenState extends State<TreinoExecucaoScreen> {
  final _treinoService = TreinoService();
  late Treino _treinoAtual;
  bool _houveAlteracao = false;

  @override
  void initState() {
    super.initState();
    _treinoAtual = widget.treino;
  }

  Future<void> _persistirAlteracoes() async {
    await _treinoService.atualizarTreino(_treinoAtual);
    _houveAlteracao = true;
  }

  Future<void> _abrirDialogNovaCarga(Exercicio exercicio) async {
    final controller =
        TextEditingController(text: exercicio.cargaKg.toStringAsFixed(1));

    final novaCarga = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Nova carga: ${exercicio.nome}'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Carga atual (kg)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final valor =
                  double.tryParse(controller.text.trim().replaceAll(',', '.'));
              if (valor != null && valor >= 0) {
                Navigator.pop(context, valor);
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );

    if (novaCarga != null) {
      setState(() {
        exercicio.registrarNovaCarga(novaCarga);
      });
      await _persistirAlteracoes();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Carga de ${exercicio.nome} atualizada para ${novaCarga.toStringAsFixed(1)} kg!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _reiniciarCheckboxes() async {
    setState(() {
      for (final ex in _treinoAtual.exercicios) {
        ex.concluido = false;
      }
    });
    await _persistirAlteracoes();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Treino reiniciado para nova sessão!')),
    );
  }

  Future<void> _irParaEdicao() async {
    final editado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TreinoFormScreen(treinoParaEditar: _treinoAtual),
      ),
    );

    if (editado == true) {
      final listaAtualizada = await _treinoService.listarTreinos();
      final encontrado = listaAtualizada.firstWhere(
        (t) => t.id == _treinoAtual.id,
        orElse: () => _treinoAtual,
      );
      setState(() {
        _treinoAtual = encontrado;
        _houveAlteracao = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          Navigator.pop(context, _houveAlteracao);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_treinoAtual.titulo),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              tooltip: 'Reiniciar marcações',
              onPressed: _reiniciarCheckboxes,
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Editar treino',
              onPressed: _irParaEdicao,
            ),
          ],
        ),
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Grupo: ${_treinoAtual.grupoMuscular}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Progresso: ${_treinoAtual.exerciciosConcluidos}/${_treinoAtual.exercicios.length}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: _treinoAtual.exercicios.length,
                itemBuilder: (context, index) {
                  final ex = _treinoAtual.exercicios[index];
                  return ExercicioTile(
                    exercicio: ex,
                    onToggleConcluido: (valor) async {
                      setState(() => ex.concluido = valor ?? false);
                      await _persistirAlteracoes();
                    },
                    onAtualizarCarga: () => _abrirDialogNovaCarga(ex),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}