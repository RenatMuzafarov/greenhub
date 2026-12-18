/// Одноразове повідомлення для користувача (SnackBar).
///
/// Навмисно НЕ має значеннєвої рівності: два однакові тексти поспіль —
/// це два різні повідомлення, і `BlocListener` покаже обидва.
class Notice {
  const Notice(this.message, {this.isError = false});

  const Notice.error(this.message) : isError = true;

  final String message;
  final bool isError;
}
