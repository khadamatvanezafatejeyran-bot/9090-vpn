import 'dart:async';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../localization/app_strings.dart';

class SpeedTestPage extends StatefulWidget {
  const SpeedTestPage({super.key});
  @override
  State<SpeedTestPage> createState() => _SpeedTestPageState();
}

class _SpeedTestPageState extends State<SpeedTestPage> {
  bool _running = false;
  String? _error;
  double? _latencyMs;
  double? _downloadMbps;

  @override
  void initState() {
    super.initState();
    AppStrings.languageNotifier.addListener(_onLanguageChanged);
  }

  void _onLanguageChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AppStrings.languageNotifier.removeListener(_onLanguageChanged);
    super.dispose();
  }

  Future<void> _run() async {
    if (_running) return;
    setState(() { _running = true; _error = null; _latencyMs = null; _downloadMbps = null; });
    final client = http.Client();
    try {
      final pingWatch = Stopwatch()..start();
      final ping = await client.get(Uri.https('speed.cloudflare.com', '/__down', {'bytes': '0'})).timeout(const Duration(seconds: 15));
      pingWatch.stop();
      if (ping.statusCode != 200) throw Exception(AppStrings.of(AppStrings.languageNotifier.value).ui('speedPingError'));
      const bytes = 5000000;
      final downloadWatch = Stopwatch()..start();
      final response = await client.get(Uri.https('speed.cloudflare.com', '/__down', {'bytes': '$bytes'})).timeout(const Duration(seconds: 45));
      downloadWatch.stop();
      if (response.statusCode != 200 || response.bodyBytes.length != bytes) throw Exception(AppStrings.of(AppStrings.languageNotifier.value).ui('speedDownloadError'));
      final seconds = downloadWatch.elapsedMicroseconds / 1000000;
      if (seconds <= 0) throw Exception(AppStrings.of(AppStrings.languageNotifier.value).ui('speedTimeError'));
      if (mounted) setState(() {
        _latencyMs = pingWatch.elapsedMicroseconds / 1000;
        _downloadMbps = (bytes * 8) / seconds / 1000000;
      });
    } on TimeoutException {
      if (mounted) setState(() => _error = AppStrings.of(AppStrings.languageNotifier.value).ui('speedTimeout'));
    } catch (error) {
      if (mounted) setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      client.close();
      if (mounted) setState(() => _running = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(AppStrings.of(AppStrings.languageNotifier.value).ui('speedTest')), centerTitle: true),
    body: Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.speed_rounded, size: 64),
        const SizedBox(height: 18),
        if (_latencyMs != null) Text(AppStrings.of(AppStrings.languageNotifier.value).ui('speedLatency') + '${_latencyMs!.toStringAsFixed(0)} ms', style: Theme.of(context).textTheme.titleLarge),
        if (_downloadMbps != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text('${_downloadMbps!.toStringAsFixed(2)} Mbps', style: Theme.of(context).textTheme.headlineMedium)),
        if (_error != null) ...[const SizedBox(height: 12), Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).colorScheme.error))],
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: _running ? null : _run,
          icon: _running ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.play_arrow_rounded),
          label: Text(AppStrings.of(AppStrings.languageNotifier.value).ui(_running ? 'speedRunning' : 'speedStart'))),
        const SizedBox(height: 12),
        Text(AppStrings.of(AppStrings.languageNotifier.value).ui('speedInfo'), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
      ]),
    )),
  );
}
