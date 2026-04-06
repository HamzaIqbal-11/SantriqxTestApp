// import 'package:flutter/material.dart';

// void main() {
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   // This widget is the root of your application.
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Flutter Demo',
//       theme: ThemeData(
//         // This is the theme of your application.
//         //
//         // TRY THIS: Try running your application with "flutter run". You'll see
//         // the application has a purple toolbar. Then, without quitting the app,
//         // try changing the seedColor in the colorScheme below to Colors.green
//         // and then invoke "hot reload" (save your changes or press the "hot
//         // reload" button in a Flutter-supported IDE, or press "r" if you used
//         // the command line to start the app).
//         //
//         // Notice that the counter didn't reset back to zero; the application
//         // state is not lost during the reload. To reset the state, use hot
//         // restart instead.
//         //
//         // This works for code too, not just values: Most code changes can be
//         // tested with just a hot reload.
//         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
//       ),
//       home: const MyHomePage(title: 'Flutter Demo Home Page'),
//     );
//   }
// }

// class MyHomePage extends StatefulWidget {
//   const MyHomePage({super.key, required this.title});

//   // This widget is the home page of your application. It is stateful, meaning
//   // that it has a State object (defined below) that contains fields that affect
//   // how it looks.

//   // This class is the configuration for the state. It holds the values (in this
//   // case the title) provided by the parent (in this case the App widget) and
//   // used by the build method of the State. Fields in a Widget subclass are
//   // always marked "final".

//   final String title;

//   @override
//   State<MyHomePage> createState() => _MyHomePageState();
// }

// class _MyHomePageState extends State<MyHomePage> {
//   int _counter = 0;

