import 'package:flutter/material.dart';

/// Pergunta de confirmação. Retorna `true` só se o usuário confirmar.
Future<bool> confirmarExclusao(
  BuildContext context, {
  required String titulo,
  required String mensagem,
}) async {
  final resposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titulo),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Excluir'),
        ),
      ],
    ),
  );
  return resposta ?? false;
}

void mostrarMensagem(BuildContext context, String texto) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(texto)));
}

void mostrarMensagemComDesfazer(
  ScaffoldMessengerState messenger, {
  required String texto,
  required Future<void> Function() aoDesfazer,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(texto),
        persist: false,
        action: SnackBarAction(
          label: 'Desfazer',
          onPressed: () async {
            try {
              await aoDesfazer();
            } catch (_) {
              messenger.showSnackBar(
                const SnackBar(
                  content: Text('Não foi possível desfazer a exclusão.'),
                ),
              );
            }
          },
        ),
      ),
    );
}
