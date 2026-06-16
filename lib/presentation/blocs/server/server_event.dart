part of 'server_bloc.dart';

/// Base event for server loading and selection workflows.
sealed class ServerEvent extends Equatable {
  /// Creates a server event.
  const ServerEvent();

  @override
  List<Object?> get props => [];
}

/// Requests the server catalog.
final class LoadServers extends ServerEvent {
  /// Creates a server loading request.
  const LoadServers();
}

/// Applies a text and protocol filter to the server catalog.
final class FilterServers extends ServerEvent {
  /// Creates a filter request.
  const FilterServers({
    this.query = '',
    this.protocol,
  });

  final String query;
  final VpnProtocol? protocol;

  @override
  List<Object?> get props => [query, protocol];
}

/// Selects a server without necessarily connecting to it.
final class SelectServer extends ServerEvent {
  /// Creates a server selection request.
  const SelectServer(this.server);

  final ServerModel server;

  @override
  List<Object?> get props => [server];
}

/// Toggles a server favorite by id.
final class ToggleFavorite extends ServerEvent {
  /// Creates a favorite toggle request.
  const ToggleFavorite(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}