//   void _incrementCounter() {
//     setState(() {
//       // This call to setState tells the Flutter framework that something has
//       // changed in this State, which causes it to rerun the build method below
//       // so that the display can reflect the updated values. If we changed
//       // _counter without calling setState(), then the build method would not be
//       // called again, and so nothing would appear to happen.
//       _counter++;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // This method is rerun every time setState is called, for instance as done
//     // by the _incrementCounter method above.
//     //
//     // The Flutter framework has been optimized to make rerunning build methods
//     // fast, so that you can just rebuild anything that needs updating rather
//     // than having to individually change instances of widgets.
//     return Scaffold(
//       appBar: AppBar(
//         // TRY THIS: Try changing the color here to a specific color (to
//         // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
//         // change color while the other colors stay the same.
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//         // Here we take the value from the MyHomePage object that was created by
//         // the App.build method, and use it to set our appbar title.
//         title: Text(widget.title),
//       ),
//       body: Center(
//         // Center is a layout widget. It takes a single child and positions it
//         // in the middle of the parent.
//         child: Column(
//           // Column is also a layout widget. It takes a list of children and
//           // arranges them vertically. By default, it sizes itself to fit its
//           // children horizontally, and tries to be as tall as its parent.
//           //
//           // Column has various properties to control how it sizes itself and
//           // how it positions its children. Here we use mainAxisAlignment to
//           // center the children vertically; the main axis here is the vertical
//           // axis because Columns are vertical (the cross axis would be
//           // horizontal).
//           //
//           // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
//           // action in the IDE, or press "p" in the console), to see the
//           // wireframe for each widget.
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: <Widget>[
//             const Text('You have pushed the button this many times:'),
//             Text(
//               '$_counter',
//               style: Theme.of(context).textTheme.headlineMedium,
//             ),
//           ],
//         ),
//       ),
//       floatingActionButton: FloatingActionButton(
//         onPressed: _incrementCounter,
//         tooltip: 'Increment',
//         child: const Icon(Icons.add),
//       ), // This trailing comma makes auto-formatting nicer for build methods.
//     );
//   }
// }


import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:gyroscope_plugin/gyroscope_plugin.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Santriqx Test',
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF050510)),
    home: const HomeScreen(),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _sensors = GyroscopePlugin();
  String _status = 'Initializing...';
  Map<String, bool> _services = {};
  String? rtmpUrl, streamKey;
  bool _isStreaming = false;
  double _gx = 0, _gy = 0, _gz = 0;
  double _ax = 0, _ay = 0, _az = 0;
  StreamSubscription? _sensorSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  Future<void> _init() async {
    try {
      // 1. Init SDK
      await SantriqxSdk.init(
        appId: 'P-TEST-3934',                    // ← apna daalo
        apiSecretKey: 'sxk_test_88ba2dfe28158b4ed2f14d7fdd57474880b8c5a660a82931f361983712eea313',          // ← apna daalo
      );
      setState(() => _status = 'SDK initialized');

      // 2. Permissions
      await Permission.location.request();
      await Permission.camera.request();

      // 3. Register device
      await SantriqxSdk.registerDevice();
      setState(() => _status = 'Device registered');

      // 4. Fetch config
      final config = await SantriqxSdk.fetchConfig();
      debugPrint('Config: $config');
      _parseConfig(config);

      // 5. Start sensors
      _startSensors();

      setState(() => _status = 'Ready');
    } catch (e) {
      setState(() => _status = 'Error: $e');
      debugPrint('Init error: $e');
    }
  }

  Future<void> _addTransaction() async {
  final hashCtrl = TextEditingController();
  final senderCtrl = TextEditingController();
  final receiverCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final chainCtrl = TextEditingController(text: 'polygon');
  final tokenCtrl = TextEditingController(text: 'usdt');

  await showDialog(
    context: context,
    builder: (_) => AlertDialog(
      backgroundColor: const Color(0xFF1A1A3E),
      title: const Text('Add Transaction', style: TextStyle(color: Colors.white)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _txField(hashCtrl, 'Transaction Hash'),
            _txField(senderCtrl, 'Sender Wallet'),
            _txField(receiverCtrl, 'Receiver Wallet'),
            _txField(amountCtrl, 'Amount'),
            _txField(chainCtrl, 'Chain'),
            _txField(tokenCtrl, 'Token Symbol'),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        ElevatedButton(
          onPressed: () async {
            Navigator.pop(context);
            try {
              final result = await SantriqxSdk.recordTransaction({
                'transaction_hash': hashCtrl.text,
                'sender_wallet': senderCtrl.text,
                'receiver_wallet': receiverCtrl.text,
                'amount': amountCtrl.text,
                'chain': chainCtrl.text,
                'token_symbol': tokenCtrl.text,
              });
              debugPrint('Transaction: $result');
              final code = result['httpCode'];
              if (code == 200 || code == 201) {
                _showMsg('Transaction recorded!');
              } else {
                _showError('Failed: ${result['message'] ?? code}');
              }
            } catch (e) {
              _showError('Error: $e');
            }
          },
          child: const Text('Submit'),
        ),
      ],
    ),
  );
}

Widget _txField(TextEditingController ctrl, String label) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: TextField(
    controller: ctrl,
    style: const TextStyle(color: Colors.white),
    decoration: InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white54),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.white24),
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: Color(0xFF667EEA)),
      ),
    ),
  ),
);

