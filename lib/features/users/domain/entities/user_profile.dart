import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  final String uid;
  final String name;
  final String email;
  final String role;
  final bool isActive;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  UserProfile copyWith({String? name, bool? isActive}) => UserProfile(
        uid: uid,
        name: name ?? this.name,
        email: email,
        role: role,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
      );

  @override
  List<Object?> get props => [uid, name, email, role, isActive, createdAt];
}
