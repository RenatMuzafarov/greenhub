import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/services/flashlight.dart';
import 'package:greenhub/features/shared/notice.dart';

class FlashlightState extends Equatable {
  const FlashlightState({this.isOn = false, this.unavailable});

  final bool isOn;

  /// Причина недоступності — показується діалогом (одноразово).
  final Notice? unavailable;

  @override
  List<Object?> get props => [isOn, unavailable];
}

/// Прихована функція «нічний огляд теплиці»: ліхтарик телефона.
class FlashlightCubit extends Cubit<FlashlightState> {
  FlashlightCubit(this._flashlight) : super(const FlashlightState());

  final IFlashlight _flashlight;

  Future<void> toggle() async {
    try {
      emit(FlashlightState(isOn: await _flashlight.toggle()));
    } on AppException catch (e) {
      emit(
        FlashlightState(isOn: state.isOn, unavailable: Notice.error(e.message)),
      );
    }
  }
}
