class UserModel {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role;
  final double rating;
  final int totalTrips;
  final bool isVerified;
  final bool isActive;
  final String? avatarUrl;
  final int? walletBalance;

  const UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
    required this.rating,
    required this.totalTrips,
    required this.isVerified,
    required this.isActive,
    this.avatarUrl,
    this.walletBalance,
  });

  factory UserModel.fromJson(Map<String, dynamic> j) => UserModel(
        id:            j['id'],
        fullName:      j['full_name'],
        email:         j['email'],
        phone:         j['phone'],
        role:          j['role'] ?? 'client',
        rating:        double.tryParse(j['rating'].toString()) ?? 5.0,
        totalTrips:    j['total_trips'] ?? 0,
        isVerified:    j['is_verified'] ?? false,
        isActive:      j['is_active'] ?? true,
        avatarUrl:     j['avatar_url'],
        walletBalance: j['wallet_balance'],
      );

  Map<String, dynamic> toJson() => {
        'id':             id,
        'full_name':      fullName,
        'email':          email,
        'phone':          phone,
        'role':           role,
        'rating':         rating,
        'total_trips':    totalTrips,
        'is_verified':    isVerified,
        'is_active':      isActive,
        'avatar_url':     avatarUrl,
        'wallet_balance': walletBalance,
      };

  UserModel copyWith({
    String? fullName,
    String? phone,
    String? avatarUrl,
    int? walletBalance,
    bool? isVerified,
  }) =>
      UserModel(
        id:            id,
        fullName:      fullName ?? this.fullName,
        email:         email,
        phone:         phone ?? this.phone,
        role:          role,
        rating:        rating,
        totalTrips:    totalTrips,
        isVerified:    isVerified ?? this.isVerified,
        isActive:      isActive,
        avatarUrl:     avatarUrl ?? this.avatarUrl,
        walletBalance: walletBalance ?? this.walletBalance,
      );

  // Display helpers
  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return fullName[0].toUpperCase();
  }

  bool get isDriver => role == 'driver';
  bool get isClient => role == 'client';
  bool get isAdmin  => role == 'admin';
}