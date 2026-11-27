import 'dart:io';

import 'package:flutter/material.dart';

import 'package:nutriscan/core/theme/app_colors.dart';

/// Shows a photo and, when [box] is given (fractions 0..1), draws the
/// detected nutrition-table bounding box on top of it.
/// Today [box] is always null because YOLOv11 is not connected.
class DetectionImageView extends StatefulWidget {
  const DetectionImageView({super.key, required this.imagePath, this.box});

  final String imagePath;
  final Rect? box;

  @override
  State<DetectionImageView> createState() => _DetectionImageViewState();
}

class _DetectionImageViewState extends State<DetectionImageView> {
  Size? _imageSize;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  @override
  void initState() {
    super.initState();
    _stream = FileImage(File(widget.imagePath))
        .resolve(const ImageConfiguration());
    _listener = ImageStreamListener((info, _) {
      if (!mounted) return;
      setState(() {
        _imageSize = Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        );
      });
    });
    _stream!.addListener(_listener!);
  }

  @override
  void dispose() {
    if (_listener != null) _stream?.removeListener(_listener!);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.box;
    final size = _imageSize;

    return Stack(
      fit: StackFit.expand,
      children: [
        Image.file(
          File(widget.imagePath),
          fit: BoxFit.contain,
          errorBuilder: (context, error, stack) => const Center(
            child: Icon(Icons.broken_image_outlined,
                size: 48, color: AppColors.textSecondary),
          ),
        ),
        if (box != null && size != null)
          Positioned.fill(
            child: CustomPaint(painter: _BoxPainter(box: box, imageSize: size)),
          ),
      ],
    );
  }
}

class _BoxPainter extends CustomPainter {
  const _BoxPainter({required this.box, required this.imageSize});

  final Rect box;
  final Size imageSize;

  @override
  void paint(Canvas canvas, Size size) {
    final fitted = applyBoxFit(BoxFit.contain, imageSize, size);
    final area = Alignment.center.inscribe(fitted.destination, Offset.zero & size);
    final rect = Rect.fromLTRB(
      area.left + box.left * area.width,
      area.top + box.top * area.height,
      area.left + box.right * area.width,
      area.top + box.bottom * area.height,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _BoxPainter oldDelegate) {
    return oldDelegate.box != box || oldDelegate.imageSize != imageSize;
  }
}