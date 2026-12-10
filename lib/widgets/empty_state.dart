import 'package:material_ui/material_ui.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.searching,
    required this.onCreate,
  });
  final bool searching;
  final VoidCallback onCreate;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            searching ? Icons.search_off_rounded : Icons.auto_stories_outlined,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 24),
          Text(
            searching ? 'یادداشتی پیدا نشد' : 'اولین یادداشت شما',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(
            searching
                ? 'عنوان یا واژه دیگری را جست‌وجو کنید.'
                : 'فکرها، عکس‌ها و مکان‌های به‌یادماندنی را کنار هم نگه دارید.',
            textAlign: TextAlign.center,
          ),
          if (!searching) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add),
              label: const Text('نوشتن یادداشت'),
            ),
          ],
        ],
      ),
    ),
  );
}
