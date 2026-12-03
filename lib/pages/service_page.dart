import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/service_item.dart';
import '../services/app_scope.dart';
import '../theme/app_colors.dart';
import '../utils/feedback.dart';
import '../utils/formatters.dart';
import '../widgets/common.dart';
import '../widgets/service_card.dart';
import 'home_page.dart';
import 'service_form_sheet.dart';

/// Page 4 — Service page with full CRUD on Cloud Firestore + Logout.
class ServicePage extends StatefulWidget {
  const ServicePage({super.key});

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  final _search = TextEditingController();
  Stream<List<ServiceItem>>? _stream;
  User? _user;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_stream == null) {
      final scope = AppScope.of(context);
      _user = scope.authService.currentUser;
      final uid = _user?.uid;
      if (uid != null) _stream = scope.repository.watchServices(uid);
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<ServiceItem> _filter(List<ServiceItem> items) {
    if (_query.isEmpty) return items;
    return items
        .where((s) =>
            s.title.toLowerCase().contains(_query) ||
            s.description.toLowerCase().contains(_query))
        .toList();
  }

  // ---------- CREATE / UPDATE ----------
  Future<void> _openForm([ServiceItem? item]) async {
    final message = await showServiceForm(context, existing: item);
    if (!mounted || message == null) return;
    showAppSnackBar(context, message);
  }

  // ---------- DELETE (with confirmation) ----------
  Future<void> _confirmDelete(ServiceItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.delete_forever_rounded,
          color: AppColors.error,
          size: 40,
        ),
        title: const Text('Delete service?'),
        content: Text(
          '"${item.title}" will be permanently removed from Firebase. '
          'This action cannot be undone.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    try {
      await AppScope.of(context).repository.deleteService(item.id);
      showAppSnackBarOn(messenger, '"${item.title}" deleted.');
    } catch (e) {
      showAppSnackBarOn(
        messenger,
        'Could not delete service: $e',
        isError: true,
      );
    }
  }

  // ---------- LOGOUT ----------
  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.logout_rounded,
          color: AppColors.violet,
          size: 36,
        ),
        title: const Text('Log out?'),
        content: const Text(
          'You will need to log in again to manage your services.',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    // Capture before the await: signOut() may rebuild AuthGate.
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await AppScope.of(context).authService.signOut();

    showAppSnackBarOn(messenger, 'You have been logged out.');
    // Clear the whole stack so Back cannot return to this page.
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }

  // ---------- READ (details) ----------
  void _showDetails(ServiceItem item) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconTile(icon: item.icon, color: item.color, size: 64),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      item.title,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                item.description,
                style: const TextStyle(fontSize: 15, height: 1.55),
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (item.createdAt != null)
                    _MetaChip(
                      icon: Icons.event_rounded,
                      label: 'Created ${formatDateTime(item.createdAt!)}',
                    ),
                  if (item.updatedAt != null)
                    _MetaChip(
                      icon: Icons.update_rounded,
                      label: 'Updated ${formatDateTime(item.updatedAt!)}',
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: const BorderSide(color: AppColors.error),
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _confirmDelete(item);
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Delete'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        _openForm(item);
                      },
                      icon: const Icon(Icons.edit_rounded),
                      label: const Text('Edit'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    final stream = _stream;
    if (user == null || stream == null) return const HomePage();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Add Service',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: StreamBuilder<List<ServiceItem>>(
        stream: stream,
        builder: (context, snapshot) {
          final all = snapshot.data ?? const <ServiceItem>[];
          final visible = _filter(all);

          return CustomScrollView(
            slivers: [
              _buildHeader(user, all.length),
              SliverToBoxAdapter(
                child: _buildToolbar(all.length, visible.length),
              ),
              ..._buildContent(snapshot, all, visible),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(User user, int count) {
    final email = user.email ?? 'User';
    return SliverAppBar(
      pinned: true,
      expandedHeight: 270,
      backgroundColor: AppColors.ink,
      foregroundColor: Colors.white,
      title: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome_rounded, color: AppColors.peach, size: 22),
          SizedBox(width: 8),
          Text(
            'LumiServe',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Logout',
          onPressed: _logout,
          icon: const Icon(Icons.logout_rounded),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(gradient: AppColors.heroGradient),
          child: SafeArea(
            child: Padding(
              padding:
                  const EdgeInsets.fromLTRB(20, kToolbarHeight + 8, 20, 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: AppColors.coral,
                        child: Text(
                          email.isEmpty ? 'U' : email[0].toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello there 👋',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                              ),
                            ),
                            Text(
                              email,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      _StatChip(
                        icon: Icons.layers_rounded,
                        value: '$count',
                        label: count == 1 ? 'Service' : 'Services',
                      ),
                      const _StatChip(
                        icon: Icons.cloud_done_rounded,
                        value: 'Live',
                        label: 'Firestore sync',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar(int total, int shown) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 940),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: _search,
                onChanged: (value) =>
                    setState(() => _query = value.trim().toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search services…',
                  fillColor: Colors.white,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _search.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Text(
                    'My Services',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Text(
                    _query.isEmpty
                        ? '$total total'
                        : 'Showing $shown of $total',
                    style: const TextStyle(color: AppColors.textMuted),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(
    AsyncSnapshot<List<ServiceItem>> snapshot,
    List<ServiceItem> all,
    List<ServiceItem> visible,
  ) {
    if (snapshot.hasError) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MessageState(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load services',
            message: 'Please check your connection and Firestore rules.\n'
                '${snapshot.error}',
          ),
        ),
      ];
    }

    if (!snapshot.hasData) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }

    if (all.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MessageState(
            icon: Icons.auto_awesome_mosaic_rounded,
            title: 'No services yet',
            message: 'Tap "Add Service" to create your first service. '
                'It is saved to Cloud Firestore instantly.',
            action: FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create first service'),
            ),
          ),
        ),
      ];
    }

    if (visible.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MessageState(
            icon: Icons.search_off_rounded,
            title: 'No matching services',
            message: 'Nothing matches "$_query". Try another keyword.',
          ),
        ),
      ];
    }

    // Responsive grid: 1 column on phones, 2–3 on tablets / web.
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
        sliver: SliverGrid(
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 460,
            mainAxisExtent: 176,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final item = visible[index];
              return ServiceCard(
                key: ValueKey(item.id),
                item: item,
                onTap: () => _showDetails(item),
                onEdit: () => _openForm(item),
                onDelete: () => _confirmDelete(item),
              );
            },
            childCount: visible.length,
          ),
        ),
      ),
    ];
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.peach, size: 20),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.textMuted),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}
