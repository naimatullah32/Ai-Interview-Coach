import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';

class SetupState extends Equatable {
  final String role;
  final String customRole;
  final String experienceLevel;
  final int totalQuestions;

  const SetupState({
    this.role = 'Flutter Developer',
    this.customRole = '',
    this.experienceLevel = 'fresher',
    this.totalQuestions = AppConstants.defaultQuestionCount,
  });

  String get finalRole =>
      customRole.trim().isNotEmpty ? customRole.trim() : role;

  bool get isValid => finalRole.isNotEmpty;

  SetupState copyWith({
    String? role,
    String? customRole,
    String? experienceLevel,
    int? totalQuestions,
  }) {
    return SetupState(
      role: role ?? this.role,
      customRole: customRole ?? this.customRole,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      totalQuestions: totalQuestions ?? this.totalQuestions,
    );
  }

  @override
  List<Object?> get props => [role, customRole, experienceLevel, totalQuestions];
}

class SetupCubit extends Cubit<SetupState> {
  SetupCubit() : super(const SetupState());

  void selectRole(String role) =>
      emit(state.copyWith(role: role, customRole: ''));

  void setCustomRole(String value) => emit(state.copyWith(customRole: value));

  void selectLevel(String level) => emit(state.copyWith(experienceLevel: level));

  void setQuestionCount(int count) => emit(state.copyWith(totalQuestions: count));
}