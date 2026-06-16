import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../data/models/server_model.dart';
import '../../blocs/server/server_bloc.dart';
import '../../blocs/vpn/vpn_bloc.dart';
import '../../widgets/loading_shimmer.dart';
import '../../widgets/server_tile.dart';

enum _ServerSort { load, ping, name }

/// Server selection screen with search, filters, and grouped locations.
class ServerListScreen extends StatefulWidget {
  /// Creates the server list screen.
  const ServerListScreen({super.key});

  @override
  State<ServerListScreen> createState() => _ServerListScreenState();
}

class _ServerListScreenState extends State<ServerListScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  VpnProtocol? _selectedProtocol;
  _ServerSort _sort = _ServerSort.load;
  bool _premiumOnly = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      if (context.read<ServerBloc>().state is ServerInitial) {
        context.read<ServerBloc>().add(const LoadServers());
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primaryLight,
        backgroundColor: AppColors.surface,
        onRefresh: () async {
          context.read<ServerBloc>().add(const LoadServers());
          await Future<void>.delayed(const Duration(milliseconds: 350));
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 118,
              collapsedHeight: 72,
              backgroundColor: AppColors.background,
              surfaceTintColor: AppColors.transparent,
              leading: IconButton(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding: const EdgeInsetsDirectional.only(
                  start: 56,
                  bottom: 18,
                ),
                title:
                    Text('Choose Server', style: AppTextStyles.headlineLarge),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _SearchHeaderDelegate(
                child: _SearchBar(
                  controller: _searchController,
                  onChanged: _onSearchChanged,
                  onFilterPressed: _openFilterSheet,
                ),
              ),
            ),
            BlocBuilder<ServerBloc, ServerState>(
              builder: (context, state) {
                if (state is ServerLoading || state is ServerInitial) {
                  return const SliverToBoxAdapter(
                    child: LoadingShimmer(
                      padding: EdgeInsets.fromLTRB(24, 18, 24, 32),
                    ),
                  );
                }

                if (state is ServerError) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _ServerErrorState(
                      message: state.message,
                      onRetry: () {
                        context.read<ServerBloc>().add(const LoadServers());
                      },
                    ),
                  );
                }

                final loaded = state as ServerLoaded;
                final sections = _buildSections(loaded);
                final totalItems = sections.fold<int>(
                  0,
                  (total, section) => total + section.servers.length,
                );

                if (totalItems == 0) {
                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: _EmptyServerState(onClearFilters: _clearFilters),
                  );
                }

                return SliverPadding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 24, 32),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        var cursor = 0;
                        var itemIndex = 0;
                        for (final section in sections) {
                          if (index == cursor) {
                            return _SectionHeader(title: section.title)
                                .animate()
                                .fadeIn(duration: 220.ms)
                                .slideY(begin: 0.14, end: 0);
                          }
                          cursor++;

                          final end = cursor + section.servers.length;
                          if (index < end) {
                            final server = section.servers[index - cursor];
                            itemIndex = _itemIndex(sections, section, server);
                            return BlocBuilder<VpnBloc, VpnState>(
                              builder: (context, vpnState) {
                                final currentId =
                                    vpnState.status.connectedServer?.id;
                                final isCurrent = currentId == server.id;
                                final isFavorite =
                                    loaded.favoriteIds.contains(server.id);

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: ServerTile(
                                    server: server,
                                    isCurrent: isCurrent,
                                    isFavorite: isFavorite,
                                    isRecommended:
                                        section.title == 'Recommended',
                                    onFavoritePressed: () {
                                      context
                                          .read<ServerBloc>()
                                          .add(ToggleFavorite(server.id));
                                    },
                                    onConnectPressed: () {
                                      context
                                          .read<ServerBloc>()
                                          .add(SelectServer(server));
                                      context
                                          .read<VpnBloc>()
                                          .add(ConnectVpn(server));
                                    },
                                    onTap: () {
                                      context
                                          .read<ServerBloc>()
                                          .add(SelectServer(server));
                                    },
                                  ),
                                )
                                    .animate(delay: (itemIndex * 30).ms)
                                    .fadeIn(duration: 260.ms)
                                    .slideX(
                                      begin: 0.08,
                                      end: 0,
                                      curve: Curves.easeOutCubic,
                                    );
                              },
                            );
                          }
                          cursor = end;
                        }

                        return const SizedBox.shrink();
                      },
                      childCount: sections.fold<int>(
                        0,
                        (total, section) => total + section.servers.length + 1,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<ServerBloc>().add(
            FilterServers(
              query: value,
              protocol: _selectedProtocol,
            ),
          );
    });
  }

  Future<void> _openFilterSheet() async {
    final result = await showModalBottomSheet<_FilterResult>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: AppColors.transparent,
      builder: (context) {
        return _FilterBottomSheet(
          selectedProtocol: _selectedProtocol,
          sort: _sort,
          premiumOnly: _premiumOnly,
        );
      },
    );

    if (result == null) {
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _selectedProtocol = result.protocol;
      _sort = result.sort;
      _premiumOnly = result.premiumOnly;
    });

    context.read<ServerBloc>().add(
          FilterServers(
            query: _searchController.text,
            protocol: _selectedProtocol,
          ),
        );
  }

  void _clearFilters() {
    setState(() {
      _selectedProtocol = null;
      _sort = _ServerSort.load;
      _premiumOnly = false;
    });
    _searchController.clear();
    context.read<ServerBloc>().add(const FilterServers());
  }

  List<_ServerSection> _buildSections(ServerLoaded state) {
    final servers = _applyViewFilters(state.filteredServers);
    final favoriteIds = state.favoriteIds;
    final recommended =
        servers.where((server) => server.isRecommended).take(2).toList();
    final favorites = servers
        .where(
          (server) =>
              favoriteIds.contains(server.id) &&
              !recommended.any((item) => item.id == server.id),
        )
        .toList();

    final excludedIds = {
      ...recommended.map((server) => server.id),
      ...favorites.map((server) => server.id),
    };
    final allServers =
        servers.where((server) => !excludedIds.contains(server.id)).toList();

    final sections = <_ServerSection>[];
    if (recommended.isNotEmpty) {
      sections.add(_ServerSection('Recommended', recommended));
    }
    if (favorites.isNotEmpty) {
      sections.add(_ServerSection('Favorites', favorites));
    }

    allServers.sort((a, b) => a.countryName.compareTo(b.countryName));
    if (allServers.isNotEmpty) {
      sections.add(_ServerSection('All Servers', allServers));
    }

    return sections;
  }

  List<ServerModel> _applyViewFilters(List<ServerModel> servers) {
    final filtered =
        servers.where((server) => !_premiumOnly || server.isPremium).toList();

    filtered.sort((a, b) {
      return switch (_sort) {
        _ServerSort.load => a.serverLoad.compareTo(b.serverLoad),
        _ServerSort.ping => a.ping.compareTo(b.ping),
        _ServerSort.name => a.countryName.compareTo(b.countryName),
      };
    });

    return filtered;
  }

  int _itemIndex(
    List<_ServerSection> sections,
    _ServerSection section,
    ServerModel server,
  ) {
    var index = 0;
    for (final current in sections) {
      for (final item in current.servers) {
        if (item.id == server.id && current.title == section.title) {
          return index;
        }
        index++;
      }
    }
    return index;
  }
}

