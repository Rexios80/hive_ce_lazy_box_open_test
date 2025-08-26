import 'package:flutter/material.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as path;
import 'dart:io';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const HiveLazyBoxTestApp());
}

class HiveLazyBoxTestApp extends StatefulWidget {
  const HiveLazyBoxTestApp({super.key});

  @override
  State<HiveLazyBoxTestApp> createState() => _HiveLazyBoxTestAppState();
}

class _HiveLazyBoxTestAppState extends State<HiveLazyBoxTestApp> {
  final List<String> _logs = [];
  final List<Map<String, dynamic>> _results = [];
  bool _isWritingData = false;
  bool _isRunningTests = false;
  bool _dataWritten = false;
  late String _testDir;

  void _addLog(String message) {
    setState(() {
      _logs.add(message);
    });
  }

  @override
  void initState() {
    super.initState();
    _writeData();
  }

  Future<void> _writeData() async {
    setState(() {
      _isWritingData = true;
    });

    _addLog('\n📝 WRITING DATA: Creating LazyBoxes with test data...\n');

    try {
      // Use real device/emulator directory
      final appDocDir = await getApplicationDocumentsDirectory();
      _testDir = path.join(appDocDir.path, 'hive_simple_test');
      final dir = Directory(_testDir);
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
      await dir.create(recursive: true);

      // Initialize Hive
      final hiveDir = Directory(path.join(_testDir, 'hive_storage'));
      if (!await hiveDir.exists()) {
        await hiveDir.create(recursive: true);
      }
      Hive.init(hiveDir.path);
      _addLog('📱 Device: ${Platform.operatingSystem}');
      _addLog('📁 Directory: $_testDir\n');

      // Write data for all test cases (without measuring read time)
      await _writeLazyBoxData(0);
      await _writeLazyBoxData(1000);
      await _writeLazyBoxData(10000);
      await _writeLazyBoxData(20000);
      await _writeLazyBoxData(30000);
      await _writeLazyBoxData(40000);
      await _writeLazyBoxData(50000);

      _addLog('\n✅ DATA WRITING COMPLETED');
      _addLog('📊 All LazyBoxes created and populated on disk');
      _addLog('🔄 Ready to run read performance tests\n');

      setState(() {
        _dataWritten = true;
      });
    } catch (e) {
      _addLog('❌ Error during data writing: $e');
    } finally {
      setState(() {
        _isWritingData = false;
      });
    }
  }

  Future<void> _runReadTests() async {
    setState(() {
      _isRunningTests = true;
      _results.clear(); // Clear previous results
    });

    _addLog('\n🚀 TEST FOCUS: LAZYBOX DISK REOPENING TIME\n');

    try {
      // Run all the read tests
      await _testLazyBoxReadTime(0);
      await _testLazyBoxReadTime(1000);
      await _testLazyBoxReadTime(10000);
      await _testLazyBoxReadTime(20000);
      await _testLazyBoxReadTime(30000);
      await _testLazyBoxReadTime(40000);
      await _testLazyBoxReadTime(50000);

      // Print final comparative table
      _printComparativeTable();

      // Cleanup
      await _cleanup();
    } catch (e) {
      _addLog('❌ Error during testing: $e');
    } finally {
      setState(() {
        _isRunningTests = false;
      });
    }
  }

  Future<void> _cleanup() async {
    try {
      await Hive.deleteFromDisk();
    } catch (e) {
      _addLog('⚠️  Error cleaning up: $e');
    }
    final dir = Directory(_testDir);
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
    _addLog('\n✅ TEST COMPLETED');
  }

  // Generate a unique key
  String _generateKey(int index) {
    return 'key_${index.toString().padLeft(6, '0')}';
  }

  // Generate test value
  String _generateValue(int index) {
    return 'Test value $index - performance data for LazyBox on device';
  }

