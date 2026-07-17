import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/user_repository.dart';
import '../../domain/entities/user_profile.dart';
import 'user_event.dart';
import 'user_state.dart';

export 'user_event.dart';
export 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository _repo;
  StreamSubscription<List<UserProfile>>? _usersSub;

  UserBloc(this._repo) : super(const UserInitial()) {
    on<WatchUsers>(_onWatch);
    on<LoadUsers>(_onLoad);
    on<SetUserActiveStatus>(_onSetActive);
    on<UpdateUserName>(_onUpdateName);
    on<CreateUser>(_onCreateUser);
    on<UsersUpdated>(_onUpdated);
  }

  Future<void> _onWatch(WatchUsers event, Emitter<UserState> emit) async {
    emit(const UserLoading());
    await _usersSub?.cancel();
    _usersSub = _repo.watchUsers().listen(
      (users) => add(UsersUpdated(users)),
      onError: (e) => emit(UserError(e.toString())),
    );
  }

  Future<void> _onLoad(LoadUsers event, Emitter<UserState> emit) async {
    emit(const UserLoading());
    try {
      final users = await _repo.getUsers();
      emit(UserLoaded(users));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onSetActive(SetUserActiveStatus event, Emitter<UserState> emit) async {
    emit(const UserOperationLoading());
    try {
      await _repo.setActiveStatus(event.uid, isActive: event.isActive);
      final status = event.isActive ? 'activated' : 'deactivated';
      emit(UserOperationSuccess('Account $status successfully'));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onUpdateName(UpdateUserName event, Emitter<UserState> emit) async {
    emit(const UserOperationLoading());
    try {
      await _repo.updateName(event.uid, event.name);
      emit(const UserOperationSuccess('Name updated successfully'));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onCreateUser(CreateUser event, Emitter<UserState> emit) async {
    emit(const UserOperationLoading());
    try {
      await _repo.createUser(
        name: event.name,
        email: event.email,
        password: event.password,
        role: event.role,
      );
      emit(const UserOperationSuccess('Staff account created successfully'));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  void _onUpdated(UsersUpdated event, Emitter<UserState> emit) {
    emit(UserLoaded(event.users));
  }

  @override
  Future<void> close() {
    _usersSub?.cancel();
    return super.close();
  }
}
