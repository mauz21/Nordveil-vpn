import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../data/models/server_model.dart';
import '../../../data/repositories/server_repository.dart';

part 'server_event.dart';
part 'server_state.dart';

/// Loads, filters, selects, and favorites VPN servers.
class ServerBloc extends Bloc<ServerEvent, ServerState> {
  /// Creates a server bloc backed by [ServerRepository].
  ServerBloc(this._serverRepository) : super(const ServerInitial()) {
    on<LoadServers>(_onLoadServers);
    on<FilterServers>(_onFilterServers);
    on<SelectServer>(_onSelectServer);
    on<ToggleFavorite>(_onToggleFavorite);
  }

  final ServerRepository _serverRepository;

  Future<void> _onLoadServers(
    LoadServers event,
    Emitter<ServerState> emit,
  ) async {
    emit(const ServerLoading());

    try {
      final servers = await _serverRepository.fetchServers();
      emit(
        ServerLoaded(
          allServers: servers,
          filteredServers: _sortFavoritesFirst(servers, const {}),
        ),
      );
    } catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(ServerError(message: _errorMessage(error)));
    }
  }

  void _onFilterServers(
    FilterServers event,
    Emitter<ServerState> emit,
  ) {
    final currentState = state;
    if (currentState is! ServerLoaded) {
      return;
    }

    emit(
      currentState.copyWith(
        query: event.query,
        selectedProtocol: event.protocol,
        clearProtocol: event.protocol == null,
        filteredServers: _applyFilters(
          servers: currentState.allServers,
          favoriteIds: currentState.favoriteIds,
          query: event.query,
          protocol: event.protocol,
        ),
      ),
    );
  }

  void _onSelectServer(
    SelectServer event,
    Emitter<ServerState> emit,
  ) {
    final currentState = state;
    if (currentState is! ServerLoaded) {
      return;
    }

    emit(currentState.copyWith(selectedServer: event.server));
  }

  void _onToggleFavorite(
    ToggleFavorite event,
    Emitter<ServerState> emit,
  ) {
    final currentState = state;
    if (currentState is! ServerLoaded) {
      return;
    }

    final favoriteIds = Set<String>.from(currentState.favoriteIds);
    if (favoriteIds.contains(event.id)) {
      favoriteIds.remove(event.id);
    } else {
      favoriteIds.add(event.id);
    }

    emit(
      currentState.copyWith(
        favoriteIds: favoriteIds,
        filteredServers: _applyFilters(
          servers: currentState.allServers,
          favoriteIds: favoriteIds,
          query: currentState.query,
          protocol: currentState.selectedProtocol,
        ),
      ),
    );
  }

  List<ServerModel> _applyFilters({
    required List<ServerModel> servers,
    required Set<String> favoriteIds,
    required String query,
    required VpnProtocol? protocol,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    final filteredServers = servers.where((server) {
      final matchesCountry = normalizedQuery.isEmpty ||
          server.countryName.toLowerCase().contains(normalizedQuery);
      final matchesProtocol = protocol == null || server.protocol == protocol;

      return matchesCountry && matchesProtocol;
    }).toList();

    return _sortFavoritesFirst(filteredServers, favoriteIds);
  }

  List<ServerModel> _sortFavoritesFirst(
    List<ServerModel> servers,
    Set<String> favoriteIds,
  ) {
    final sortedServers = List<ServerModel>.from(servers);
    sortedServers.sort((a, b) {
      final aFavorite = favoriteIds.contains(a.id);
      final bFavorite = favoriteIds.contains(b.id);

      if (aFavorite != bFavorite) {
        return aFavorite ? -1 : 1;
      }

      if (a.isRecommended != b.isRecommended) {
        return a.isRecommended ? -1 : 1;
      }

      final loadComparison = a.serverLoad.compareTo(b.serverLoad);
      if (loadComparison != 0) {
        return loadComparison;
      }

      return a.ping.compareTo(b.ping);
    });

    return sortedServers;
  }

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }
}