class _FilterResult {
  const _FilterResult({
    required this.protocol,
    required this.sort,
    required this.premiumOnly,
  });

  final VpnProtocol? protocol;
  final _ServerSort sort;
  final bool premiumOnly;
}

class _ServerSection {
  const _ServerSection(this.title, this.servers);

  final String title;
  final List<ServerModel> servers;
}

class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _SearchHeaderDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => 78;

  @override
  double get maxExtent => 78;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.96),
        border: const Border(
          bottom: BorderSide(color: AppColors.divider),
        ),
      ),
      child: child,
    );
  }

  @override
  bool shouldRebuild(covariant _SearchHeaderDelegate oldDelegate) {
    return oldDelegate.child != child;
  }
}

class _SearchBar extends StatefulWidget {
  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onFilterPressed,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onFilterPressed;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final FocusNode _focusNode;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode()
      ..addListener(() {
        setState(() => _focused = _focusNode.hasFocus);
      });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding:
          EdgeInsets.fromLTRB(_focused ? 18 : 24, 8, _focused ? 18 : 24, 14),
      child: TextField(
        controller: widget.controller,
        focusNode: _focusNode,
        onChanged: widget.onChanged,
        textInputAction: TextInputAction.search,
        style: AppTextStyles.bodyMedium,
        decoration: InputDecoration(
          hintText: 'Search country or region',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: IconButton(
            onPressed: widget.onFilterPressed,
            icon: const Icon(Icons.tune_rounded),
          ),
          fillColor: AppColors.surfaceElevated,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
        ),
      ),
    );
  }
}

