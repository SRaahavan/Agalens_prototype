import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:uuid/uuid.dart';
import 'dart:io';
import '../theme.dart';
import '../models/plant_model.dart';
import '../services/plant_classifier.dart';
import '../services/history_service.dart';
import 'plant_detail_screen.dart';

class ResultScreen extends StatefulWidget {
  final String imagePath;
  final List<PlantPrediction> predictions;
  final PlantClassifier classifier;

  const ResultScreen({
    super.key,
    required this.imagePath,
    required this.predictions,
    required this.classifier,
  });

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final HistoryService _historyService = HistoryService();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _autoSave();
  }

  Future<void> _autoSave() async {
    if (widget.predictions.isEmpty) return;
    final record = ScanRecord(
      id: const Uuid().v4(),
      imagePath: widget.imagePath,
      topResult: widget.predictions.first,
      allPredictions: widget.predictions,
      timestamp: DateTime.now(),
    );
    await _historyService.saveScan(record);
    if (mounted) setState(() => _saved = true);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.predictions.isEmpty) {
      return _buildErrorScreen(context);
    }

    final top = widget.predictions.first;
    final info = getPlantInfo(top.className);
    final isHighConfidence = top.confidence >= 0.7;

    return Scaffold(
      backgroundColor: HerbifyTheme.offWhite,
      body: CustomScrollView(
        slivers: [
          _buildSliverHeader(context, top, info, isHighConfidence),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SizedBox(height: 20),
                _buildResultCard(top, info, isHighConfidence),
                const SizedBox(height: 20),
                _buildSimilaritySection(),
                const SizedBox(height: 20),
                _buildQuickInfoCard(info),
                const SizedBox(height: 20),
                _buildUsesCard(info),
                const SizedBox(height: 20),
                _buildActionButtons(context, top, info),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverHeader(BuildContext context, PlantPrediction top, PlantInfo info, bool highConf) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: HerbifyTheme.forestGreen,
      leading: IconButton(
        icon: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        if (_saved)
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bookmark_rounded, color: HerbifyTheme.paleGreen, size: 20),
            ),
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(File(widget.imagePath), fit: BoxFit.cover),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.75),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(info.emoji, style: const TextStyle(fontSize: 28)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: highConf ? HerbifyTheme.leafGreen : HerbifyTheme.goldAccent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          highConf ? '✓ High Confidence' : '⚠ Low Confidence',
                          style: GoogleFonts.lato(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    info.commonName,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    info.scientificName,
                    style: GoogleFonts.lato(
                      fontSize: 14,
                      color: Colors.white70,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(PlantPrediction top, PlantInfo info, bool highConf) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: HerbifyTheme.leafGreen.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.analytics_rounded, color: HerbifyTheme.leafGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'Identification Result',
                style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w700, color: HerbifyTheme.forestGreen),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Match Confidence', style: GoogleFonts.lato(fontSize: 12, color: HerbifyTheme.mutedText)),
                    const SizedBox(height: 6),
                    LinearPercentIndicator(
                      percent: top.confidence.clamp(0.0, 1.0),
                      lineHeight: 10,
                      backgroundColor: HerbifyTheme.mintCream,
                      progressColor: highConf ? HerbifyTheme.leafGreen : HerbifyTheme.goldAccent,
                      barRadius: const Radius.circular(5),
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Text(
                top.confidencePercent,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: highConf ? HerbifyTheme.leafGreen : HerbifyTheme.goldAccent,
                ),
              ),
            ],
          ),
          if (!highConf) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: HerbifyTheme.goldAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: HerbifyTheme.goldAccent.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: HerbifyTheme.goldAccent, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Low confidence — try a clearer image with better lighting.',
                      style: GoogleFonts.lato(fontSize: 12, color: HerbifyTheme.warmBrown),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            info.description,
            style: GoogleFonts.lato(fontSize: 14, color: HerbifyTheme.darkText, height: 1.6),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildSimilaritySection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: HerbifyTheme.leafGreen.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.compare_arrows_rounded, color: HerbifyTheme.leafGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'Similarity to Other Plants',
                style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w700, color: HerbifyTheme.forestGreen),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Top matches ranked by similarity score',
            style: GoogleFonts.lato(fontSize: 12, color: HerbifyTheme.mutedText),
          ),
          const SizedBox(height: 16),
          ...widget.predictions.asMap().entries.map((entry) {
            final i = entry.key;
            final pred = entry.value;
            final info = getPlantInfo(pred.className);
            final isTop = i == 0;
            return _SimilarityRow(
              rank: i + 1,
              name: info.commonName,
              scientific: info.scientificName,
              confidence: pred.confidence,
              emoji: info.emoji,
              isTop: isTop,
            ).animate().fadeIn(duration: 400.ms, delay: (100 * i).ms);
          }),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildQuickInfoCard(PlantInfo info) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: HerbifyTheme.leafGreen.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_rounded, color: HerbifyTheme.leafGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'Plant Details',
                style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w700, color: HerbifyTheme.forestGreen),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _InfoRow(icon: Icons.category_rounded, label: 'Family', value: info.family),
          const SizedBox(height: 12),
          _InfoRow(icon: Icons.location_on_rounded, label: 'Habitat', value: info.habitat),
          const SizedBox(height: 12),
          _InfoRow(
            icon: Icons.eco_rounded,
            label: 'Care Level',
            value: info.careLevel,
            valueColor: info.careLevel == 'Easy' ? HerbifyTheme.midGreen : HerbifyTheme.goldAccent,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 200.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildUsesCard(PlantInfo info) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: HerbifyTheme.leafGreen.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.spa_rounded, color: HerbifyTheme.leafGreen, size: 20),
              const SizedBox(width: 8),
              Text(
                'Medicinal & Other Uses',
                style: GoogleFonts.lato(fontSize: 16, fontWeight: FontWeight.w700, color: HerbifyTheme.forestGreen),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: info.uses.map((use) => _UseChip(use)).toList(),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 300.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildActionButtons(BuildContext context, PlantPrediction top, PlantInfo info) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PlantDetailScreen(
                  prediction: top,
                  plantInfo: info,
                  imagePath: widget.imagePath,
                ),
              ),
            ),
            icon: const Icon(Icons.menu_book_rounded),
            label: const Text('Full Plant Encyclopedia'),
            style: ElevatedButton.styleFrom(
              backgroundColor: HerbifyTheme.forestGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.camera_alt_rounded),
            label: const Text('Scan Another Plant'),
            style: OutlinedButton.styleFrom(
              foregroundColor: HerbifyTheme.leafGreen,
              side: const BorderSide(color: HerbifyTheme.leafGreen, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 500.ms, delay: 400.ms);
  }

  Widget _buildErrorScreen(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline_rounded, size: 64, color: HerbifyTheme.errorRed),
            const SizedBox(height: 16),
            Text('Could not identify plant', style: GoogleFonts.playfairDisplay(fontSize: 20, color: HerbifyTheme.forestGreen)),
            const SizedBox(height: 24),
            ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Try Again')),
          ],
        ),
      ),
    );
  }
}

