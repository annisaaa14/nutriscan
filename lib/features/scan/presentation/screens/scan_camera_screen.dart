import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import 'package:nutriscan/core/constants/app_dimensions.dart';
import 'package:nutriscan/core/routing/app_routes.dart';
import 'package:nutriscan/core/theme/app_colors.dart';
import 'package:nutriscan/features/scan/presentation/providers/scan_providers.dart';
import 'package:nutriscan/shared/widgets/scan_frame_painter.dart';

/// Live rear-camera screen: the primary scanning experience.
class ScanCameraScreen extends ConsumerStatefulWidget {
  const ScanCameraScreen({super.key});

  @override
  ConsumerState<ScanCameraScreen> createState() => _ScanCameraScreenState();
}

class _ScanCameraScreenState extends ConsumerState<ScanCameraScreen>
    with WidgetsBindingObserver {
  CameraController? _controller;
  String? _problem;
  bool _initializing = true;
  bool _capturing = false;
  bool _flashOn = false;
  bool _flashSupported = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      _controller = null;
      controller.dispose();
      if (mounted) setState(() {});
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    if (!mounted) return;
    setState(() {
      _initializing = true;
      _problem = null;
    });

    final old = _controller;
    _controller = null;
    await old?.dispose();

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        _fail('Kamera tidak ditemukan di perangkat ini. Anda tetap dapat '
            'memilih foto dari galeri.');
        return;
      }
      final camera = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();

      var flashOk = true;
      try {
        await controller.setFlashMode(FlashMode.off);
      } catch (_) {
        flashOk = false;
      }

      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _flashSupported = flashOk;
        _flashOn = false;
        _initializing = false;
      });
    } on CameraException catch (e) {
      switch (e.code) {
        case 'CameraAccessDenied':
        case 'CameraAccessDeniedWithoutPrompt':
          _fail('Izin kamera diperlukan untuk memotret label gizi. Jika '
              'permintaan izin tidak muncul, buka Pengaturan Android > '
              'Aplikasi > NutriScan > Izin, lalu aktifkan Kamera.');
        case 'CameraAccessRestricted':
          _fail('Akses kamera dibatasi di perangkat ini.');
        default:
          _fail('Kamera tidak dapat dijalankan (${e.code}).');
      }
    } catch (_) {
      _fail('Kamera tidak dapat dijalankan.');
    }
  }

  void _fail(String message) {
    if (!mounted) return;
    setState(() {
      _problem = message;
      _initializing = false;
    });
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null ||
        !controller.value.isInitialized ||
        controller.value.isTakingPicture ||
        _capturing) {
      return;
    }
    setState(() => _capturing = true);
    try {
      final file = await controller.takePicture();
      if (!mounted) return;
      ref.read(scanSessionProvider.notifier).startWithImage(file.path);
      await context.push(AppRoutes.scanPreview);
    } on CameraException {
      _snack('Gagal mengambil foto. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _capturing = false);
    }
  }

  Future<void> _toggleFlash() async {
    final controller = _controller;
    if (controller == null) return;
    final next = !_flashOn;
    try {
      await controller.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _flashOn = next);
    } catch (_) {
      if (mounted) setState(() => _flashSupported = false);
      _snack('Lampu kilat tidak didukung oleh kamera ini.');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 95,
      );
      if (picked == null || !mounted) return;
      ref.read(scanSessionProvider.notifier).startWithImage(picked.path);
      await context.push(AppRoutes.scanPreview);
    } catch (_) {
      _snack('Tidak dapat membuka galeri.');
    }
  }

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _close();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final controller = _controller;

    if (_initializing) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (_problem != null ||
        controller == null ||
        !controller.value.isInitialized) {
      return _ProblemView(
        message: _problem ?? 'Kamera tidak tersedia.',
        onRetry: _initCamera,
        onGallery: _pickFromGallery,
        onClose: _close,
      );
    }

    final previewSize = controller.value.previewSize!;
    final width = MediaQuery.of(context).size.width;

    return Stack(
      fit: StackFit.expand,
      children: [
        ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: previewSize.height,
              height: previewSize.width,
              child: CameraPreview(controller),
            ),
          ),
        ),
        IgnorePointer(
          child: Center(
            child: SizedBox(
              width: width * 0.82,
              height: width * 1.0,
              child: const CustomPaint(
                painter: ScanFramePainter(color: Colors.white),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 4,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    _RoundIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Tutup',
                      onPressed: _close,
                    ),
                    const Spacer(),
                    if (_flashSupported)
                      _RoundIconButton(
                        icon: _flashOn
                            ? Icons.flash_on_rounded
                            : Icons.flash_off_rounded,
                        tooltip: _flashOn
                            ? 'Matikan lampu kilat'
                            : 'Nyalakan lampu kilat',
                        onPressed: _toggleFlash,
                      ),
                  ],
                ),
              ),
              Container(
                margin: const EdgeInsets.only(top: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Text(
                  'Posisikan tabel informasi nilai gizi di dalam bingkai',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _LabeledButton(
                      icon: Icons.photo_library_rounded,
                      label: 'Galeri',
                      onPressed: _pickFromGallery,
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _CaptureButton(busy: _capturing, onPressed: _capture),
                        const SizedBox(height: 6),
                        const Text(
                          'Ambil Foto',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(width: 64),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProblemView extends StatelessWidget {
  const _ProblemView({
    required this.message,
    required this.onRetry,
    required this.onGallery,
    required this.onClose,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback onGallery;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: _RoundIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Tutup',
                onPressed: onClose,
              ),
            ),
            const Spacer(),
            const Icon(Icons.no_photography_outlined,
                size: 56, color: Colors.white70),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Kamera Tidak Tersedia',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, height: 1.4),
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm + 4),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onGallery,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                ),
                icon: const Icon(Icons.photo_library_rounded),
                label: const Text('Pilih dari Galeri'),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: Colors.black.withValues(alpha: 0.45),
        foregroundColor: Colors.white,
      ),
      icon: Icon(icon),
    );
  }
}

class _LabeledButton extends StatelessWidget {
  const _LabeledButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 64,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: label,
            onPressed: onPressed,
            iconSize: 26,
            style: IconButton.styleFrom(
              backgroundColor: Colors.black.withValues(alpha: 0.45),
              foregroundColor: Colors.white,
              minimumSize: const Size(52, 52),
            ),
            icon: Icon(icon),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(color: Colors.white, fontSize: 12)),
        ],
      ),
    );
  }
}

class _CaptureButton extends StatelessWidget {
  const _CaptureButton({required this.busy, required this.onPressed});

  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Ambil Foto',
      child: GestureDetector(
        onTap: busy ? null : onPressed,
        child: Container(
          width: 80,
          height: 80,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 4),
          ),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: busy ? AppColors.mutedGreen : Colors.white,
            ),
            child: busy
                ? const Padding(
                    padding: EdgeInsets.all(22),
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: Colors.white,
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}