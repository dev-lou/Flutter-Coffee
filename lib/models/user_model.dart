import 'dart:convert';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final int brewPoints;
  final String tier;
  final DateTime createdAt;
  final List<String> favoriteIds;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl = '',
    this.brewPoints = 0,
    this.tier = 'Bronze',
    DateTime? createdAt,
    this.favoriteIds = const [],
  }) : createdAt = createdAt ?? DateTime.now();

  /// Short alias for [uid].
  String get id => uid;

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'] ?? '',
      brewPoints: map['brewPoints'] ?? 0,
      tier: map['tier'] ?? 'Bronze',
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt'] as String) 
          : DateTime.now(),
      favoriteIds: map['favoriteIds'] is String
          ? List<String>.from(jsonDecode(map['favoriteIds'] as String))
          : List<String>.from(map['favoriteIds'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'brewPoints': brewPoints,
      'tier': tier,
      'createdAt': createdAt.toIso8601String(),
      'favoriteIds': favoriteIds,
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? photoUrl,
    int? brewPoints,
    String? tier,
    DateTime? createdAt,
    List<String>? favoriteIds,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      brewPoints: brewPoints ?? this.brewPoints,
      tier: tier ?? this.tier,
      createdAt: createdAt ?? this.createdAt,
      favoriteIds: favoriteIds ?? this.favoriteIds,
    );
  }
}
