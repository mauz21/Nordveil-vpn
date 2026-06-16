import 'package:equatable/equatable.dart';

/// Subscription tiers available to a NordVeil account.
enum UserPlan {
  free,
  pro,
  enterprise;

  /// Parses a user plan from JSON, defaulting to free.
  static UserPlan fromJson(String? value) {
    return UserPlan.values.firstWhere(
      (plan) => plan.name == value,
      orElse: () => UserPlan.free,
    );
  }
}

/// Immutable account and subscription profile used by account/settings UI.
class UserModel extends Equatable {
  /// Creates a user profile model.
  const UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    required this.avatarUrl,
    required this.plan,
    required this.dataUsed,
    required this.dataLimit,
    required this.devicesAllowed,
    required this.devicesConnected,
    this.expiryDate,
  });

  final String id;
  final String email;
  final String displayName;
  final String avatarUrl;
  final UserPlan plan;
  final int dataUsed;
  final int dataLimit;
  final DateTime? expiryDate;
  final int devicesAllowed;
  final int devicesConnected;

  /// Whether the user has a paid subscription tier.
  bool get isPremium => plan != UserPlan.free;

  /// Returns a copy with selected fields replaced.
  UserModel copyWith({
    String? id,
    String? email,
    String? displayName,
    String? avatarUrl,
    UserPlan? plan,
    int? dataUsed,
    int? dataLimit,
    DateTime? expiryDate,
    int? devicesAllowed,
    int? devicesConnected,
    bool clearExpiryDate = false,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      plan: plan ?? this.plan,
      dataUsed: dataUsed ?? this.dataUsed,
      dataLimit: dataLimit ?? this.dataLimit,
      expiryDate: clearExpiryDate ? null : expiryDate ?? this.expiryDate,
      devicesAllowed: devicesAllowed ?? this.devicesAllowed,
      devicesConnected: devicesConnected ?? this.devicesConnected,
    );
  }

  /// Creates a [UserModel] from API or persisted JSON.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
      plan: UserPlan.fromJson(json['plan'] as String?),
      dataUsed: (json['dataUsed'] as num? ?? 0).toInt(),
      dataLimit: (json['dataLimit'] as num? ?? 0).toInt(),
      expiryDate: json['expiryDate'] == null
          ? null
          : DateTime.parse(json['expiryDate'] as String),
      devicesAllowed: (json['devicesAllowed'] as num? ?? 1).toInt(),
      devicesConnected: (json['devicesConnected'] as num? ?? 0).toInt(),
    );
  }

  /// Serializes this user profile into API/storage friendly JSON.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'plan': plan.name,
      'dataUsed': dataUsed,
      'dataLimit': dataLimit,
      'expiryDate': expiryDate?.toIso8601String(),
      'devicesAllowed': devicesAllowed,
      'devicesConnected': devicesConnected,
    };
  }

  @override
  List<Object?> get props => [
        id,
        email,
        displayName,
        avatarUrl,
        plan,
        dataUsed,
        dataLimit,
        expiryDate,
        devicesAllowed,
        devicesConnected,
      ];
}
