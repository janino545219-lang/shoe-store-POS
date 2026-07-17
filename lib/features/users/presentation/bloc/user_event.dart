import 'package:equatable/equatable.dart';
import '../../domain/entities/user_profile.dart';

abstract class UserEvent extends Equatable {
  const UserEvent();
  @override
  List<Object?> get props => [];
}

class WatchUsers extends UserEvent {
  const WatchUsers();
}

class LoadUsers extends UserEvent {
  const LoadUsers();
}

class SetUserActiveStatus extends UserEvent {
  final String uid;
  final bool isActive;
  const SetUserActiveStatus({required this.uid, required this.isActive});
  @override
  List<Object?> get props => [uid, isActive];
}

class UpdateUserName extends UserEvent {
  final String uid;
  final String name;
  const UpdateUserName({required this.uid, required this.name});
  @override
  List<Object?> get props => [uid, name];
}

class UsersUpdated extends UserEvent {
  final List<UserProfile> users;
  const UsersUpdated(this.users);
  @override
  List<Object?> get props => [users];
}

class CreateUser extends UserEvent {
  final String name;
  final String email;
  final String password;
  final String role;
  const CreateUser({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });
  @override
  List<Object?> get props => [name, email, password, role];
}
