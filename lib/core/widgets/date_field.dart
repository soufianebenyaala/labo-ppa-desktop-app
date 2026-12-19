import 'package:material_ui/material_ui.dart';

import '../utils/date_formatting.dart';
import '../utils/local_date.dart';

/// Read-only field showing a date (`dd/MM/yyyy`) that opens a date picker.
class DateField extends StatelessWidget {
  const DateField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
    super.key,
  });

  final String label;
  final LocalDate value;
  final ValueChanged<LocalDate> onChanged;
  final String? errorText;

  Future<void> _pick(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: value.toLocalMidnight(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: label,
    );
    if (picked != null) {
      onChanged(LocalDate.fromDateTime(picked));
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _pick(context),
      borderRadius: BorderRadius.circular(6),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
        ),
        child: Text(formatLocalDate(value)),
      ),
    );
  }
}
