import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:greenhub/domain/validators.dart';

class NameFormState extends Equatable {
  const NameFormState(this.name, {this.submitted = false, this.result});

  final String name;
  final bool submitted;
  final String? result;

  String? get error =>
      submitted || name.isNotEmpty ? Validators.name(name) : null;

  @override
  List<Object?> get props => [name, submitted, result];
}

/// Поле діалогу «Зміна імені» з тією ж валідацією, що й у реєстрації.
class NameFormCubit extends Cubit<NameFormState> {
  NameFormCubit(String initial) : super(NameFormState(initial));

  void changed(String v) => emit(NameFormState(v));

  void submit() {
    final checked = NameFormState(state.name, submitted: true);
    emit(
      checked.error == null
          ? NameFormState(state.name, result: state.name.trim())
          : checked,
    );
  }
}
