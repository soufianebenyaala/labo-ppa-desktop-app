import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Whole-number setting with its own "Enregistrer" button.
class NumberSettingField extends StatefulWidget {
  const NumberSettingField({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onSave,
    this.suffix = 'jours',
    super.key,
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final String suffix;
  final Future<bool> Function(int value) onSave;

  @override
  State<NumberSettingField> createState() => _NumberSettingFieldState();
}

class _NumberSettingFieldState extends State<NumberSettingField> {
  late final TextEditingController _controller = TextEditingController(
    text: '${widget.value}',
  );
  String? _error;

  @override
  void didUpdateWidget(NumberSettingField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _controller.text = '${widget.value}';
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = int.tryParse(_controller.text.trim());
    if (value == null || value < widget.min || value > widget.max) {
      setState(
        () => _error = 'Entre ${widget.min} et ${widget.max} ${widget.suffix}.',
      );
      return;
    }
    setState(() => _error = null);
    await widget.onSave(value);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 260,
          child: TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: widget.label,
              suffixText: widget.suffix,
              errorText: _error,
            ),
            onSubmitted: (_) => _save(),
          ),
        ),
        const SizedBox(width: 12),
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: OutlinedButton(
            onPressed: _save,
            child: const Text('Enregistrer'),
          ),
        ),
      ],
    );
  }
}
