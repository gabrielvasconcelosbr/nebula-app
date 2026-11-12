import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/trails_data.dart';
import '../models/trail.dart';
import '../services/trail_progress_store.dart';
import '../styles.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/profile_header.dart';
import '../widgets/trail_widgets.dart';
import 'trail_detail_screen.dart';

const double _listLeft = 24;
const double _listRight = 16;

class TrailsScreen extends StatefulWidget {
  const TrailsScreen({super.key});

  @override
  State<TrailsScreen> createState() => _TrailsScreenState();
}

class _TrailsScreenState extends State<TrailsScreen> {
  @override
  void initState() {
    super.initState();
    TrailProgressStore.instance.ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) navigateToTab(context, 0);
      },
      child: Scaffold(
        backgroundColor: Styles.bgBlack,
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: ProfileTopBar(
                  title: 'Trilhas',
                  onBack: () => navigateToTab(context, 0),
                ),
              ),
              const SizedBox(height: 35),
              Expanded(
                child: ListenableBuilder(
                  listenable: TrailProgressStore.instance,
                  builder: (context, child) {
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(_listLeft, 0, _listRight, 24),
                      itemCount: trails.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 40),
                      itemBuilder: (context, index) {
                        return _TrailCard(trail: trails[index]);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrailCard extends StatelessWidget {
  final Trail trail;

  const _TrailCard({required this.trail});

  @override
  Widget build(BuildContext context) {
    final store = TrailProgressStore.instance;
    final available =
        MediaQuery.of(context).size.width - _listLeft - _listRight;
    final tileWidth = math.min(114.0, available * 0.36);
    final progress = store.progress(trail);
    final completed = store.isCompleted(trail);

    final String label;
    if (completed) {
      label = 'Concluída';
    } else if (store.isStarted(trail.id)) {
      label = 'Continuar';
    } else {
      label = 'Começar';
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => TrailDetailScreen(trail: trail),
          ),
        );
      },
      child: SizedBox(
        height: 108,
        child: Row(
          children: [
            TrailImage(trail: trail, width: tileWidth),
            const SizedBox(width: 3),
            Expanded(
              child: Container(
                height: 108,
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 22),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F1F1F),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Styles.purpleLight, width: 0.65),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        trail.listTitle,
                        maxLines: 1,
                        style: GoogleFonts.poppins(
                          color: Styles.whitePrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        trail.subtitle,
                        maxLines: 1,
                        style: GoogleFonts.poppins(
                          color: Styles.graySecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w300,
                        ),
                      ),
                    ),
                    const Spacer(),
                    TrailProgressBar(progress: progress),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        color: Styles.purplePrimary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}