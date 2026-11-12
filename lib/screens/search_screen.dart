import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../data/search_data.dart';
import '../models/trail.dart';
import '../services/catalog_search.dart';
import '../styles.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/profile_header.dart';
import '../widgets/trail_widgets.dart';
import 'trail_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  int _topicIndex = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String get _query => _controller.text.trim();

  void _openTrail(Trail trail) {
    FocusScope.of(context).unfocus();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TrailDetailScreen(trail: trail),
      ),
    );
  }

  void _searchFor(String text) {
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );

    FocusScope.of(context).unfocus();
    setState(() {});
  }

  void _clear() {
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) navigateToTab(context, 0);
      },
      child: Scaffold(
        backgroundColor: Styles.bgBlack,
        bottomNavigationBar:
            keyboardOpen ? null : const AppBottomNav(currentIndex: 1),
        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 36),
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 8),
                child: ProfileTopBar(
                  title: 'Pesquisar',
                  onBack: () => navigateToTab(context, 0),
                ),
              ),
              const SizedBox(height: 18),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 42),
                child: Divider(height: 1, thickness: 1, color: Styles.bgGray),
              ),
              const SizedBox(height: 22),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 44),
                child: _buildSearchField(),
              ),
              const SizedBox(height: 23),
              Expanded(
                child: CatalogSearch.isSearchable(_query)
                    ? _buildResults()
                    : _buildBrowse(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFF272727),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const SizedBox(width: 11),
          const Icon(Icons.search, color: Styles.whitePrimary, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              cursorColor: Styles.purpleLight,
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 16,
                fontWeight: FontWeight.w300,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                hintText: 'Busque seus cursos e trilhas',
                hintStyle: GoogleFonts.poppins(
                  color: Styles.grayDark,
                  fontSize: 16,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            IconButton(
              onPressed: _clear,
              icon: const Icon(Icons.close, size: 18),
              color: Styles.graySecondary,
              tooltip: 'Limpar',
            )
          else
            const SizedBox(width: 11),
        ],
      ),
    );
  }

  Widget _buildBrowse() {
    final topic = searchTopics[_topicIndex];

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int i = 0; i < searchTopics.length; i++)
                _TopicChip(
                  label: searchTopics[i].label,
                  selected: i == _topicIndex,
                  onTap: () => setState(() => _topicIndex = i),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: _buildSectionLabel('Categorias'),
        ),
        const SizedBox(height: 11),
        for (final category in topic.categories)
          _CategoryRow(label: category, onTap: () => _searchFor(category)),
      ],
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        color: Styles.purplePrimary,
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildResults() {
    final trailHits = CatalogSearch.searchTrails(_query);
    final lessonHits = CatalogSearch.searchLessons(_query);

    if (trailHits.isEmpty && lessonHits.isEmpty) return _buildEmpty();

    return ListView(
      padding: const EdgeInsets.fromLTRB(28, 0, 28, 24),
      children: [
        if (trailHits.isNotEmpty) ...[
          _buildSectionLabel('Trilhas'),
          const SizedBox(height: 8),
          for (final trail in trailHits) _buildTrailResult(trail),
        ],
        if (lessonHits.isNotEmpty) ...[
          const SizedBox(height: 18),
          _buildSectionLabel('Aulas'),
          const SizedBox(height: 4),
          for (final hit in lessonHits) _buildLessonResult(hit),
        ],
      ],
    );
  }

  Widget _buildTrailResult(Trail trail) {
    return InkWell(
      onTap: () => _openTrail(trail),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            TrailImage(trail: trail, width: 64, height: 60),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trail.listTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    trail.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Styles.graySecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Styles.whitePrimary,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonResult(LessonHit hit) {
    return InkWell(
      onTap: () => _openTrail(hit.trail),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            const Icon(
              Icons.play_arrow_rounded,
              color: Styles.whitePrimary,
              size: 24,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hit.lesson.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Styles.whitePrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    hit.trail.title,
                    style: GoogleFonts.poppins(
                      color: Styles.purplePrimary,
                      fontSize: 11,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Styles.graySecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Nenhum resultado para “$_query”',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Styles.whitePrimary,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tente outro termo ou escolha uma categoria.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Styles.graySecondary,
                fontSize: 12,
                fontWeight: FontWeight.w300,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopicChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TopicChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 33,
        constraints: const BoxConstraints(minWidth: 76),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.5),
          gradient: selected
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Styles.purpleLight, Styles.purplePrimary],
                )
              : null,
          border: selected
              ? null
              : Border.all(color: const Color(0xFF6C6C6C), width: 1.5),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: selected ? Styles.whitePrimary : Styles.graySecondary,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _CategoryRow({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 44,
        child: Padding(
          padding: const EdgeInsets.only(left: 31, right: 28),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.poppins(
                    color: Styles.whitePrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: Styles.whitePrimary,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}