Future<void> _showTransactions() async {
  try {
    final result = await SantriqxSdk.getTransactions();
    debugPrint('Transactions: $result');

    final dataStr = result['data'];
    List txList = [];
    if (dataStr != null) {
      final data = dataStr is String ? jsonDecode(dataStr) : dataStr;
      txList = data is List ? data : (data['transactions'] ?? []);
    }

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A3E),
        title: const Text('Transaction History', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          child: txList.isEmpty
              ? const Text('No transactions', style: TextStyle(color: Colors.white54))
              : ListView.builder(
                  shrinkWrap: true,
                  itemCount: txList.length > 10 ? 10 : txList.length,
                  itemBuilder: (_, i) {
                    final tx = txList[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hash: ${tx['transaction_hash'] ?? ''}',
                              style: const TextStyle(color: Colors.cyanAccent, fontSize: 11, fontFamily: 'monospace'),
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 4),
                          Text('Amount: ${tx['amount'] ?? ''} ${tx['token_symbol'] ?? ''}',
                              style: const TextStyle(color: Colors.white, fontSize: 13)),
                          Text('Chain: ${tx['chain'] ?? ''}',
                              style: const TextStyle(color: Colors.white54, fontSize: 11)),
                        ],
                      ),
                    );
                  },
                ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  } catch (e) {
    _showError('Error: $e');
  }
}

  void _parseConfig(Map config) {
    try {
      final dataStr = config['data'];
      Map<String, dynamic> data;
      if (dataStr is String) data = jsonDecode(dataStr);
      else data = Map<String, dynamic>.from(dataStr as Map);

      final services = data['services'];
      List list;
      if (services is String) list = jsonDecode(services);
      else list = services as List;

      for (var s in list) {
        final m = s is String ? jsonDecode(s) : s;
        _services[m['name'].toString()] = m['is_active'] == true || m['is_active'] == 'true';
      }
      setState(() {});
    } catch (e) {
      debugPrint('Config parse error: $e');
    }
  }

  bool _isActive(String name) => _services[name] ?? false;

  // void _startSensors() {
  //   _sensors.startGame(
  //     gameId: 'test_app',
  //     samplingRate: GyroSamplingRate.game,
  //     autoLog: false,
  //     onData: (GyroData data) {
  //       if (mounted) {
  //         setState(() {
  //           _gx = data.x; _gy = data.y; _gz = data.z;
  //           _ax = data.ax; _ay = data.ay; _az = data.az;
  //         });
  //       }
  //     },
  //     onSessionStart: (info) => debugPrint('Session: ${info.sessionId}'),
  //     onSessionStop: (_) {},
  //     onPhoneState: (_, __) {},
  //   );
  // }


 void _startSensors() {
    _sensors.startGame(
      gameId: 'test_app',
      samplingRate: GyroSamplingRate.game,
      autoLog: false,
      onData: (_) {},  // ← ignore
      onSessionStart: (info) => debugPrint('Session: ${info.sessionId}'),
      onSessionStop: (_) {},
      onPhoneState: (_, __) {},
    );

    // ← Direct stream se sunna
    _sensorSub = _sensors.gyroStream.listen((data) {
      if (mounted) {
        setState(() {
          _gx = data.x; _gy = data.y; _gz = data.z;
          _ax = data.ax; _ay = data.ay; _az = data.az;
        });
      }
    });
  }
  // ── Features ──

  Future<void> _addFace() async {
    try {
      if (!(await Permission.camera.status).isGranted) {
        await Permission.camera.request();
      }

      final result = await SantriqxSdk.openFaceRecognition();
      if (result['success'] == true) {
        _showMsg('Uploading face...');
        final upload = await SantriqxSdk.uploadFace(result['imagePath'], 'TestUser');
        debugPrint('Face result: $upload');

        final code = upload['httpCode'];
        if (code == 200 || code == 202) {
          _showMsg('Face registered!');
        } else if (code == 400) {
          _showError('No face detected');
        } else {
          _showError('Failed: ${upload['message'] ?? code}');
        }
      }
    } catch (e) {
      _showError('Face error: $e');
    }
  }

//   Future<void> _startRecording() async {
//     try {
//       final info = await SantriqxSdk.getDeviceInfo();
//       final deviceId = info['deviceId'] ?? '';

//       // 1. Permission (one dialog)
//       await SantriqxSdk.requestMediaProjection({
//         'audio': 'false', 'streamUrl': '', 'streamKey': '',
//         'gameId': 'recording', 'playerId': deviceId, 'videoEnabled': 'false',
//         'targetPackageName': '', 'streamTitle': 'recording',
//         'youtubeUrl': '', 'tiktokUrl': '', 'facebookStreamUrl': '',
//         'twitchKey': '', 'playerName': deviceId, 'gameName': 'Recording',
//         'minimumStreamSpeed': '1', 'badConnectionTimeout': '30',
//       });

//       // 2. Stop dummy
//       try { await SantriqxSdk.stopStreaming(); } catch (_) {}

//       // 3. Get RTMP
//     final stream = await SantriqxSdk.startStream();
// debugPrint('Stream: $stream');

