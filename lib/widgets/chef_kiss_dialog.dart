import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

/// Muestra al Chef mandando un beso de chef y se cierra solo.
/// Se usa al guardar una receta con éxito.
Future<void> showChefKissDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // se cierra solo, no con un toque
    builder: (_) => const ChefKissDialog(),
  );
}

class ChefKissDialog extends StatefulWidget {
  const ChefKissDialog({super.key});

  @override
  State<ChefKissDialog> createState() => _ChefKissDialogState();
}

class _ChefKissDialogState extends State<ChefKissDialog> {
  // Igual que en el login: archivo, controlador y view model (ChefVM)
  File? _riveFile;
  RiveWidgetController? _riveController;
  ViewModelInstance? _chef;
  Timer? _closeTimer;

  @override
  void initState() {
    super.initState();
    _loadChef();
  }

  Future<void> _loadChef() async {
    File? file;
    try {
      file = await File.asset('assets/rive/chef.riv', riveFactory: Factory.rive);
    } catch (_) {
      file = null;
    }
    if (!mounted) {
      file?.dispose();
      return;
    }
    if (file == null) {
      // Si el archivo no carga, no detenemos al usuario: cerramos de una vez
      _close();
      return;
    }

    final controller = RiveWidgetController(file);
    final chef = controller.dataBind(DataBind.auto());
    setState(() {
      _riveFile = file;
      _riveController = controller;
      _chef = chef;
    });

    // El beso de chef dura poco más de un segundo; después cerramos el diálogo
    chef.trigger('trigKiss')?.trigger();
    _closeTimer = Timer(const Duration(milliseconds: 1600), _close);
  }

  void _close() {
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 180,
              height: 180,
              child: _riveController == null
                  ? const Center(child: CircularProgressIndicator())
                  : RiveWidget(controller: _riveController!, fit: Fit.contain),
            ),
            const SizedBox(height: 8),
            Text(
              '¡Receta guardada!',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _closeTimer?.cancel();
    // Liberar los recursos nativos de Rive
    _chef?.dispose();
    _riveController?.dispose();
    _riveFile?.dispose();
    super.dispose();
  }
}
