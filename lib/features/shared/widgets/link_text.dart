import 'package:material_ui/material_ui.dart';

/// Рядок «питання + посилання», напр. «Немає акаунта? Зареєструватися».
class LinkText extends StatelessWidget {
  const LinkText({
    required this.question,
    required this.action,
    required this.onTap,
    super.key,
  });

  final String question;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(question),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    );
  }
}