// final code = stream['httpCode'];
// if (code == 400 || code == '400') {
//   _showError(stream['message']?.toString() ?? 'Stream error');
//   return;
// }
// if (code == 403 || code == '403') {
//   _showError('Streaming not active');
//   return;
// }

// final dataStr = stream['data'];
// if (dataStr == null) {
//   _showError(stream['message']?.toString() ?? 'Could not start recording');
//   return;
// }

 

      
//       Map data;
//       if (dataStr is String) data = jsonDecode(dataStr);
//       else data = Map.from(dataStr as Map);
//       rtmpUrl = data['rtmpUrl']?.toString();
//       streamKey = data['streamKey']?.toString();

//       if (rtmpUrl == null || streamKey == null) {
//         _showError('Could not start recording');
//         return;
//       }

//       // 4. Start real recording (no 2nd dialog)
//       await SantriqxSdk.startStreamingWithUrl('$rtmpUrl/$streamKey', streamKey!);

//       setState(() => _isStreaming = true);
//       _showMsg('Recording started!');
//     } catch (e) {
//       debugPrint("recording error $e");
//       _showError('Recording error: $e');
//     }
//   }


// Future<void> _startRecording() async {
//   try {
//     // ── 1. Stream/start API pehle (RTMP URL lo) ──
//     final stream = await SantriqxSdk.startStream();
//     debugPrint('📡 Stream: $stream');

//     if (stream['success'] == false || stream['success'] == 'false') {
//       _showError(stream['message']?.toString() ?? 'Stream error');
//       return;
//     }

//     final dataStr = stream['data'];
//     if (dataStr == null) {
//       _showError(stream['message']?.toString() ?? 'No stream data');
//       return;
//     }

//     Map data;
//     if (dataStr is String) data = jsonDecode(dataStr);
//     else data = Map.from(dataStr as Map);
//     rtmpUrl = data['rtmpUrl']?.toString();
//     streamKey = data['streamKey']?.toString();

//     if (rtmpUrl == null || streamKey == null) {
//       _showError('Could not get RTMP URL');
//       return;
//     }

//     // ── 2. Permission maango (ek dialog) ──
//     final info = await SantriqxSdk.getDeviceInfo();
//     final deviceId = info['deviceId'] ?? '';

//     await SantriqxSdk.requestMediaProjection({
//       'audio': 'false',
//       'streamUrl': '$rtmpUrl/$streamKey',
//       'streamKey': streamKey!,
//       'gameId': 'recording',
//       'playerId': deviceId,
//       'videoEnabled': 'false',
//       'targetPackageName': '',
//       'streamTitle': 'recording',
//       'youtubeUrl': '',
//       'tiktokUrl': '',
//       'facebookStreamUrl': '',
//       'twitchKey': '',
//       'playerName': deviceId,
//       'gameName': 'Recording',
//       'minimumStreamSpeed': '1',
//       'badConnectionTimeout': '30',
//     });

