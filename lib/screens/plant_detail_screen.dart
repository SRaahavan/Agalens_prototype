import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:io';
import '../theme.dart';
import '../models/plant_model.dart';

class PlantDetailScreen extends StatelessWidget {
  final PlantPrediction prediction;
  final PlantInfo plantInfo;
  final String imagePath;

  const PlantDetailScreen({
    super.key,
    required this.prediction,
    required this.plantInfo,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HerbifyTheme.offWhite,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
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
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(File(imagePath), fit: BoxFit.cover),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withOpacity(0.8)],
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
                        Text(plantInfo.emoji, style: const TextStyle(fontSize: 36)),
                        const SizedBox(height: 4),
                        Text(
                          plantInfo.commonName,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          plantInfo.scientificName,
                          style: GoogleFonts.lato(
                            fontSize: 15,
                            color: Colors.white70,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: HerbifyTheme.leafGreen.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            plantInfo.family,
                            style: GoogleFonts.lato(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _SectionCard(
                  icon: Icons.description_rounded,
                  title: 'About This Plant',
                  child: Text(
                    plantInfo.description,
                    style: GoogleFonts.lato(fontSize: 15, color: HerbifyTheme.darkText, height: 1.7),
                  ),
                  delay: 0,
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  icon: Icons.spa_rounded,
                  title: 'Medicinal & Cultural Uses',
                  child: Column(
                    children: plantInfo.uses.asMap().entries.map((e) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: HerbifyTheme.mintCream,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '${e.key + 1}',
                                style: GoogleFonts.lato(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: HerbifyTheme.leafGreen,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                e.value,
                                style: GoogleFonts.lato(
                                  fontSize: 14,
                                  color: HerbifyTheme.darkText,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  delay: 100,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _SectionCard(
                        icon: Icons.location_on_rounded,
                        title: 'Habitat',
                        child: Text(
                          plantInfo.habitat,
                          style: GoogleFonts.lato(fontSize: 13, color: HerbifyTheme.darkText, height: 1.5),
                        ),
                        delay: 200,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: _SectionCard(
                        icon: Icons.eco_rounded,
                        title: 'Care Level',
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: plantInfo.careLevel == 'Easy'
                                    ? HerbifyTheme.mintCream
                                    : HerbifyTheme.goldAccent.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                plantInfo.careLevel,
                                style: GoogleFonts.lato(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: plantInfo.careLevel == 'Easy'
                                      ? HerbifyTheme.leafGreen
                                      : HerbifyTheme.goldAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        delay: 200,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  icon: Icons.analytics_rounded,
                  title: 'AI Confidence Score',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Match probability',
                            style: GoogleFonts.lato(fontSize: 13, color: HerbifyTheme.mutedText),
                          ),
                          Text(
                            prediction.confidencePercent,
                            style: GoogleFonts.playfairDisplay(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: HerbifyTheme.leafGreen,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: prediction.confidence.clamp(0.0, 1.0),
                          backgroundColor: HerbifyTheme.mintCream,
                          valueColor: const AlwaysStoppedAnimation<Color>(HerbifyTheme.leafGreen),
                          minHeight: 10,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Trained on 6,201 images across 91 plant species using MobileNetV2 transfer learning.',
                        style: GoogleFonts.lato(fontSize: 12, color: HerbifyTheme.mutedText, height: 1.4),
                      ),
                    ],
                  ),
                  delay: 300,
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  final int delay;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.child,
    required this.delay,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: HerbifyTheme.leafGreen.withOpacity(0.07),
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
              Icon(icon, color: HerbifyTheme.leafGreen, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.lato(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: HerbifyTheme.forestGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: delay.ms).slideY(begin: 0.05, end: 0);
  }
}
