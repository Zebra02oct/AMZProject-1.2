import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/debug_service.dart';

class DebugPage extends StatefulWidget {
  const DebugPage({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<DebugPage> createState() => _DebugPageState();
}

class _DebugPageState extends State<DebugPage> {
  late DebugService _debugService;
  DebugInfo? _debugInfo;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _debugService = DebugService(apiService: widget.apiService);
    _runDiagnostics();
  }

  Future<void> _runDiagnostics() async {
    setState(() => _isLoading = true);
    try {
      final DebugInfo info = await _debugService.checkConnectivity();
      setState(() => _debugInfo = info);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Debug - Koneksi & Database'),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  if (_debugInfo != null) ...<Widget>[
                    // Status Card
                    Card(
                      color: _debugInfo!.apiReachable
                          ? (_debugInfo!.apiError?.contains('Unauthorized') == true
                              ? Colors.orange.shade50
                              : Colors.green.shade50)
                          : Colors.red.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  _debugInfo!.apiReachable
                                      ? (_debugInfo!.apiError?.contains('Unauthorized') == true
                                          ? Icons.lock
                                          : Icons.check_circle)
                                      : Icons.cancel_rounded,
                                  color: _debugInfo!.apiReachable
                                      ? (_debugInfo!.apiError?.contains('Unauthorized') == true
                                          ? Colors.orange
                                          : Colors.green)
                                      : Colors.red,
                                  size: 32,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        _debugInfo!.apiReachable
                                            ? (_debugInfo!.apiError?.contains('Unauthorized') == true
                                                ? 'API Terjangkau (Perlu Login) 🔒'
                                                : 'API Terhubung ✓')
                                            : 'API Tidak Terjangkau ✗',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: _debugInfo!.apiReachable
                                              ? (_debugInfo!.apiError?.contains('Unauthorized') == true
                                                  ? Colors.orange
                                                  : Colors.green)
                                              : Colors.red,
                                        ),
                                      ),
                                      if (_debugInfo!.apiResponseTime !=
                                          null)
                                        Text(
                                          'Response: ${_debugInfo!.apiResponseTime!.inMilliseconds}ms',
                                          style:
                                              const TextStyle(fontSize: 12),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // API Configuration
                    _buildSection(
                      title: '🌐 API Configuration',
                      children: <Widget>[
                        _buildInfoRow(
                          'Base URL',
                          _debugInfo!.apiBaseUrl,
                        ),
                        _buildInfoRow(
                          'Status',
                          _debugInfo!.apiReachable
                              ? 'Connected ✓'
                              : 'Failed ✗',
                          valueColor: _debugInfo!.apiReachable
                              ? Colors.green
                              : Colors.red,
                        ),
                        if (_debugInfo!.apiError != null)
                          _buildInfoRow(
                            'Error',
                            _debugInfo!.apiError!,
                            valueColor: Colors.red,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Database Status
                    _buildSection(
                      title: '🗄️ Database Status',
                      children: <Widget>[
                        _buildInfoRow(
                          'Status',
                          _debugInfo!.databaseStatus ?? 'Unknown',
                          valueColor: (_debugInfo!.databaseStatus ?? '')
                                  .contains('Connected')
                              ? Colors.green
                              : Colors.orange,
                        ),
                        if (_debugInfo!.databaseError != null)
                          _buildInfoRow(
                            'Error',
                            _debugInfo!.databaseError!,
                            valueColor: Colors.red,
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Timestamp
                    _buildSection(
                      title: '⏰ Check Time',
                      children: <Widget>[
                        _buildInfoRow(
                          'Last Check',
                          _debugInfo!.checkTime.toString(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Raw Response (jika ada)
                    if (_debugInfo!.apiResponse != null)
                      _buildSection(
                        title: '📋 API Response',
                        children: <Widget>[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: SelectableText(
                              _formatJson(
                                _debugInfo!.apiResponse!,
                              ),
                              style: const TextStyle(
                                fontSize: 12,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _runDiagnostics,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh Diagnostics'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: TextStyle(
                fontFamily: 'monospace',
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatJson(Map<String, dynamic> json) {
    StringBuffer buffer = StringBuffer();
    _formatJsonHelper(json, buffer, 0);
    return buffer.toString();
  }

  void _formatJsonHelper(dynamic obj, StringBuffer buffer, int indent) {
    String indentStr = '  ' * indent;
    String nextIndentStr = '  ' * (indent + 1);

    if (obj is Map<String, dynamic>) {
      buffer.write('{\n');
      int index = 0;
      obj.forEach((key, value) {
        buffer.write('$nextIndentStr"$key": ');
        _formatJsonHelper(value, buffer, indent + 1);
        if (index < obj.length - 1) buffer.write(',');
        buffer.write('\n');
        index++;
      });
      buffer.write('$indentStr}');
    } else if (obj is List) {
      buffer.write('[\n');
      for (int i = 0; i < obj.length; i++) {
        buffer.write(nextIndentStr);
        _formatJsonHelper(obj[i], buffer, indent + 1);
        if (i < obj.length - 1) buffer.write(',');
        buffer.write('\n');
      }
      buffer.write('$indentStr]');
    } else if (obj is String) {
      buffer.write('"$obj"');
    } else {
      buffer.write(obj.toString());
    }
  }
}



