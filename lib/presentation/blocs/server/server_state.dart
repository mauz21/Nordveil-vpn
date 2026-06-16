part of 'server_bloc.dart';

/// Base state for server catalog UI.
sealed class ServerState extends Equatable {
  /// Creates a server state.
  const ServerState();

  @override
  List<Object?> get props => [];
}

/// Initial state before servers are loaded.
final class ServerInitial extends ServerState {
  /// Creates the initial server state.
  const ServerInitial();
}

/// State emitted while servers are loading.
final class ServerLoading extends ServerState {
  /// Creates a loading state.
  const ServerLoading();
}

/// State containing the full and filtered server catalog.
final class ServerLoaded extends ServerState {
  /// Creates a loaded server state.
  const ServerLoaded({
    required this.allServers,
    required this.filteredServers,
    this.favoriteIds = const {},
    this.selectedServer,
    this.query = '',
    this.selectedProtocol,
  });

  final List<ServerModel> allServers;
  final List<ServerModel> filteredServers;
  final Set<String> favoriteIds;
  final ServerModel? selectedServer;
  final String query;
  final VpnProtocol? selectedProtocol;

  /// Returns a copy with selected catalog fields replaced.
  ServerLoaded copyWith({
    List<ServerModel>? allServers,
    List<ServerModel>? filteredServers,
    Set<String>? favoriteIds,
    ServerModel? selectedServer,
    String? query,
    VpnProtocol? selectedProtocol,
    bool clearSelectedServer = false,
    bool clearProtocol = false,
  }) {
    return ServerLoaded(
      allServers: allServers ?? this.allServers,
      filteredServers: filteredServers ?? this.filteredServers,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      selectedServer:
          clearSelectedServer ? null : selectedServer ?? this.selectedServer,
      query: query ?? this.query,
      selectedProtocol:
          clearProtocol ? null : selectedProtocol ?? this.selectedProtocol,
    );
  }

  @override
  List<Object?> get props => [
        allServers,
        filteredServers,
        favoriteIds,
        selectedServer,
        query,
        selectedProtocol,
      ];
}

/// State emitted when the server catalog cannot be loaded.
final class ServerError extends ServerState {
  /// Creates a server error state.
  const ServerError({required this.message});

  final String message;

  @override
  List<Object?> get props => [message];
}