//     // ── 3. Recording started (permission + URL dono ek saath gaye) ──
//     setState(() => _isStreaming = true);
//     _showMsg('Recording started!');
//   } catch (e) {
//     debugPrint("recording error $e");
//     _showError('Recording error: $e');
//   }
// }
 
 
 
 Future<void> _startRecording() async {
  try {
    final result = await SantriqxSdk.startRecording();
    
    if (result['success'] == true) {
      setState(() {
        _isStreaming = true;
        streamKey = result['streamKey'];
      });
      _showMsg('Recording started!');
    } else {
      _showError(result['message']?.toString() ?? 'Failed');
    }
  } catch (e) {
    _showError('Error: $e');
  }
}
 
  Future<void> _stopRecording() async {
    try {
      await SantriqxSdk.stopStreaming();
      setState(() => _isStreaming = false);
      _showMsg('Recording stopped');
    } catch (e) {
      _showError('Stop error: $e');
    }
  }

  Future<void> _openRecording() async {
    if (streamKey == null) { _showError('No recording'); return; }
    try {
      final d = await SantriqxSdk.getStreamDetails(streamKey!);
      final dataStr = d['data'];
      Map data;
      if (dataStr is String) data = jsonDecode(dataStr);
      else data = Map.from(dataStr as Map);

      final url = (data['driveUrl'] ?? data['recordingUrl'] ?? '').toString();
      if (url.isEmpty) { _showError('Not ready yet'); return; }

      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication,);
      }
    } catch (e) {
      _showError('Error: $e');
    }
  }

  Future<void> _sendSensorData() async {
    try {
      final r = await SantriqxSdk.sendSensorData(
        gyroX: _gx, gyroY: _gy, gyroZ: _gz,
        accelX: _ax, accelY: _ay, accelZ: _az,
      );
      debugPrint('Sensor data sent: $r');
      _showMsg('Sensor data sent!');
    } catch (e) {
      _showError('Send error: $e');
    }
  }

  Future<void> _showDeviceInfo() async {
    final info = await SantriqxSdk.getDeviceInfo();
    if (mounted) {
      showDialog(context: context, builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A3E),
        title: const Text('Device Info', style: TextStyle(color: Colors.white)),
        content: Text(
          'ID: ${info['deviceId']}\n'
          'Lat: ${info['latitude']}\n'
          'Lng: ${info['longitude']}\n'
          'Model: ${info['model']}\n'
          'Brand: ${info['brand']}\n'
          'Android: ${info['osVersion']}',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ));
    }
  }

  void _showMsg(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg), backgroundColor: Colors.green.shade700));

  void _showError(String msg) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700));

  @override
  void dispose() {
    _sensors.dispose();
     _sensorSub?.cancel();
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Santriqx Test App'),
        actions: [
          if (_isStreaming)
            TextButton(onPressed: _stopRecording, child: const Text('Stop', style: TextStyle(color: Colors.red, fontSize: 16))),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Status
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: _status == 'Ready' ? Colors.green.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
              ),
              child: Text('Status: $_status', style: TextStyle(color: _status == 'Ready' ? Colors.green : Colors.blue, fontSize: 14)),
            ),
            const SizedBox(height: 16),

            // Sensor values
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), color: Colors.white.withOpacity(0.03)),
              child: Text(
                'Gyro: ${_gx.toStringAsFixed(4)}, ${_gy.toStringAsFixed(4)}, ${_gz.toStringAsFixed(4)}\n'
                'Accel: ${_ax.toStringAsFixed(4)}, ${_ay.toStringAsFixed(4)}, ${_az.toStringAsFixed(4)}',
                style: const TextStyle(color: Colors.white38, fontFamily: 'monospace', fontSize: 12),
              ),
            ),
            const SizedBox(height: 20),

            // Features
            if (_isActive('facial_recognition')) ...[
              _btn('Add Facial Recognition', Icons.face, _addFace),
              const SizedBox(height: 12),
            ],

            if (_isActive('streaming')) ...[
              if (!_isStreaming) _btn('Start Recording', Icons.fiber_manual_record, _startRecording, color: Colors.red),
              if (!_isStreaming && streamKey != null) ...[
                const SizedBox(height: 12),
                _btn('My Recording', Icons.play_circle, _openRecording),
              ],
              const SizedBox(height: 12),
            ],

            if (_isActive('gyroscope') || _isActive('accelerometer')) ...[
              _btn('Send Sensor Data', Icons.sensors, _sendSensorData),
              const SizedBox(height: 12),
            ],

            if (_isActive('location')) ...[
              _btn('Device Info & Location', Icons.location_on, _showDeviceInfo),
              const SizedBox(height: 12),
            ],

            if (_isActive('transaction')) ...[
  _btn('Add Transaction', Icons.add_circle, _addTransaction),
  const SizedBox(height: 12),
  _btn('Transaction History', Icons.history, _showTransactions),
  const SizedBox(height: 12),
],

            if (_services.isEmpty && _status == 'Ready')
              const Center(child: Text('No services active', style: TextStyle(color: Colors.white38, fontSize: 16))),
          ],
        ),
      ),
    );
  }

  Widget _btn(String text, IconData icon, VoidCallback onTap, {Color color = Colors.white}) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF667EEA).withOpacity(0.15),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Text(text, style: TextStyle(color: color, fontSize: 16)),
        ],
      ),
    );
  }
}