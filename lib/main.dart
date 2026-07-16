import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shake Detector',
      theme: ThemeData(useMaterial3: true),
      home: const ShakeDetectorPage(),
    );
  }
}

class ShakeDetectorPage extends StatefulWidget {
  const ShakeDetectorPage({super.key});

  @override
  State<ShakeDetectorPage> createState() => _ShakeDetectorPageState();
}

class _ShakeDetectorPageState extends State<ShakeDetectorPage> {
  static const double shakeThreshold = 4.0;

  StreamSubscription<UserAccelerometerEvent>? accelerometerSubscription;
  Timer? resetTimer;

  double x = 0;
  double y = 0;
  double z = 0;

  bool isShaking = false;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    startSensor();
  }

  void startSensor() {
    accelerometerSubscription = userAccelerometerEventStream().listen(
      (UserAccelerometerEvent event) {
        if (!mounted) return;

        final bool shakeDetected =
            event.x.abs() > shakeThreshold ||
            event.y.abs() > shakeThreshold ||
            event.z.abs() > shakeThreshold;

        setState(() {
          x = event.x;
          y = event.y;
          z = event.z;

          if (shakeDetected) {
            isShaking = true;
          }
        });

        if (shakeDetected) {
          resetTimer?.cancel();

          resetTimer = Timer(const Duration(milliseconds: 700), () {
            if (!mounted) return;

            setState(() {
              isShaking = false;
            });
          });
        }
      },
      onError: (Object error) {
        if (!mounted) return;

        setState(() {
          errorMessage = 'Sensor tidak dapat dibaca: $error';
        });
      },
    );
  }

  @override
  void dispose() {
    accelerometerSubscription?.cancel();
    resetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color screenColor = isShaking ? Colors.red : Colors.green;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shake Detector'),
        centerTitle: true,
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: double.infinity,
        height: double.infinity,
        color: screenColor,
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isShaking ? Icons.vibration : Icons.phone_android,
                    size: 110,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isShaking ? 'Goyangan Terdeteksi!' : 'Goyangkan Smartphone',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isShaking
                        ? 'Warna layar berubah menjadi merah'
                        : 'Warna layar akan berubah ketika HP digoyangkan',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  const SizedBox(height: 32),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Colors.white54),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Nilai Accelerometer',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'X : ${x.toStringAsFixed(2)}',
                          style: sensorTextStyle,
                        ),
                        Text(
                          'Y : ${y.toStringAsFixed(2)}',
                          style: sensorTextStyle,
                        ),
                        Text(
                          'Z : ${z.toStringAsFixed(2)}',
                          style: sensorTextStyle,
                        ),
                      ],
                    ),
                  ),
                  if (errorMessage.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const TextStyle sensorTextStyle = TextStyle(
  fontSize: 21,
  fontWeight: FontWeight.w600,
  color: Colors.white,
  height: 1.5,
);
