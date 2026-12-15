import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/mock_data.dart';
import '../../core/theme/app_theme.dart';

class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages'),
        actions: [
          IconButton(icon: const Icon(Icons.edit_square), onPressed: () {}),
        ],
      ),
      body: ListView.separated(
        itemCount: MockData.conversations.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 1, color: AppColors.outline),
        itemBuilder: (context, i) {
          final conv = MockData.conversations[i];
          return ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.surfaceVariant,
              child: Icon(Icons.person, color: AppColors.textSecondary),
            ),
            title: Text(
              conv.participant.username,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              conv.lastMessage ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.textSecondary),
            ),
            onTap: () => context.push('/chat/${conv.id}'),
          );
        },
      ),
    );
  }
}
