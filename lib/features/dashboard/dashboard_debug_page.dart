import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/api_service.dart';
import 'dashboard_controller.dart';
import 'dashboard_service.dart';

class DashboardDebugPage extends StatefulWidget {
  const DashboardDebugPage({super.key, required this.apiService});

  final ApiService apiService;

  @override
  State<DashboardDebugPage> createState() => _DashboardDebugPageState();
}

class _DashboardDebugPageState extends State<DashboardDebugPage> {
  late DashboardService _dashboardService;
  String _debugLog = '';
  bool _isLoading = false;
  bool _hasToken = false;

  @override
  void initState() {
    super.initState();
    _dashboardService = DashboardService(apiService: widget.apiService);
    _checkToken();
    _runDashboardDiagnostics();
  }

  Future<void> _checkToken() async {
    final bool hasToken = await widget.apiService.checkToken();
    setState(() => _hasToken = hasToken);
  }

  Future<void> _runDashboardDiagnostics() async {
    setState(() {
      _isLoading = true;
      _debugLog = '';
    });

    try {
      _addLog('🔍 Memulai diagnostik dashboard...\n');

      // 1. Check API Service
      _addLog('📱 API Service Configuration:');
      _addLog('   - Base URL: ${widget.apiService.baseUrl}');
      _addLog('   - Platform: ${widget.apiService.platform}\n');

      // 2. Try to fetch user data
      _addLog('🌐 Testing User Data Endpoint (/api/me)...');
      try {
        final UserData userData = await _dashboardService.fetchUserData();
        _addLog('✅ User Data Received:');
        _addLog('   - ID: ${userData.id}');
        _addLog('   - Name: ${userData.name}');
        _addLog('   - NIS: ${userData.nis}');
        _addLog('   - Kelas: ${userData.kelas}\n');
      } catch (e) {
        _addLog('❌ User Data Error: $e\n');
      }

      // 3. Try to fetch today status
      _addLog('🌐 Testing Today Status Endpoint (/api/siswa/presensi/today)...');
      try {
        final AttendanceStatus status = await _dashboardService.fetchTodayStatus();
        _addLog('✅ Today Status Received:');
        _addLog('   - Status: ${status.status}');
        _addLog('   - Date: ${status.date}');
        _addLog('   - Label: ${status.getStatusLabel()}\n');
      } catch (e) {
        _addLog('❌ Today Status Error: $e\n');
      }

      // 4. Try to fetch recent history
      _addLog('🌐 Testing History Endpoint (/api/siswa/presensi/history)...');
      try {
        final List<AttendanceHistory> history =
            await _dashboardService.fetchRecentHistory();
        _addLog('✅ History Received:');
        _addLog('   - Total Records: ${history.length}');
        if (history.isNotEmpty) {
          for (int i = 0; i < history.length && i < 3; i++) {
            _addLog('   - Record ${i + 1}: ${history[i].date} - ${history[i].status}');
          }
        }
        _addLog('');
      } catch (e) {
        _addLog('❌ History Error: $e\n');
      }

      _addLog('✅ Diagnostik selesai!\n');
    } catch (e) {
      _addLog('🔴 Unexpected Error: $e\n');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _addLog(String message) {
    setState(() {
      _debugLog += '$message\n';
    });
  }

  Future<void> _testSingleEndpoint(String endpoint) async {
    setState(() => _isLoading = true);

    _debugLog = '';
    _addLog('🧪 Testing: $endpoint\n');

    try {
      switch (endpoint) {
        case '/api/me':
          _addLog('🌐 Calling GET /api/me...');
          final UserData userData = await _dashboardService.fetchUserData();
          _addLog('✅ Response:');
          _addLog('   - ID: ${userData.id}');
          _addLog('   - Name: ${userData.name}');
          _addLog('   - NIS: ${userData.nis}');
          _addLog('   - Kelas: ${userData.kelas}');
          break;

        case '/api/siswa/presensi/today':
          _addLog('🌐 Calling GET /api/siswa/presensi/today...');
          final AttendanceStatus status = await _dashboardService.fetchTodayStatus();
          _addLog('✅ Response:');
          _addLog('   - Status: ${status.status}');
          _addLog('   - Date: ${status.date}');
          break;

        case '/api/siswa/presensi/history':
          _addLog('🌐 Calling GET /api/siswa/presensi/history?limit=5...');
          final List<AttendanceHistory> history =
              await _dashboardService.fetchRecentHistory();
          _addLog('✅ Response:');
          _addLog('   - Total Records: ${history.length}');
          for (int i = 0; i < history.length; i++) {
            _addLog('   - ${i + 1}. ${history[i].date} - ${history[i].status}');
          }
          break;
      }

      _addLog('\n✅ Test successful!');
    } on DashboardException catch (e) {
      _addLog('\n❌ Dashboard Error: ${e.message}');
    } catch (e) {
      _addLog('\n❌ Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Debug'),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _runDashboardDiagnostics,
            tooltip: 'Jalankan Ulang Diagnostik',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // API Configuration Section
            _buildSection(
              title: '📱 API Configuration',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildInfoRow('Base URL:', widget.apiService.baseUrl),
                  _buildInfoRow('Platform:', widget.apiService.platform),
                  _buildInfoRow('Token:', _hasToken ? '✅ Tersimpan' : '❌ Tidak ada'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Endpoint Test Buttons
            _buildSection(
              title: '🧪 Test Endpoints',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _testSingleEndpoint('/api/me'),
                    icon: const Icon(Icons.person),
                    label: const Text('Test /api/me'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _testSingleEndpoint('/api/siswa/presensi/today'),
                    icon: const Icon(Icons.today),
                    label: const Text('Test /api/siswa/presensi/today'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _testSingleEndpoint('/api/siswa/presensi/history'),
                    icon: const Icon(Icons.history),
                    label: const Text('Test /api/siswa/presensi/history'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _runDashboardDiagnostics,
                    icon: const Icon(Icons.bug_report),
                    label: const Text('Run Full Diagnostics'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      backgroundColor: Colors.deepPurple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Debug Log
            _buildSection(
              title: '📋 Debug Log',
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade700),
                ),
                constraints: const BoxConstraints(minHeight: 200),
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(),
                      )
                    : SelectableText(
                        _debugLog.isEmpty ? '⏳ Jalankan test untuk melihat debug log...' : _debugLog,
                        style: TextStyle(
                          fontFamily: 'monospace',
                          fontSize: 12,
                          color: Colors.green.shade300,
                          height: 1.5,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Controller Status (from Provider)
            Consumer<DashboardController>(
              builder: (context, controller, _) {
                return _buildSection(
                  title: '📊 Dashboard State',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _buildInfoRow('Loading:', controller.isLoading ? '⏳ Ya' : '✅ Tidak'),
                      _buildInfoRow('User Data:', controller.userData != null ? '✅ Ada' : '❌ Tidak'),
                      _buildInfoRow('Today Status:', controller.todayStatus != null ? '✅ Ada' : '❌ Tidak'),
                      _buildInfoRow('Recent History:', '${controller.recentHistory.length} records'),
                      _buildInfoRow('Error:', controller.error ?? '✅ Tidak ada error'),
                      if (controller.userData != null) ...<Widget>[
                        const SizedBox(height: 12),
                        const Text('User Data Details:', style: TextStyle(fontWeight: FontWeight.bold)),
                        _buildInfoRow('   Name:', controller.userData?.name ?? '-'),
                        _buildInfoRow('   NIS:', controller.userData?.nis ?? '-'),
                        _buildInfoRow('   Kelas:', controller.userData?.kelas ?? '-'),
                      ],
                      if (controller.todayStatus != null) ...<Widget>[
                        const SizedBox(height: 12),
                        const Text('Today Status Details:', style: TextStyle(fontWeight: FontWeight.bold)),
                        _buildInfoRow('   Status:', controller.todayStatus?.status ?? '-'),
                        _buildInfoRow('   Label:', controller.todayStatus?.getStatusLabel() ?? '-'),
                        _buildInfoRow('   Date:', controller.todayStatus?.date ?? '-'),
                      ],
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 24),

            // Tips Section
            _buildSection(
              title: '💡 Tips Debugging',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _buildTip('1. Pastikan backend Laravel running: php artisan serve 0.0.0.0:8000'),
                  _buildTip('2. Check IP address di API Configuration cocok dengan device'),
                  _buildTip('3. Pastikan token sudah tersimpan (test di login page terlebih dahulu)'),
                  _buildTip('4. Jika ada 401 Unauthorized, token mungkin expired atau salah'),
                  _buildTip('5. Check Flutter console untuk 🌐 API request logs'),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: child,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          Expanded(
            child: SelectableText(
              value,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTip(String tip) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Icon(Icons.lightbulb_outline, size: 16, color: Colors.amber),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              tip,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}