class _FilterBottomSheet extends StatefulWidget {
  const _FilterBottomSheet({
    required this.selectedProtocol,
    required this.sort,
    required this.premiumOnly,
  });

  final VpnProtocol? selectedProtocol;
  final _ServerSort sort;
  final bool premiumOnly;

  @override
  State<_FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<_FilterBottomSheet> {
  late VpnProtocol? _protocol = widget.selectedProtocol;
  late _ServerSort _sort = widget.sort;
  late bool _premiumOnly = widget.premiumOnly;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text('Filters', style: AppTextStyles.headlineLarge),
          const SizedBox(height: 22),
          Text('Protocol', style: AppTextStyles.titleMedium),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ProtocolChip(
                label: 'All',
                selected: _protocol == null,
                onSelected: () => setState(() => _protocol = null),
              ),
              ...VpnProtocol.values.map(
                (protocol) => _ProtocolChip(
                  label: protocol.label,
                  selected: _protocol == protocol,
                  onSelected: () => setState(() => _protocol = protocol),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Sort', style: AppTextStyles.titleMedium),
          const SizedBox(height: 10),
          SegmentedButton<_ServerSort>(
            segments: const [
              ButtonSegment(value: _ServerSort.load, label: Text('Load')),
              ButtonSegment(value: _ServerSort.ping, label: Text('Ping')),
              ButtonSegment(value: _ServerSort.name, label: Text('Name')),
            ],
            selected: {_sort},
            onSelectionChanged: (selection) {
              setState(() => _sort = selection.first);
            },
          ),
          const SizedBox(height: 18),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _premiumOnly,
            onChanged: (value) => setState(() => _premiumOnly = value),
            title: Text('Show Premium Only', style: AppTextStyles.titleLarge),
            subtitle: Text(
              'Limit results to PRO optimized locations.',
              style: AppTextStyles.bodySmall,
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      const _FilterResult(
                        protocol: null,
                        sort: _ServerSort.load,
                        premiumOnly: false,
                      ),
                    );
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(
                      _FilterResult(
                        protocol: _protocol,
                        sort: _sort,
                        premiumOnly: _premiumOnly,
                      ),
                    );
                  },
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProtocolChip extends StatelessWidget {
  const _ProtocolChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
      selectedColor: AppColors.primary.withValues(alpha: 0.22),
      backgroundColor: AppColors.surfaceElevated,
      side: BorderSide(
        color: selected ? AppColors.primaryLight : AppColors.cardBorder,
      ),
      labelStyle: AppTextStyles.labelLarge.copyWith(
        color: selected ? AppColors.primaryLight : AppColors.textSecondary,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.radiusPill),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final isRecommended = title == 'Recommended';
    final isFavorites = title == 'Favorites';

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        children: [
          Text(title, style: AppTextStyles.titleLarge),
          if (isRecommended) ...[
            const SizedBox(width: 8),
            const Icon(Icons.star_rounded, color: Color(0xFFFFC857), size: 17),
          ],
          if (isFavorites) ...[
            const SizedBox(width: 8),
            const Icon(Icons.favorite_rounded, color: AppColors.error, size: 16)
                .animate(
                  onPlay: (controller) => controller.repeat(reverse: true),
                )
                .scale(
                  begin: const Offset(0.92, 0.92),
                  end: const Offset(1.08, 1.08),
                  duration: 900.ms,
                ),
          ],
        ],
      ),
    );
  }
}

class _EmptyServerState extends StatelessWidget {
  const _EmptyServerState({required this.onClearFilters});

  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/icons/empty_servers.svg', width: 180),
            const SizedBox(height: 20),
            Text('No servers found', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 8),
            Text(
              'Try a different search term or clear your filters.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              onPressed: onClearFilters,
              child: const Text('Clear filters'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServerErrorState extends StatelessWidget {
  const _ServerErrorState({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 44,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text('Could not load servers', style: AppTextStyles.headlineLarge),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}
