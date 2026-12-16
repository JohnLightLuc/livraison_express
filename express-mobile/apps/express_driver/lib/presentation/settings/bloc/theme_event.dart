import 'package:equatable/equatable.dart';

import '../../../domain/entities/settings/theme_preference.dart';

part 'theme_preference_selected.dart';
part 'theme_started.dart';

sealed class ThemeEvent extends Equatable {
  const ThemeEvent();

  @override
  List<Object?> get props => const [];
}
