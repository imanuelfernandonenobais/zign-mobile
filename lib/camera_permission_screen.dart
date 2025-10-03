import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

// -- MAIN WIDGET --
class LivenessScreen extends StatefulWidget {
  const LivenessScreen({super.key});

  @override
  State<LivenessScreen> createState() => _LivenessScreenState();
}

class _LivenessScreenState extends State<LivenessScreen> {
  // --- State Variables ---
  bool _isPermissionGranted = false;
  List<CameraDescription>? _cameras;
  String? _livenessSessionId;
  bool? _isLivenessSuccessful;

  // -- LIFECYCLE METHODS --
  @override
  void initState() {
    super.initState();
    // Memulai alur: cek izin, lalu dapatkan kamera
    _checkAndRequestCameraPermission();
  }

  // -- PERMISSION UTILITIES --
  Future<void> _checkAndRequestCameraPermission() async {
    final status = await Permission.camera.status;
    if (status.isGranted) {
      // Jika izin sudah ada, langsung dapatkan daftar kamera
      await _getAvailableCameras();
      setState(() => _isPermissionGranted = true);
    } else {
      // Jika belum, tampilkan dialog permintaan
      if (mounted) _showPermissionRequestDialog();
    }
  }

  Future<void> _getAvailableCameras() async {
    try {
      _cameras = await availableCameras();
    } on CameraException catch (e) {
      debugPrint('Error fetching cameras: ${e.code}, ${e.description}');
    }
  }

  Future<void> _handlePermissionRequest() async {
    final status = await Permission.camera.request();
    if (!mounted) return;

    if (status.isGranted) {
      await _getAvailableCameras();
      setState(() => _isPermissionGranted = true);
    } else {
      _showPermissionRejectedSheet();
    }
  }

  // -- UI & LOGIC HELPERS --

  /// Mengatur ulang state untuk mencoba lagi proses liveness
  void _retryLivenessDetection() {
    setState(() {
      _livenessSessionId = null;
      _isLivenessSuccessful = null;
    });
  }

  /// Widget yang ditampilkan setelah proses liveness selesai
  Widget _buildResultWidget() {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _isLivenessSuccessful == true ? 'Verifikasi Berhasil' : 'Verifikasi Gagal',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: _isLivenessSuccessful == true ? Colors.green : Colors.red,
            ),
          ),
          const SizedBox(height: 12),
          if (_livenessSessionId != null)
            Text("Session ID: $_livenessSessionId", textAlign: TextAlign.center),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Coba Lagi'),
            onPressed: _retryLivenessDetection,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
          )
        ],
      ),
    );
  }

  // /// Widget utama yang menentukan apa yang harus ditampilkan
  // Widget _buildBody() {
  //   // Jika izin belum diberikan, tampilkan loading atau pesan
  //   if (!_isPermissionGranted) {
  //     return const Center(
  //         child:
  //         Text("Menunggu izin kamera..."));
  //   }
  //   // Jika sesi liveness sudah selesai, tampilkan hasil
  //   if (_livenessSessionId != null) {
  //     return _buildResultWidget();
  //   }
  //   // Jika tidak, mulai proses liveness detection
  //   return _buildLivenessDetection();
  // }

  // -- MAIN BUILD METHOD --
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Wajah'),
      ),
      //body: _buildBody(),
    );
  }

  // -- DIALOGS & SHEETS (Logika dari kode sebelumnya) --
  void _showPermissionRequestDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
        child: Dialog(
          backgroundColor: Colors.grey.shade800.withOpacity(0.6),
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: _buildDialogForPermissionRequest(context),
        ),
      ),
    );
  }

  Widget _buildDialogForPermissionRequest(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Izinkan Akses Kamera",
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white)),
          const SizedBox(height: 10),
          const Text(
              "Kami memerlukan akses kamera untuk melakukan verifikasi liveness.",
              style: TextStyle(fontSize: 14, color: Colors.white70)),
          const SizedBox(height: 34),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _handlePermissionRequest();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.9),
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100)),
            ),
            child: const Text("Aktifkan Kamera"),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              if (Navigator.canPop(context)) Navigator.pop(context);
            },
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
            ),
            child: const Text("Batal"),
          )
        ],
      ),
    );
  }

  void _showPermissionRejectedSheet() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.no_photography, size: 80, color: Colors.grey),
              const SizedBox(height: 16),
              const Text("Akses Kamera Ditolak",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text(
                  "Izinkan akses kamera melalui pengaturan perangkat Anda untuk melanjutkan.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.black54)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.pop(context);
                  openAppSettings();
                },
                style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50)),
                label: const Text("Buka Pengaturan"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}