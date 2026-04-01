import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import '../main.dart';
import '../theme.dart';
import '../services/plant_classifier.dart';
import '../models/plant_model.dart';
import 'result_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  CameraController? _controller;
  final PlantClassifier _classifier = PlantClassifier();
  bool _isCameraReady = false;
  bool _isProcessing = false;
  bool _flashOn = false;
  int _selectedCamera = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initCamera();
    _classifier.loadModel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_controller == null || !_controller!.value.isInitialized) return;
    if (state == AppLifecycleState.inactive) {
      _controller!.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCamera();
    }
  }

  Future<void> _initCamera() async {
    if (cameras.isEmpty) return;
    final camera = cameras[_selectedCamera];
    _controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await _controller!.initialize();
      if (mounted) setState(() => _isCameraReady = true);
    } catch (e) {
      if (mounted) {
        setState(() => _isCameraReady = false);
        _showError('Camera error: ${e.toString()}');
      }
    }
  }

  Future<void> _toggleFlash() async {
    if (_controller == null) return;
    setState(() => _flashOn = !_flashOn);
    await _controller!.setFlashMode(_flashOn ? FlashMode.torch : FlashMode.off);
  }

  Future<void> _switchCamera() async {
    if (cameras.length < 2) return;
    setState(() {
      _isCameraReady = false;
      _selectedCamera = _selectedCamera == 0 ? 1 : 0;
    });
    await _controller?.dispose();
    await _initCamera();
  }

  Future<void> _captureAndClassify() async {
    if (_isProcessing || !_isCameraReady || _controller == null) return;
    setState(() => _isProcessing = true);

    try {
      final photo = await _controller!.takePicture();
      final bytes = await File(photo.path).readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) throw Exception('Cannot decode image');

      final results = await _classifier.classify(image);

      if (mounted) {
        setState(() => _isProcessing = false);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              imagePath: photo.path,
              predictions: results,
              classifier: _classifier,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showError('Failed to analyze: ${e.toString()}');
      }
    }
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
      maxWidth: 1024,
    );
    if (picked == null || !mounted) return;

    setState(() => _isProcessing = true);
    try {
      final bytes = await File(picked.path).readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) throw Exception('Cannot decode image');

      final results = await _classifier.classify(image);

      if (mounted) {
        setState(() => _isProcessing = false);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              imagePath: picked.path,
              predictions: results,
              classifier: _classifier,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isProcessing = false);
        _showError('Failed to analyze: ${e.toString()}');
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: HerbifyTheme.errorRed,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          if (_isCameraReady && _controller != null)
            Positioned.fill(
              child: ClipRRect(
                child: CameraPreview(_controller!),
              ),
            )
          else
            const Center(
              child: CircularProgressIndicator(color: HerbifyTheme.lightGreen),
            ),

          // Overlay gradient top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 180,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                ),
              ),
            ),
          ),

          // Overlay gradient bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 240,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [Colors.black.withOpacity(0.85), Colors.transparent],
                ),
              ),
            ),
          ),

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  _iconButton(Icons.arrow_back_rounded, () => Navigator.pop(context)),
                  const Spacer(),
                  Text(
                    'Scan Plant',
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  _iconButton(
                    _flashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                    _toggleFlash,
                    color: _flashOn ? HerbifyTheme.goldAccent : Colors.white,
                  ),
                ],
              ),
            ),
          ),

          // Focus frame overlay
          Center(
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: HerbifyTheme.lightGreen.withOpacity(0.8), width: 2),
              ),
              child: Stack(
                children: [
                  // Corner accents
                  ..._buildCorners(),
                ],
              ),
            ),
          ),

          // Guide text
          Positioned(
            bottom: 200,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.4),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '🌿  Centre a plant leaf or flower in frame',
                  style: GoogleFonts.lato(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),

          // Bottom controls
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(32, 16, 32, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Gallery button
                    _iconButton(Icons.photo_library_rounded, _pickFromGallery, size: 52),

                    // Capture button
                    GestureDetector(
                      onTap: _captureAndClassify,
                      child: Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: HerbifyTheme.lightGreen, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: HerbifyTheme.lightGreen.withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: _isProcessing
                            ? const Padding(
                                padding: EdgeInsets.all(18),
                                child: CircularProgressIndicator(
                                  color: HerbifyTheme.leafGreen,
                                  strokeWidth: 3,
                                ),
                              )
                            : const Icon(Icons.eco_rounded, color: HerbifyTheme.leafGreen, size: 34),
                      ),
                    ),

                    // Switch camera
                    _iconButton(Icons.flip_camera_ios_rounded, _switchCamera, size: 52),
                  ],
                ),
              ),
            ),
          ),

          // Processing overlay
          if (_isProcessing)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.6),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: HerbifyTheme.leafGreen,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(18),
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Analyzing plant...',
                        style: GoogleFonts.lato(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'AI is identifying the species',
                        style: GoogleFonts.lato(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon, VoidCallback? onTap, {double size = 44, Color color = Colors.white}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Icon(icon, color: color, size: size * 0.42),
      ),
    );
  }

  List<Widget> _buildCorners() {
    const double cornerSize = 28;
    const double thickness = 3;
    const color = HerbifyTheme.lightGreen;

    Widget corner(AlignmentGeometry alignment, {bool flipX = false, bool flipY = false}) {
      return Align(
        alignment: alignment,
        child: Transform.scale(
          scaleX: flipX ? -1 : 1,
          scaleY: flipY ? -1 : 1,
          child: SizedBox(
            width: cornerSize,
            height: cornerSize,
            child: CustomPaint(painter: _CornerPainter(color, thickness)),
          ),
        ),
      );
    }

    return [
      corner(Alignment.topLeft),
      corner(Alignment.topRight, flipX: true),
      corner(Alignment.bottomLeft, flipY: true),
      corner(Alignment.bottomRight, flipX: true, flipY: true),
    ];
  }
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thickness;
  const _CornerPainter(this.color, this.thickness);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const radius = 8.0;
    final path = Path()
      ..moveTo(0, size.height * 0.6)
      ..lineTo(0, radius)
      ..arcToPoint(Offset(radius, 0), radius: const Radius.circular(radius))
      ..lineTo(size.width * 0.6, 0);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
