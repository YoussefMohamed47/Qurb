import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qurb/core/format/arabic_format.dart';

/// Asks for the number of a page, and gives it back when it exists.
class GoToPageDialog extends StatefulWidget {
  const GoToPageDialog({required this.pageCount, super.key});

  final int pageCount;

  @override
  State<GoToPageDialog> createState() => _GoToPageDialogState();
}

class _GoToPageDialogState extends State<GoToPageDialog> {
  final _controller = TextEditingController();
  bool _isWrong = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// The page that [text] names, or null. Only digits count, so no sign and no decimal point.
  int? _pageOf(String text) {
    if (!RegExp(r'^[0-9٠-٩]+$').hasMatch(text)) return null;
    final page = parseNumber(text);
    return page != null && page >= 1 && page <= widget.pageCount ? page : null;
  }

  /// Keeps the old text when the new one is not a page, so a wrong number is never typed.
  TextEditingValue _keepPage(TextEditingValue old, TextEditingValue next) =>
      next.text.isEmpty || _pageOf(next.text) != null ? next : old;

  void _submit() {
    final page = _pageOf(_controller.text);
    if (page != null) {
      Navigator.pop(context, page);
    } else {
      setState(() => _isWrong = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final range = 'من ١ لـ ${arabicDigits(widget.pageCount)}';
    return AlertDialog(
      title: const Text('روح لصفحة'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [TextInputFormatter.withFunction(_keepPage)],
        decoration: InputDecoration(
          hintText: range,
          errorText: _isWrong ? 'اكتب رقم $range' : null,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(onPressed: _submit, child: const Text('افتح')),
      ],
    );
  }
}
