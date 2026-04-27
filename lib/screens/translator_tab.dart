import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/translate_service.dart';

class TranslatorTab extends StatefulWidget {
  const TranslatorTab({super.key});

  @override
  State<TranslatorTab> createState() => _TranslatorTabState();
}

class _TranslatorTabState extends State<TranslatorTab> {
  final _inputCtrl = TextEditingController();
  final _outputCtrl = TextEditingController();
  String _from = 'es';
  String _to = 'en';
  bool _loading = false;
  String _status = '';

  void _swap() {
    setState(() {
      final tmp = _from;
      _from = _to;
      _to = tmp;
      final t = _inputCtrl.text;
      _inputCtrl.text = _outputCtrl.text;
      _outputCtrl.text = t;
    });
  }

  Future<void> _translate() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _loading = true;
      _status = 'Traduciendo...';
    });
    final result = await TranslateService.translate(text, _from, _to);
    setState(() {
      _outputCtrl.text = result;
      _loading = false;
      _status = '✓ Traducido (${_from.toUpperCase()} → ${_to.toUpperCase()})';
    });
  }

  String _langLabel(String code) => code == 'es' ? 'Español' : 'Inglés';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Selector de idiomas
          Row(
            children: [
              _langChip(_langLabel(_from)),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _swap,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0f3460),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.swap_horiz, color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              _langChip(_langLabel(_to)),
            ],
          ),
          const SizedBox(height: 16),
          // Texto entrada
          _textArea(_inputCtrl, '${_langLabel(_from)}...', false),
          const SizedBox(height: 12),
          // Botón traducir
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _translate,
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
                      'Traducir',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          // Texto salida
          _textArea(_outputCtrl, 'La traducción aparecerá aquí...', true),
          const SizedBox(height: 8),
          // Botón copiar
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

  Widget _langChip(String label) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0f3460),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );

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
