import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/feature/admin/search/data/search_hits.dart';
import 'package:medical_hub/feature/admin/search/data/search_repository.dart';

class GlobalSearchBar extends StatefulWidget {
  const GlobalSearchBar({super.key});

  @override
  State<GlobalSearchBar> createState() => _GlobalSearchBarState();
}

class _GlobalSearchBarState extends State<GlobalSearchBar> {
  final _repo = SearchRepository();
  final _controller = SearchController();

  SearchIndex? _index;
  DateTime? _loadedAt;
  Future<SearchIndex>? _loading;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<SearchIndex> _ensureIndex() {
    final cached = _index;
    final loadedAt = _loadedAt;
    if (cached != null &&
        loadedAt != null &&
        DateTime.now().difference(loadedAt) < const Duration(seconds: 30)) {
      return Future.value(cached);
    }

    return _loading ??= _repo.load().then((index) {
      _index = index;
      _loadedAt = DateTime.now();
      return index;
    }).whenComplete(() => _loading = null);
  }

  Future<Iterable<Widget>> _buildSuggestions(
      BuildContext context,
      SearchController controller,
      ) async {
    final router = GoRouter.of(context);
    final query = controller.text.trim();

    if (query.isEmpty) {
      return const [
        _Hint('Search doctors, patients, departments and appointments'),
      ];
    }

    final index = await _ensureIndex();
    final hits = runSearch(index, query);

    if (hits.isEmpty) {
      return [_Hint('No results for "$query"')];
    }

    final widgets = <Widget>[];
    String? lastGroup;
    for (final hit in hits) {
      if (hit.group != lastGroup) {
        widgets.add(_GroupHeader(hit.group));
        lastGroup = hit.group;
      }
      widgets.add(
        ListTile(
          leading: CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.lightBlue.withValues(alpha: 0.5),
            child: Icon(hit.icon, size: 18, color: AppColors.navy),
          ),
          title: Text(
            hit.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            hit.subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          onTap: () {
            controller.closeView('');
            router.go(hit.route);
          },
        ),
      );
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return SearchAnchor.bar(
      searchController: _controller,
      isFullScreen: false,
      barHintText: 'Search...',
      barLeading: const Icon(Icons.search, color: AppColors.textSecondary),
      barBackgroundColor: const WidgetStatePropertyAll(AppColors.background),
      barElevation: const WidgetStatePropertyAll(0),
      barShape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
      ),
      constraints: const BoxConstraints(minWidth: 0, maxWidth: 300, minHeight: 44),
      viewConstraints: const BoxConstraints(
        minWidth: 360,
        maxWidth: 520,
        maxHeight: 420,
      ),
      viewBackgroundColor: AppColors.surface,
      suggestionsBuilder: _buildSuggestions,
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Text(
        text,
        style: const TextStyle(color: AppColors.textSecondary),
      ),
    );
  }
}