import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import '../theme.dart';
import '../services/history_service.dart';
import '../models/plant_model.dart';
import 'plant_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final HistoryService _historyService = HistoryService();
  List<ScanRecord> _history = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);
    final history = await _historyService.getHistory();
    if (mounted) {
      setState(() {
        _history = history;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteRecord(ScanRecord record) async {
    await _historyService.deleteScan(record.id);
    if (mounted) {
      setState(() => _history.removeWhere((r) => r.id == record.id));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Scan deleted'),
          backgroundColor: HerbifyTheme.leafGreen,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  Future<void> _clearAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Clear History', style: GoogleFonts.playfairDisplay(color: HerbifyTheme.forestGreen)),
        content: Text('Delete all scan records?', style: GoogleFonts.lato()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel', style: GoogleFonts.lato(color: HerbifyTheme.mutedText)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: HerbifyTheme.errorRed),
            child: Text('Clear All', style: GoogleFonts.lato()),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _historyService.clearAll();
      if (mounted) setState(() => _history = []);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HerbifyTheme.offWhite,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            floating: true,
            backgroundColor: HerbifyTheme.offWhite,
            elevation: 0,
            title: Text(
              'Scan History',
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: HerbifyTheme.forestGreen,
              ),
            ),
            centerTitle: true,
            actions: [
              if (_history.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded, color: HerbifyTheme.mutedText),
                  onPressed: _clearAll,
                ),
            ],
          ),
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(
                child: CircularProgressIndicator(color: HerbifyTheme.leafGreen),
              ),
            )
          else if (_history.isEmpty)
            SliverFillRemaining(
              child: _buildEmptyState(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final record = _history[index];
                    return _HistoryCard(
                      record: record,
                      onDelete: () => _deleteRecord(record),
                      onTap: () {
                        final info = getPlantInfo(record.topResult.className);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PlantDetailScreen(
                              prediction: record.topResult,
                              plantInfo: info,
                              imagePath: record.imagePath,
                            ),
                          ),
                        );
                      },
                    ).animate().fadeIn(duration: 400.ms, delay: (50 * index).ms);
                  },
                  childCount: _history.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: HerbifyTheme.mintCream,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.eco_rounded, size: 50, color: HerbifyTheme.leafGreen),
          ),
          const SizedBox(height: 20),
          Text(
            'No scans yet',
            style: GoogleFonts.playfairDisplay(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: HerbifyTheme.forestGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan your first plant to see\nyour history here',
            style: GoogleFonts.lato(
              fontSize: 14,
              color: HerbifyTheme.mutedText,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final ScanRecord record;
  final VoidCallback onDelete;
  final VoidCallback onTap;

  const _HistoryCard({
    required this.record,
    required this.onDelete,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final info = getPlantInfo(record.topResult.className);
    final dateStr = DateFormat('MMM d, y • h:mm a').format(record.timestamp);
    final imageExists = File(record.imagePath).existsSync();

    return Dismissible(
      key: Key(record.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: HerbifyTheme.errorRed,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: HerbifyTheme.leafGreen.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Image thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: imageExists
                    ? Image.file(
                        File(record.imagePath),
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                      )
                    : Container(
                        width: 72,
                        height: 72,
                        color: HerbifyTheme.mintCream,
                        child: Center(
                          child: Text(info.emoji, style: const TextStyle(fontSize: 28)),
                        ),
                      ),
              ),
              const SizedBox(width: 14),
              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.commonName,
                      style: GoogleFonts.lato(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: HerbifyTheme.darkText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      info.scientificName,
                      style: GoogleFonts.lato(
                        fontSize: 12,
                        color: HerbifyTheme.mutedText,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: HerbifyTheme.mintCream,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            record.topResult.confidencePercent,
                            style: GoogleFonts.lato(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: HerbifyTheme.leafGreen,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          dateStr,
                          style: GoogleFonts.lato(fontSize: 11, color: HerbifyTheme.mutedText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: HerbifyTheme.mutedText),
            ],
          ),
        ),
      ),
    );
  }
}
