import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pp_11_01/src/database/app_database.dart';
import 'package:printing/printing.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String _report = '';
  bool _loading = false;

  Future<void> _loadReport() async {
    setState(() => _loading = true);
    _report = await AppDatabase.instance.buildReportText();
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _printReport() async {
    if (_report.isEmpty) {
      await _loadReport();
    }
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        build: (context) => [pw.Text(_report, style: const pw.TextStyle(fontSize: 12))],
      ),
    );
    await Printing.layoutPdf(onLayout: (format) async => doc.save());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            children: [
              FilledButton.icon(
                onPressed: _loading ? null : _loadReport,
                icon: const Icon(Icons.description),
                label: const Text('Сформировать отчет'),
              ),
              FilledButton.icon(
                onPressed: _loading ? null : _printReport,
                icon: const Icon(Icons.print),
                label: const Text('Печать'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_loading) const LinearProgressIndicator(),
          Expanded(
            child: SingleChildScrollView(
              child: SelectableText(_report.isEmpty ? 'Нажмите "Сформировать отчет".' : _report),
            ),
          ),
        ],
      ),
    );
  }
}
