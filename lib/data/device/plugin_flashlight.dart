import 'package:greenhub/domain/exceptions.dart';
import 'package:greenhub/domain/services/flashlight.dart';
import 'package:greenhub_flashlight/greenhub_flashlight.dart';

/// Адаптер власного плагіна `greenhub_flashlight` до доменного інтерфейсу.
///
/// Помилки плагіна перетворюються на [UnsupportedFeatureException] з
/// текстом для користувача, тож UI не залежить від API плагіна.
class PluginFlashlight implements IFlashlight {
  const PluginFlashlight();

  @override
  Future<bool> toggle() async {
    try {
      return await GreenhubFlashlight.toggle();
    } on FlashlightException catch (e) {
      throw UnsupportedFeatureException(switch (e.error) {
        FlashlightError.unsupportedPlatform =>
          'Керування ліхтариком доступне лише на Android. '
              'На iOS та у веб-версії ця функція вимкнена.',
        FlashlightError.noFlash => 'На цьому пристрої немає спалаху камери.',
        FlashlightError.cameraUnavailable =>
          'Камера зайнята іншим застосунком. Спробуйте пізніше.',
      });
    }
  }
}
