import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  const AppUser({
    required this.id,
    this.email,
    this.displayName,
    this.avatarUrl,
    this.isAnonymous = false,
  });

  final String id;
  final String? email;
  final String? displayName;
  final String? avatarUrl;
  final bool isAnonymous;

  String get initials {
    final name = displayName ?? email ?? 'U';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return name.substring(0, name.length >= 2 ? 2 : 1).toUpperCase();
  }

  factory AppUser.fromSupabase(Map<String, dynamic> user, {Map<String, dynamic>? profile}) {
    return AppUser(
      id: user['id']?.toString() ?? '',
      email: user['email']?.toString(),
      displayName: profile?['display_name']?.toString(),
      avatarUrl: profile?['avatar_url']?.toString(),
      isAnonymous: user['is_anonymous'] == true,
    );
  }

  @override
  List<Object?> get props => [id, email];
}
