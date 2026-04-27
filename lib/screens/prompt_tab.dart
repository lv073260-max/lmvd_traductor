import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/translate_service.dart';

class PromptTab extends StatefulWidget {
  const PromptTab({super.key});

  @override
  State<PromptTab> createState() => _PromptTabState();
}

class _PromptTabState extends State<PromptTab> {
  final _inputCtrl = TextEditingController();
  final _outputCtrl = TextEditingController();
  String _type = 'general';
  bool _loading = false;
  String _status = '';

  final _types = {
    'general': 'General',
    'imagen': 'Imagen',
    'codigo': 'Código',
    'texto': 'Redacción',
    'analisis': 'Análisis',
  };

  String _buildPrompt(String translated, String type) {
    switch (type) {
      case 'imagen':
        return '$translated, highly detailed, professional photography, 8k resolution, sharp focus, beautiful lighting, vibrant colors, masterpiece quality, trending on artstation';
      case 'codigo':
        return 'Write clean, well-commented, production-ready code to: $translated. Include error handling, follow best practices, and explain the key parts.';
      case 'texto':
        return 'Write a well-structured, engaging and professional text about: $translated. Use clear language and logical flow.';
      case 'analisis':
        return 'Provide a comprehensive analysis of: $translated. Include key insights, pros and cons, and actionable conclusions.';
      default:
        return '$translated. Please provide a detailed, clear and helpful response. Be specific and thorough.';
    }
  }

  Future<void> _generate() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _loading = true;
      _status = 'Generando...';
    });
    final translated = await TranslateService.translate(text, 'es', 'en');
    final prompt = _buildPrompt(translated, _type);
    setState(() {
      _outputCtrl.text = prompt;
      _loading = false;
      _status = '✓ Prompt generado';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Describe tu idea en español y te genero un prompt optimizado en inglés.',
            style: TextStyle(color: Colors.white60, fontSize: 13),
          ),
          const SizedBox(height: 14),
          // Tipos de prompt
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _types.entries
                .map(
                  (e) => GestureDetector(
                    onTap: () => setState(() => _type = e.key),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: _type == e.key
                            ? const Color(0xFFFF8C00)
                            : const Color(0xFF16213e),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _type == e.key
                              ? const Color(0xFFFF8C00)
                              : const Color(0xFF0f3460),
                        ),
                      ),
                      child: Text(
                        e.value,
                        style: TextStyle(
                          color: _type == e.key ? Colors.white : Colors.white60,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          _textArea(
            _inputCtrl,
            'Ej: quiero una imagen de un gato astronauta...',
            false,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _generate,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF8C00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: _loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text(
                      'Generar Prompt',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          _textArea(_outputCtrl, 'El prompt aparecerá aquí...', true),
          const SizedBox(height: 8),
          if (_outputCtrl.text.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: _outputCtrl.text));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Copiado al portapapeles'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                icon: const Icon(Icons.copy, size: 16, color: Colors.white70),
                label: const Text(
                  'Copiar',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ),
          if (_status.isNotEmpty)
            Text(
              _status,
              style: TextStyle(
                color: _status.startsWith('✓')
                    ? Colors.greenAccent
                    : Colors.white60,
                fontSize: 12,
              ),
            ),
        ],
      ),
    );
  }

  Widget _textArea(TextEditingController ctrl, String hint, bool readOnly) =>
      Container(
        decoration: BoxDecoration(
          color: const Color(0xFF16213e),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF0f3460)),
        ),
        child: TextField(
          controller: ctrl,
          readOnly: readOnly,
          maxLines: 6,
          style: const TextStyle(color: Colors.white, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white38),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.all(14),
          ),
        ),
      );
}
