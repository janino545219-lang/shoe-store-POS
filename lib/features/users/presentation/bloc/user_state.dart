import 'package:equatable/equatable.dart';
import '../../domain/entities/user_profile.dart';

abstract class UserState extends Equatable {
  const UserState();
  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {
  const UserInitial();
}

class UserLoading extends UserState {
  const UserLoading();
}

class UserLoaded extends UserState {
  final List<UserProfile> users;
  const UserLoaded(this.users);
  @override
  List<Object?> get props => [users];
}

class UserOperationLoading extends UserState {
  const UserOperationLoading();
}

class UserOperationSuccess extends UserState {
  final String message;
  const UserOperationSuccess(this.message);
  @override
  List<Object?> get props => [message];
}

class UserError extends UserState {
  final String message;
  const UserError(this.message);
  @override
  List<Object?> get props => [message];
}
