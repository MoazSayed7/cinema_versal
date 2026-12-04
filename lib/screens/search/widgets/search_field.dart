import 'package:material_ui/material_ui.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_text_styles.dart';

/// Text box to type a movie name. Search runs while typing
/// (and when you press the keyboard's search button). The X clears it.
class SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const SearchField({
    super.key,
    required this.controller,
    required this.onSearch,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: AppColors.line),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // label above the box (not only a hint inside it)
        Text(
          'Movie title',
          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          onSubmitted: onSearch,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: AppTextStyles.body,
          cursorColor: AppColors.amber,
          decoration: InputDecoration(
            hintText: 'Try "Spider-Man"',
            hintStyle: AppTextStyles.body.copyWith(color: AppColors.textFaint),
            filled: true,
            fillColor: AppColors.surface,
            prefixIcon: const Icon(Icons.search_rounded),
            prefixIconColor: AppColors.textFaint,
            // show the X only when there is text
            suffixIcon: ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              builder: (context, value, child) {
                if (value.text.isEmpty) return const SizedBox.shrink();
                return IconButton(
                  onPressed: onClear,
                  tooltip: 'Clear',
                  icon: const Icon(Icons.close_rounded),
                  color: AppColors.textFaint,
                );
              },
            ),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: AppColors.amber, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
