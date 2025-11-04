import 'package:flutter/material.dart';

class NameDialog extends StatefulWidget {
  final int score;

  const NameDialog({super.key, required this.score});

  @override
  State<NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<NameDialog> {
  late final TextEditingController _nameController;
  late final FocusNode _focusNode;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _focusNode = FocusNode();
    // Limpiar el controller cuando se crea el diálogo
    _nameController.clear();
    // Enfocar el campo después de que el diálogo se construya
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _focusNode.requestFocus();
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submitName() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor ingresa un nombre'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final navigator = Navigator.of(context);
    navigator.pop(_nameController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xfff2e8cf),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '¡NUEVO RECORD!',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: const Color(0xff184e77),
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Score: ${widget.score}',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: const Color(0xff184e77),
                  ),
            ),
            const SizedBox(height: 24),
            Text(
              'Ingresa tu nombre para el top 5:',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xff184e77),
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              focusNode: _focusNode,
              autofocus: true,
              maxLength: 20,
              textCapitalization: TextCapitalization.words,
              enabled: !_isSubmitting,
              textInputAction: TextInputAction.done,
              keyboardType: TextInputType.text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: const Color(0xff184e77),
                  ),
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xff184e77),
                    width: 2,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(
                    color: Color(0xff184e77),
                    width: 2,
                  ),
                ),
                hintText: 'Tu nombre',
                counterText: '',
              ),
              onSubmitted: (_) {
                if (!_isSubmitting) {
                  _submitName();
                }
              },
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitName,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff184e77),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'GUARDAR',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Colors.white,
                            ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

