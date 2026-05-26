import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final String text;
  const StatusChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final s = text.toLowerCase();
    Color bg = const Color(0xFFFFF8EC);
    Color fg = const Color(0xFF92540A);
    if (s.contains('approved') || s.contains('accepted') || s.contains('completed') || s.contains('enabled')) {
      bg = const Color(0xFFEAF7EF);
      fg = const Color(0xFF2D6A4F);
    } else if (s.contains('rejected') || s.contains('disabled')) {
      bg = const Color(0xFFFDECEC);
      fg = const Color(0xFFA4262C);
    }
    return Chip(
      label: Text(text.isEmpty ? '-' : text, style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
      backgroundColor: bg,
      side: BorderSide(color: fg.withOpacity(.15)),
    );
  }
}
