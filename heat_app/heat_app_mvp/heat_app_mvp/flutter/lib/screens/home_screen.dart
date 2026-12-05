import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../models/heat_reading.dart';
import '../services/api_service.dart';
import '../services/location_service.dart';

enum SessionState { stopped, running, paused }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = ApiService();
  final _location = LocationService();

  HeatReading? _reading;
  Position? _position;
  String? _error;
  bool _loading = false;
  bool _demoMode = false;

  SessionState _sessionState = SessionState.stopped;
  Duration _elapsed = Duration.zero;
  DateTime? _lastStartedAt;
  Timer? _ticker;
  final List<String> _sessionNotes = [];

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
      _demoMode = false;
    });

    try {
      final position = await _location.getCurrentPosition();
      final reading = await _api.getCurrentHeat(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (!mounted) return;
      setState(() {
        _position = position;
        _reading = reading;
        _loading = false;
      });
      if (_sessionState == SessionState.running) {
        _sessionNotes.add(
          '${DateTime.now().toLocal().toIso8601String()} — '
          '${reading.apparentTemperatureC?.toStringAsFixed(1) ?? "N/A"}°C apparent',
        );
      }
    } catch (e) {
      if (!mounted) return;
      // Demo fallback makes the UI testable when backend/network is unavailable.
      // It is explicitly labelled and must never be treated as live conditions.
      setState(() {
        _loading = false;
        _error = e.toString().replaceFirst('Exception: ', '');
        _demoMode = true;
        _reading ??= const HeatReading(
          latitude: 25.2048,
          longitude: 55.2708,
          temperatureC: 38,
          humidityPct: 55,
          apparentTemperatureC: 43,
          windSpeedKmh: 9,
          observedAt: 'DEMO DATA',
          source: 'Demo fallback',
          sourceType: 'not live',
          advisory: 'High apparent heat (demo)',
          advisoryNote: 'Demo only. Connect the API for actual weather data.',
        );
      });
    }
  }

  void _startSession() {
    setState(() {
      _sessionState = SessionState.running;
      _lastStartedAt = DateTime.now();
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _lastStartedAt == null) return;
      setState(() {
        _elapsed += const Duration(seconds: 1);
      });
    });
    if (_reading == null) _refresh();
  }

  void _pauseSession() {
    setState(() {
      _sessionState = SessionState.paused;
    });
    _ticker?.cancel();
  }

  void _resumeSession() {
    setState(() {
      _sessionState = SessionState.running;
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsed += const Duration(seconds: 1));
    });
  }

  void _endSession() {
    _ticker?.cancel();
    setState(() {
      _sessionState = SessionState.stopped;
      _elapsed = Duration.zero;
      _sessionNotes.clear();
      _lastStartedAt = null;
    });
  }

  String _formatDuration(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final hours = two(d.inHours);
    final minutes = two(d.inMinutes.remainder(60));
    final seconds = two(d.inSeconds.remainder(60));
    return '$hours:$minutes:$seconds';
  }

  Color _advisoryColor(String advisory) {
    final value = advisory.toLowerCase();
    if (value.contains('very high')) return const Color(0xFFB9382B);
    if (value.contains('high')) return const Color(0xFFE08A24);
    if (value.contains('elevated')) return const Color(0xFFC19A25);
    return const Color(0xFF25856B);
  }

  Widget _metric(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F7F9),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 19, color: const Color(0xFF176B87)),
            const SizedBox(height: 9),
            Text(value, style: const TextStyle(
              fontSize: 19, fontWeight: FontWeight.w800,
            )),
            Text(label, style: TextStyle(
              fontSize: 11, color: Colors.blueGrey.shade600,
            )),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reading = _reading;
    final advisoryColor = reading == null
        ? Colors.blueGrey
        : _advisoryColor(reading.advisory);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Heat Safety'),
        actions: [
          IconButton(
            tooltip: 'Refresh conditions',
            onPressed: _loading ? null : _refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF176B87), Color(0xFF64A8B8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LOCAL ENVIRONMENT',
                    style: TextStyle(
                      color: Colors.white70, fontWeight: FontWeight.w700,
                      letterSpacing: 1.2, fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    reading?.temperatureC == null
                        ? '--°'
                        : '${reading!.temperatureC!.round()}°',
                    style: const TextStyle(
                      color: Colors.white, fontSize: 58,
                      fontWeight: FontWeight.w800, height: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    reading == null
                        ? 'Retrieve your local conditions'
                        : 'Feels like ${reading.apparentTemperatureC?.toStringAsFixed(1) ?? "—"}°C',
                    style: const TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Colors.white70, size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _position == null
                              ? 'Location not loaded'
                              : '${_position!.latitude.toStringAsFixed(4)}, '
                                '${_position!.longitude.toStringAsFixed(4)}',
                          style: const TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ),
                      if (_loading)
                        const SizedBox(
                          width: 18, height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (_demoMode)
              _notice(
                'DEMO MODE',
                'Showing sample values because live data could not be loaded. '
                'Do not use these values for safety decisions.',
                Colors.orange,
                Icons.science_outlined,
              ),
            if (_error != null)
              _notice('Connection issue', _error!, Colors.blueGrey, Icons.wifi_off),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Current conditions',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _metric('Humidity', reading?.humidityPct == null
                            ? '—' : '${reading!.humidityPct!.round()}%', Icons.water_drop),
                        const SizedBox(width: 10),
                        _metric('Wind', reading?.windSpeedKmh == null
                            ? '—' : '${reading!.windSpeedKmh!.toStringAsFixed(1)} km/h',
                            Icons.air),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Source: ${reading?.source ?? "Not loaded"} · '
                      '${reading?.sourceType ?? ""}',
                      style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade600),
                    ),
                    Text(
                      'Provider time: ${reading?.observedAt ?? "—"}',
                      style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: advisoryColor, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(reading?.advisory ?? 'Conditions not loaded',
                            style: TextStyle(
                              color: advisoryColor, fontWeight: FontWeight.w800,
                              fontSize: 16,
                            )),
                          const SizedBox(height: 6),
                          Text(reading?.advisoryNote ??
                              'Refresh to retrieve environmental conditions.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Advisory is a demonstration-only environmental prompt, not a '
              'medical assessment or validated occupational heat-stress rating.',
              style: TextStyle(fontSize: 11, color: Colors.blueGrey),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Outdoor exposure session',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(
                      _sessionState == SessionState.running ? 'SESSION ACTIVE'
                          : _sessionState == SessionState.paused ? 'SESSION PAUSED'
                          : 'NO ACTIVE SESSION',
                      style: TextStyle(
                        color: _sessionState == SessionState.running
                            ? const Color(0xFF25856B) : Colors.blueGrey,
                        fontWeight: FontWeight.w700, fontSize: 11,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(_formatDuration(_elapsed),
                      style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (_sessionState == SessionState.stopped)
                          FilledButton.icon(
                            onPressed: _startSession,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Start session'),
                          ),
                        if (_sessionState == SessionState.running)
                          OutlinedButton.icon(
                            onPressed: _pauseSession,
                            icon: const Icon(Icons.pause),
                            label: const Text('Pause'),
                          ),
                        if (_sessionState == SessionState.paused)
                          FilledButton.icon(
                            onPressed: _resumeSession,
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Resume'),
                          ),
                        if (_sessionState != SessionState.stopped)
                          OutlinedButton.icon(
                            onPressed: _endSession,
                            icon: const Icon(Icons.stop),
                            label: const Text('End session'),
                          ),
                        OutlinedButton.icon(
                          onPressed: _loading ? null : _refresh,
                          icon: const Icon(Icons.sync),
                          label: const Text('Refresh sample'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'The timer records elapsed time only while this screen is active. '
                      'Weather readings update when you refresh; this is not continuous '
                      'physiological monitoring.',
                      style: TextStyle(fontSize: 11, color: Colors.blueGrey.shade600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text('If someone becomes seriously unwell',
                      style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    SizedBox(height: 8),
                    Text(
                      'Move them to a cooler place, seek emergency medical help '
                      'for confusion, collapse, seizures or severe deterioration, '
                      'and follow dispatcher instructions. UAE ambulance: 998.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: TextButton(
                onPressed: () => showAboutDialog(
                  context: context,
                  applicationName: 'Dubai Heat Safety Companion',
                  applicationVersion: '0.1.0 MVP',
                  children: const [
                    Text('Educational prototype. Not a medical device. '
                        'Does not predict heatstroke or determine safe work duration.'),
                  ],
                ),
                child: const Text('About and safety limitations'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _notice(String title, String message, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(message, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
