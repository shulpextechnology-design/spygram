import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/profile_repository.dart';
import '../../../data/models/instagram_user.dart';
import '../../../data/models/instagram_media.dart';

// Events
abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileLoadRequested extends ProfileEvent {}

class ProfileMediaLoadRequested extends ProfileEvent {
  final int limit;

  const ProfileMediaLoadRequested({this.limit = 20});

  @override
  List<Object?> get props => [limit];
}

// States
abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final InstagramUser user;
  final List<InstagramMedia> media;

  const ProfileLoaded({
    required this.user,
    this.media = const [],
  });

  @override
  List<Object?> get props => [user, media];

  ProfileLoaded copyWith({
    InstagramUser? user,
    List<InstagramMedia>? media,
  }) {
    return ProfileLoaded(
      user: user ?? this.user,
      media: media ?? this.media,
    );
  }
}

class ProfileError extends ProfileState {
  final String message;

  const ProfileError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _profileRepository;

  ProfileBloc(this._profileRepository) : super(ProfileInitial()) {
    on<ProfileLoadRequested>(_onLoadRequested);
    on<ProfileMediaLoadRequested>(_onMediaLoadRequested);
  }

  Future<void> _onLoadRequested(
    ProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(ProfileLoading());

    try {
      final user = await _profileRepository.getProfile();
      emit(ProfileLoaded(user: user));
    } catch (e) {
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> _onMediaLoadRequested(
    ProfileMediaLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    final currentState = state;

    try {
      final media = await _profileRepository.getMedia(limit: event.limit);

      if (currentState is ProfileLoaded) {
        emit(currentState.copyWith(media: media));
      } else {
        final user = await _profileRepository.getProfile();
        emit(ProfileLoaded(user: user, media: media));
      }
    } catch (e) {
      if (currentState is ProfileLoaded) {
        emit(currentState);
      } else {
        emit(ProfileError(e.toString()));
      }
    }
  }
}
