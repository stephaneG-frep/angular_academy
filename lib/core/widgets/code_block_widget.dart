import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';

class CodeBlockWidget extends StatefulWidget {
  const CodeBlockWidget({
    required this.code,
    required this.language,
    this.title,
    super.key,
  });

  final String code;
  final String language;
  final String? title;

  @override
  State<CodeBlockWidget> createState() => _CodeBlockWidgetState();
}

class _CodeBlockWidgetState extends State<CodeBlockWidget> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: ColoredBox(
        color: const Color(0xFF20232A),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title ?? widget.language.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    widget.language,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  IconButton(
                    tooltip: _expanded ? 'Réduire le code' : 'Agrandir le code',
                    onPressed: () => setState(() => _expanded = !_expanded),
                    icon: Icon(
                      _expanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white70,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Copier le code',
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: widget.code));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Code copié')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, color: Colors.white70),
                  ),
                ],
              ),
            ),
            if (_expanded)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: HighlightView(
                  widget.code,
                  language: _highlightLanguage(widget.language),
                  theme: atomOneDarkTheme,
                  padding: const EdgeInsets.fromLTRB(16, 12, 24, 18),
                  textStyle: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 14,
                    height: 1.55,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _highlightLanguage(String language) {
    if (language == 'typescript') return 'typescript';
    if (language == 'javascript') return 'javascript';
    if (language == 'html') return 'xml';
    if (language == 'bash') return 'bash';
    return 'plaintext';
  }
}
