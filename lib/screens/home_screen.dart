import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'dart:io';
import '../theme.dart';
import '../services/plant_classifier.dart';
import '../services/history_service.dart';
import '../models/plant_model.dart';
import 'result_screen.dart';
import 'camera_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PlantClassifier _classifier = PlantClassifier();
  final HistoryService _historyService = HistoryService();
  bool _isAnalyzing = false;
  int _recentCount = 0;

  @override
  void initState() {
    super.initState();
    _classifier.loadModel();
    _loadRecentCount();
  }

  Future<void> _loadRecentCount() async {
    final history = await _historyService.getHistory();
    if (mounted) setState(() => _recentCount = history.length);
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 90,
      maxWidth: 1024,
    );
    if (picked == null || !mounted) return;

    setState(() => _isAnalyzing = true);

    try {
      final bytes = await File(picked.path).readAsBytes();
      final image = img.decodeImage(bytes);
      if (image == null) throw Exception('Cannot decode image');

      final results = await _classifier.classify(image);

      if (mounted) {
        setState(() => _isAnalyzing = false);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ResultScreen(
              imagePath: picked.path,
              predictions: results,
              classifier: _classifier,
            ),
          ),
        ).then((_) => _loadRecentCount());
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showError('Failed to analyze image: ${e.toString()}');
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
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HerbifyTheme.offWhite,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 28),
                _buildHeroCard(context),
                const SizedBox(height: 24),
                _buildActionCards(context),
                const SizedBox(height: 28),
                _buildStatsRow(),
                const SizedBox(height: 28),
                _buildPlantFacts(),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 0,
      floating: true,
      backgroundColor: HerbifyTheme.offWhite,
      elevation: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: HerbifyTheme.leafGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.eco_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 10),
          Text(
            'Herbify',
            style: GoogleFonts.playfairDisplay(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: HerbifyTheme.forestGreen,
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.info_outline_rounded, color: HerbifyTheme.mutedText),
          onPressed: _showAbout,
        ),
      ],
    );
  }

  Widget _buildHeroCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [HerbifyTheme.forestGreen, HerbifyTheme.leafGreen],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: HerbifyTheme.forestGreen.withOpacity(0.3),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(
            top: -20,
            right: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: 60,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.04),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Container(
                //   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                //   decoration: BoxDecoration(
                //     color: Colors.white.withOpacity(0.15),
                //     borderRadius: BorderRadius.circular(20),
                //   ),
                //   child: Text(
                //     'AI-Powered Plant ID',
                //     style: GoogleFonts.lato(
                //       fontSize: 12,
                //       fontWeight: FontWeight.w600,
                //       color: HerbifyTheme.paleGreen,
                //       letterSpacing: 0.5,
                //     ),
                //   ),
                // ),
                const SizedBox(height: 16),
                Text(
                  'Identify any\nplant instantly',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Point your camera or upload a photo to discover plants, their medicinal uses, and more.',
                  style: GoogleFonts.lato(
                    fontSize: 13,
                    color: HerbifyTheme.paleGreen,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CameraScreen()),
                        ).then((_) => _loadRecentCount()),
                        icon: const Icon(Icons.camera_alt_rounded, size: 18),
                        label: const Text('Scan Now'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: HerbifyTheme.leafGreen,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(50),
                          ),
                          textStyle: GoogleFonts.lato(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: _isAnalyzing ? null : _pickFromGallery,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(50),
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: _isAnalyzing
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.photo_library_rounded,
                                      color: Colors.white, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Gallery',
                                    style: GoogleFonts.lato(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildActionCards(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            icon: Icons.camera_alt_rounded,
            title: 'Live Camera',
            subtitle: 'Real-time scan',
            color: HerbifyTheme.leafGreen,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CameraScreen()),
            ).then((_) => _loadRecentCount()),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _ActionCard(
            icon: Icons.upload_rounded,
            title: 'Upload Photo',
            subtitle: 'From gallery',
            color: HerbifyTheme.midGreen,
            onTap: _isAnalyzing ? null : _pickFromGallery,
            isLoading: _isAnalyzing,
          ),
        ),
      ],
    ).animate().fadeIn(duration: 600.ms, delay: 100.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        _StatCard(
          value: '91',
          label: 'Plant Species',
          icon: Icons.local_florist_rounded,
          color: HerbifyTheme.leafGreen,
        ),
        // const SizedBox(width: 12),
        // _StatCard(
        //   value: _recentCount.toString(),
        //   label: 'Scans Done',
        //   icon: Icons.history_rounded,
        //   color: HerbifyTheme.midGreen,
        // ),
        // const SizedBox(width: 12),
        // _StatCard(
        //   value: '94%',
        //   label: 'Accuracy',
        //   icon: Icons.verified_rounded,
        //   color: HerbifyTheme.forestGreen,
        // ),
      ],
    ).animate().fadeIn(duration: 600.ms, delay: 200.ms);
  }

  Widget _buildPlantFacts() {
    final facts = [
      {'emoji': '🌿', 'fact': 'Neem is called "village pharmacy" — every part has medicinal uses.'},
      {'emoji': '🌺', 'fact': 'Hibiscus tea can help lower blood pressure naturally.'},
      {'emoji': '🌱', 'fact': 'Tulsi (Holy Basil) is an adaptogen, reducing stress hormones.'},
      {'emoji': '💛', 'fact': 'Turmeric\'s curcumin is as potent as many anti-inflammatory drugs.'},
      {'emoji': '🌳', 'fact': 'Moringa has 7x more vitamin C than oranges and 4x more calcium than milk.'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Did You Know?',
          style: GoogleFonts.playfairDisplay(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: HerbifyTheme.forestGreen,
          ),
        ),
        const SizedBox(height: 14),
        ...facts.map((f) => _FactItem(emoji: f['emoji']!, fact: f['fact']!)),
      ],
    ).animate().fadeIn(duration: 600.ms, delay: 300.ms);
  }

  void _showAbout() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: HerbifyTheme.leafGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.eco_rounded, color: Colors.white, size: 34),
            ),
            const SizedBox(height: 16),
            Text('Herbify', style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.w700, color: HerbifyTheme.forestGreen)),
            const SizedBox(height: 8),
            Text(
              'AI-powered plant identification using MobileNetV2 trained on 91 medicinal plant species.',
              style: GoogleFonts.lato(fontSize: 14, color: HerbifyTheme.mutedText, height: 1.6),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback? onTap;
  final bool isLoading;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: isLoading
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: CircularProgressIndicator(color: color, strokeWidth: 2),
                      ),
                    )
                  : Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 14),
            Text(title, style: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.w700, color: HerbifyTheme.darkText)),
            const SizedBox(height: 2),
            Text(subtitle, style: GoogleFonts.lato(fontSize: 12, color: HerbifyTheme.mutedText)),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  const _StatCard({required this.value, required this.label, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value, style: GoogleFonts.playfairDisplay(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.lato(fontSize: 10, color: HerbifyTheme.mutedText), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _FactItem extends StatelessWidget {
  final String emoji;
  final String fact;

  const _FactItem({required this.emoji, required this.fact});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HerbifyTheme.mintCream),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              fact,
              style: GoogleFonts.lato(fontSize: 13, color: HerbifyTheme.darkText, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}
