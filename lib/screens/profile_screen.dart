import 'package:flutter/material.dart';

import '../widgets/app_scope.dart';
import '../widgets/dreamstay_widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editName(BuildContext context, String currentName) async {
    final field = TextEditingController(text: currentName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update profile'),
        content: TextField(
          controller: field,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, field.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    field.dispose();
    if (name == null || name.trim().length < 2 || !context.mounted) return;
    try {
      await AppScope.of(context).updateProfile(name);
    } catch (error) {
      if (context.mounted) showAppError(context, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return AppScaffold(
      title: 'My Profile',
      showBottomNavigation: true,
      bottomIndex: 3,
      actions: [
        IconButton(
          tooltip: 'Edit name',
          onPressed: () => _editName(context, controller.userName),
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          const CircleAvatar(
            radius: 47,
            backgroundColor: DreamStayColors.paleBlue,
            child: Icon(Icons.person, size: 54, color: DreamStayColors.blue),
          ),
          const SizedBox(height: 12),
          Text(
            controller.userName,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
          ),
          Text(
            controller.userEmail.isEmpty ? 'Guest account' : controller.userEmail,
            textAlign: TextAlign.center,
            style: const TextStyle(color: DreamStayColors.muted),
          ),
          const SizedBox(height: 22),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _ProfileRow(
                  icon: Icons.calendar_month_outlined,
                  label: 'My Bookings',
                  onTap: () => Navigator.pushNamed(context, '/reservations'),
                ),
                const Divider(height: 1, indent: 54),
                _ProfileRow(
                  icon: Icons.favorite_border,
                  label: 'Favorites',
                  trailing: '${controller.favorites.length}',
                  onTap: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) {
                        final favorites = controller.hotels
                            .where((hotel) =>
                                controller.favorites.contains(hotel.id))
                            .toList();
                        return SafeArea(
                          child: SizedBox(
                            height: MediaQuery.sizeOf(context).height * .7,
                            child: favorites.isEmpty
                                ? const Center(
                                    child: Text('No saved hotels yet.'),
                                  )
                                : ListView(
                                    padding: const EdgeInsets.all(16),
                                    children: [
                                      const SectionHeading('Favorite Hotels'),
                                      for (final hotel in favorites) ...[
                                        const SizedBox(height: 10),
                                        HotelCard(
                                          hotel: hotel,
                                          horizontal: true,
                                        ),
                                      ],
                                    ],
                                  ),
                          ),
                        );
                      },
                    );
                  },
                ),
                const Divider(height: 1, indent: 54),
                _ProfileRow(
                  icon: Icons.chat_bubble_outline,
                  label: 'Feedback',
                  onTap: () => _message(context, 'Feedback', 'Thanks for helping us improve DreamStay.'),
                ),
                const Divider(height: 1, indent: 54),
                _ProfileRow(
                  icon: Icons.settings_outlined,
                  label: 'Settings',
                  onTap: () => _editName(context, controller.userName),
                ),
                const Divider(height: 1, indent: 54),
                _ProfileRow(
                  icon: Icons.help_outline,
                  label: 'Help & Support',
                  onTap: () => _message(context, 'Help & Support', 'Contact support@dreamstay.example for help.'),
                ),
                const Divider(height: 1, indent: 54),
                _ProfileRow(
                  icon: Icons.info_outline,
                  label: 'About App',
                  onTap: () => _message(context, 'About DreamStay', 'Find your next stay with DreamStay.'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          PrimaryButton(
            label: controller.isAuthenticated ? 'Logout' : 'Sign in',
            onPressed: () async {
              if (!controller.isAuthenticated) {
                Navigator.pushNamed(context, '/login');
                return;
              }
              try {
                await controller.signOut();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/login',
                    (route) => false,
                  );
                }
              } catch (error) {
                if (context.mounted) showAppError(context, error);
              }
            },
          ),
        ],
      ),
    );
  }

  void _message(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: Icon(icon, color: DreamStayColors.blue),
        title: Text(label, style: const TextStyle(fontSize: 14)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailing != null)
              Text(trailing!, style: const TextStyle(color: DreamStayColors.muted)),
            const Icon(Icons.chevron_right, color: DreamStayColors.muted),
          ],
        ),
        onTap: onTap,
      );
}