class _SimilarityRow extends StatelessWidget {
  final int rank;
  final String name;
  final String scientific;
  final double confidence;
  final String emoji;
  final bool isTop;

  const _SimilarityRow({
    required this.rank,
    required this.name,
    required this.scientific,
    required this.confidence,
    required this.emoji,
    required this.isTop,
  });

  @override
  Widget build(BuildContext context) {
    final color = isTop ? HerbifyTheme.leafGreen : HerbifyTheme.midGreen;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isTop ? HerbifyTheme.mintCream : Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isTop ? HerbifyTheme.lightGreen : Colors.transparent,
          width: isTop ? 1.5 : 0,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isTop ? HerbifyTheme.leafGreen : Colors.grey[200],
              shape: BoxShape.circle,
            ),
            child: Text(
              '#$rank',
              style: GoogleFonts.lato(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: isTop ? Colors.white : HerbifyTheme.mutedText,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.lato(fontSize: 13, fontWeight: FontWeight.w700, color: HerbifyTheme.darkText)),
                Text(scientific, style: GoogleFonts.lato(fontSize: 11, color: HerbifyTheme.mutedText, fontStyle: FontStyle.italic)),
                const SizedBox(height: 4),
                LinearPercentIndicator(
                  percent: confidence.clamp(0.0, 1.0),
                  lineHeight: 6,
                  backgroundColor: Colors.grey[200]!,
                  progressColor: color,
                  barRadius: const Radius.circular(3),
                  padding: EdgeInsets.zero,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${(confidence * 100).toStringAsFixed(1)}%',
            style: GoogleFonts.lato(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({required this.icon, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: HerbifyTheme.midGreen),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: GoogleFonts.lato(fontSize: 11, color: HerbifyTheme.mutedText, letterSpacing: 0.3)),
            Text(
              value,
              style: GoogleFonts.lato(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: valueColor ?? HerbifyTheme.darkText,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _UseChip extends StatelessWidget {
  final String label;
  const _UseChip(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: HerbifyTheme.mintCream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: HerbifyTheme.paleGreen),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.spa_rounded, size: 12, color: HerbifyTheme.leafGreen),
          const SizedBox(width: 5),
          Text(label, style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.w600, color: HerbifyTheme.forestGreen)),
        ],
      ),
    );
  }
}
