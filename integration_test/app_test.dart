import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as path;
import 'dart:io';
import 'package:path_provider/path_provider.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('📱 LazyBox Performance - Disk REOPENING Time', () {
    late String testDir;
    final List<Map<String, dynamic>> results = [];

    setUpAll(() async {
      print('\n🚀 TEST FOCUS: LAZYBOX DISK REOPENING TIME\n');

      // Use real device/emulator directory
      final appDocDir = await getApplicationDocumentsDirectory();
      testDir = path.join(appDocDir.path, 'hive_simple_test');
      final dir = Directory(testDir);
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
      await dir.create(recursive: true);

      // Initialize Hive
      final hiveDir = Directory(path.join(testDir, 'hive_storage'));
      if (!await hiveDir.exists()) {
        await hiveDir.create(recursive: true);
      }
      Hive.init(hiveDir.path);
      print('📱 Device: ${Platform.operatingSystem}');
      print('📁 Directory: $testDir\n');
    });

    tearDownAll(() async {
      try {
        await Hive.deleteFromDisk();
      } catch (e) {
        print('⚠️  Error cleaning up: $e');
      }
      final dir = Directory(testDir);
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
      print('\n✅ TEST COMPLETED');
    });

    // Generate a unique key
    String generateKey(int index) {
      return 'key_${index.toString().padLeft(6, '0')}';
    }

    // Generate test value
    String generateValue(int index) {
      return 'Test value $index - performance data for LazyBox on device';
    }

    // Test function focused only on opening time
    Future<int> testLazyBoxOpenTime(int entryCount) async {
      final lazyBoxName = 'test_open_time_$entryCount';

      // Clear existing box
      try {
        await Hive.deleteBoxFromDisk(lazyBoxName);
      } catch (e) {
        // Ignore if doesn't exist
      }

      if (entryCount > 0) {
        // Pre-generate keys and values
        print('📝 Preparing $entryCount entries...');
        final keys = <String>[];
        final values = <String>[];
        for (int i = 0; i < entryCount; i++) {
          keys.add(generateKey(i));
          values.add(generateValue(i));
        }

        // Create and populate LazyBox with data
        print('💾 Creating and populating LazyBox...');
        final lazyBox = await Hive.openLazyBox<String>(lazyBoxName);
        for (int i = 0; i < entryCount; i++) {
          await lazyBox.put(keys[i], values[i]);
        }
        // COMPLETELY CLOSE LazyBox after populating
        await lazyBox.close();
        print('✅ LazyBox created, populated and CLOSED on disk');
      } else {
        // Create empty LazyBox and close
        print('💾 Creating empty LazyBox...');
        final lazyBox = await Hive.openLazyBox<String>(lazyBoxName);
        await lazyBox.close();
        print('✅ Empty LazyBox created and CLOSED on disk');
      }

      // MEASURE ONLY THE REOPENING TIME OF EXISTING LAZYBOX FROM DISK
      print(
        '🔓 REOPENING existing LazyBox with $entryCount entries from disk...',
      );
      final stopwatch = Stopwatch()..start();
      final lazyBox = await Hive.openLazyBox<String>(lazyBoxName);
      stopwatch.stop();
      final openTime = stopwatch.elapsedMilliseconds;

      print('   ✅ Reopening from disk: ${openTime}ms');
      print('   📊 Entries loaded: ${lazyBox.keys.length}');
      await lazyBox.close();

      // Clean up
      try {
        await Hive.deleteBoxFromDisk(lazyBoxName);
      } catch (e) {
        print('⚠️  Error cleaning up: $e');
      }

      return openTime;
    }

    testWidgets('📱 LazyBox - Reopening 0 entries', (tester) async {
      print('\n🧪 TEST: Reopening empty LazyBox from disk');
      final time = await testLazyBoxOpenTime(0);
      results.add({'entries': 0, 'time': time});
      print('📈 RESULT: ${time}ms to reopen from disk\n');
    });

    testWidgets('📱 LazyBox - Reopening 1,000 entries', (tester) async {
      print('\n🧪 TEST: Reopening LazyBox with 1,000 entries from disk');
      final time = await testLazyBoxOpenTime(1000);
      results.add({'entries': 1000, 'time': time});
      print('📈 RESULT: ${time}ms to reopen from disk\n');
    });

    testWidgets('📱 LazyBox - Reopening 10,000 entries', (tester) async {
      print('\n🧪 TEST: Reopening LazyBox with 10,000 entries from disk');
      final time = await testLazyBoxOpenTime(10000);
      results.add({'entries': 10000, 'time': time});
      print('📈 RESULT: ${time}ms to reopen from disk\n');
    });

    testWidgets('📱 LazyBox - Reopening 20,000 entries', (tester) async {
      print('\n🧪 TEST: Reopening LazyBox with 20,000 entries from disk');
      final time = await testLazyBoxOpenTime(20000);
      results.add({'entries': 20000, 'time': time});
      print('📈 RESULT: ${time}ms to reopen from disk\n');
    });

    testWidgets('📱 LazyBox - Reopening 30,000 entries', (tester) async {
      print('\n🧪 TEST: Reopening LazyBox with 30,000 entries from disk');
      final time = await testLazyBoxOpenTime(30000);
      results.add({'entries': 30000, 'time': time});
      print('📈 RESULT: ${time}ms to reopen from disk\n');
    });

    testWidgets('📱 LazyBox - Reopening 40,000 entries', (tester) async {
      print('\n🧪 TEST: Reopening LazyBox with 40,000 entries from disk');
      final time = await testLazyBoxOpenTime(40000);
      results.add({'entries': 40000, 'time': time});
      print('📈 RESULT: ${time}ms to reopen from disk\n');
    });

    testWidgets('📱 LazyBox - Reopening 50,000 entries', (tester) async {
      print('\n🧪 TEST: Reopening LazyBox with 50,000 entries from disk');
      final time = await testLazyBoxOpenTime(50000);
      results.add({'entries': 50000, 'time': time});
      print('📈 RESULT: ${time}ms to reopen from disk\n');
    });

    testWidgets('📊 FINAL COMPARATIVE TABLE', (tester) async {
      print('\n' + '=' * 80);
      print('📊 COMPARATIVE TABLE - LAZYBOX REOPENING TIME');
      print('=' * 80);
      print('┌─────────────────┬─────────────────┐');
      print('│     Entries     │   Time (ms)     │');
      print('├─────────────────┼─────────────────┤');

      for (final result in results) {
        final entries = result['entries'] as int;
        final time = result['time'] as int;

        // Column formatting
        final entriesStr = entries == 0 ? 'Empty' : entries.toString();
        final entriesPadded = entriesStr.padLeft(15);
        final timePadded = '${time}ms'.padLeft(15);

        print('│$entriesPadded │$timePadded │');
      }

      print('└─────────────────┴─────────────────┘');

      // Statistical analysis
      final times = results.map((r) => r['time'] as int).toList();
      final minTime = times.reduce((a, b) => a < b ? a : b);
      final maxTime = times.reduce((a, b) => a > b ? a : b);
      final avgTime = times.reduce((a, b) => a + b) / times.length;

      print('\n📈 STATISTICAL ANALYSIS:');
      print('   ⚡ Minimum time: ${minTime}ms');
      print('   🔥 Maximum time: ${maxTime}ms');
      print('   📊 Average time: ${avgTime.toStringAsFixed(1)}ms');

      // Efficiency per entry
      print('\n⚡ EFFICIENCY PER ENTRY:');
      for (final result in results) {
        final entries = result['entries'] as int;
        final time = result['time'] as int;
        if (entries > 0) {
          final efficiency = (time / entries).toStringAsFixed(3);
          print('   📝 $entries entries: ${efficiency}ms per entry');
        }
      }

      print('\n' + '=' * 80);
    });
  });
}