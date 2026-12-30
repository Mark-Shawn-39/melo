import 'package:flutter/material.dart';

import 'birthday_utils.dart';

/// 旧用户补填生日的非阻断提示抽屉；返回选中的 `YYYY-MM-DD`，取消返回 null。
Future<String?> showBirthdayPromptSheet(
  BuildContext context, {
  String? initialBirthday,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) =>
        _BirthdayPromptSheet(initialBirthday: initialBirthday),
  );
}

class _BirthdayPromptSheet extends StatefulWidget {
  const _BirthdayPromptSheet({this.initialBirthday});

  final String? initialBirthday;

  @override
  State<_BirthdayPromptSheet> createState() => _BirthdayPromptSheetState();
}

class _BirthdayPromptSheetState extends State<_BirthdayPromptSheet> {
  late DateTime? _selected = parseBirthday(widget.initialBirthday);

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selected ?? DateTime(2000, 1, 1),
      firstDate: DateTime(1900, 1, 1),
      lastDate: now,
      locale: const Locale('zh', 'CN'),
      helpText: '选择生日',
      cancelText: '取消',
      confirmText: '确定',
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _selected = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final selected = _selected;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '告诉我们你的生日吧',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '在生日那天，Melo 会为你准备一份小小的惊喜。生日仅用于生日当天的祝福，不会公开展示，之后也可以随时修改。',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            Material(
              color: scheme.surfaceContainer,
              borderRadius: BorderRadius.circular(18),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _pickDate,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.cake_rounded, color: scheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          selected == null
                              ? '选择生日'
                              : formatBirthdayDisplay(
                                  formatBirthdayValue(selected),
                                ),
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: selected == null
                                ? scheme.onSurfaceVariant
                                : scheme.onSurface,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('以后再说'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: selected == null
                      ? null
                      : () =>
                            Navigator.of(context)
                                .pop(formatBirthdayValue(selected)),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(112, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text('保存'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