  // Write LazyBox data without measuring read time
  Future<void> _writeLazyBoxData(int entryCount) async {
    final lazyBoxName = 'test_open_time_$entryCount';

    // Clear existing box
    try {
      await Hive.deleteBoxFromDisk(lazyBoxName);
    } catch (e) {
      // Ignore if doesn't exist
    }

    if (entryCount > 0) {
      // Pre-generate keys and values
      _addLog('📝 Preparing $entryCount entries...');
      final keys = <String>[];
      final values = <String>[];
      for (int i = 0; i < entryCount; i++) {
        keys.add(_generateKey(i));
        values.add(_generateValue(i));
      }

      // Create and populate LazyBox with data
      _addLog('💾 Creating and populating LazyBox...');
      final lazyBox = await Hive.openLazyBox<String>(lazyBoxName);
      for (int i = 0; i < entryCount; i++) {
        await lazyBox.put(keys[i], values[i]);
      }
      // COMPLETELY CLOSE LazyBox after populating
      await lazyBox.close();
      _addLog('✅ LazyBox created, populated and CLOSED on disk');
    } else {
      // Create empty LazyBox and close
      _addLog('💾 Creating empty LazyBox...');
      final lazyBox = await Hive.openLazyBox<String>(lazyBoxName);
      await lazyBox.close();
      _addLog('✅ Empty LazyBox created and CLOSED on disk');
    }
  }

  // Test function focused only on reading/reopening time
  Future<int> _testLazyBoxReadTime(int entryCount) async {
    final lazyBoxName = 'test_open_time_$entryCount';

    // MEASURE ONLY THE REOPENING TIME OF EXISTING LAZYBOX FROM DISK
    _addLog(
      '🔓 REOPENING existing LazyBox with $entryCount entries from disk...',
    );
    final stopwatch = Stopwatch()..start();
    final lazyBox = await Hive.openLazyBox<String>(lazyBoxName);
    stopwatch.stop();
    final openTime = stopwatch.elapsedMilliseconds;

    _addLog('   ✅ Reopening from disk: ${openTime}ms');
    _addLog('   📊 Entries loaded: ${lazyBox.keys.length}');
    await lazyBox.close();

    _results.add({'entries': entryCount, 'time': openTime});
    _addLog('📈 RESULT: ${openTime}ms to reopen from disk\n');

    return openTime;
  }

  void _printComparativeTable() {
    _addLog('\n' + '=' * 80);
    _addLog('📊 COMPARATIVE TABLE - LAZYBOX REOPENING TIME');
    _addLog('=' * 80);
    _addLog('┌─────────────────┬─────────────────┐');
    _addLog('│     Entries     │   Time (ms)     │');
    _addLog('├─────────────────┼─────────────────┤');

    for (final result in _results) {
      final entries = result['entries'] as int;
      final time = result['time'] as int;

      // Column formatting
      final entriesStr = entries == 0 ? 'Empty' : entries.toString();
      final entriesPadded = entriesStr.padLeft(15);
      final timePadded = '${time}ms'.padLeft(15);

      _addLog('│$entriesPadded │$timePadded │');
    }

    _addLog('└─────────────────┴─────────────────┘');

    // Statistical analysis
    final times = _results.map((r) => r['time'] as int).toList();
    final minTime = times.reduce((a, b) => a < b ? a : b);
    final maxTime = times.reduce((a, b) => a > b ? a : b);
    final avgTime = times.reduce((a, b) => a + b) / times.length;

    _addLog('\n📈 STATISTICAL ANALYSIS:');
    _addLog('   ⚡ Minimum time: ${minTime}ms');
    _addLog('   🔥 Maximum time: ${maxTime}ms');
    _addLog('   📊 Average time: ${avgTime.toStringAsFixed(1)}ms');

    // Efficiency per entry
    _addLog('\n⚡ EFFICIENCY PER ENTRY:');
    for (final result in _results) {
      final entries = result['entries'] as int;
      final time = result['time'] as int;
      if (entries > 0) {
        final efficiency = (time / entries).toStringAsFixed(3);
        _addLog('   📝 $entries entries: ${efficiency}ms per entry');
      }
    }

    _addLog('\n' + '=' * 80);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Hive LazyBox Performance Test'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        ),
        body: _isWritingData
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Writing test data to disk...'),
                    SizedBox(height: 8),
                    Text(
                      'This may take a few minutes',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              )
            : _dataWritten && !_isRunningTests && _results.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      size: 64,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Data Writing Complete!',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'All LazyBoxes have been created and populated.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: _runReadTests,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Run Read Performance Tests'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            : _isRunningTests
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Running read performance tests...'),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Test Results:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: SelectableText(
                          _logs.join('\n'),
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
