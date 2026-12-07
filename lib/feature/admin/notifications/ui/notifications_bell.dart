import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:medical_hub/core/themes/app_colors.dart';
import 'package:medical_hub/core/themes/app_spacing.dart';
import 'package:medical_hub/feature/admin/notifications/data/notifications_repository.dart';
import 'package:medical_hub/feature/admin/notifications/logic/notifications_cubit.dart';

class NotificationsBell extends StatelessWidget {
  const NotificationsBell({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => NotificationsCubit(NotificationsRepository()),
      child: const _BellButton(),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton();

  Future<void> _open(BuildContext context) async {
    final cubit = context.read<NotificationsCubit>();
    final router = GoRouter.of(context);

    final route = await showDialog<String>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const _NotificationsPanel(),
      ),
    );

    await cubit.markAllSeen();
    if (route != null) router.go(route);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, state) {
        final count = state.unreadCount;
        return IconButton(
          tooltip: 'Notifications',
          onPressed: () => _open(context),
          icon: Badge(
            isLabelVisible: count > 0,
            backgroundColor: AppColors.error,
            label: Text(count > 9 ? '9+' : '$count'),
            child: const Icon(
              Icons.notifications_none,
              color: AppColors.navy,
            ),
          ),
        );
      },
    );
  }
}

class _NotificationsPanel extends StatelessWidget {
  const _NotificationsPanel();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.only(top: 76, right: AppSpacing.md),
        child: Material(
          color: AppColors.surface,
          elevation: 10,
          shadowColor: Colors.black26,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            side: const BorderSide(color: AppColors.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380, maxHeight: 460),
            child: BlocBuilder<NotificationsCubit, NotificationsState>(
              builder: (context, state) {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.sm + 4,
                        AppSpacing.sm,
                        AppSpacing.sm,
                      ),
                      child: Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Notifications',
                              style: TextStyle(
                                color: AppColors.navy,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: state.unreadCount == 0
                                ? null
                                : () => context
                                .read<NotificationsCubit>()
                                .markAllSeen(),
                            child: const Text('Mark all as read'),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),
                    if (state.items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(AppSpacing.xl),
                        child: Column(
                          children: [
                            Icon(
                              Icons.notifications_off_outlined,
                              size: 40,
                              color: AppColors.lightBlue,
                            ),
                            SizedBox(height: AppSpacing.sm),
                            Text(
                              'No notifications yet',
                              style:
                              TextStyle(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: state.items.length,
                          separatorBuilder: (_, __) => const Divider(
                            height: 1,
                            color: AppColors.border,
                          ),
                          itemBuilder: (context, i) {
                            final item = state.items[i];
                            final unread = state.isUnread(item);
                            return InkWell(
                              onTap: () =>
                                  Navigator.of(context).pop(item.route),
                              child: Container(
                                color: unread
                                    ? AppColors.primary
                                    .withValues(alpha: 0.06)
                                    : null,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.sm + 4,
                                ),
                                child: Row(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: AppColors.lightBlue
                                          .withValues(alpha: 0.5),
                                      child: Icon(
                                        item.icon,
                                        size: 18,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.sm + 4),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: TextStyle(
                                              color: AppColors.navy,
                                              fontWeight: unread
                                                  ? FontWeight.w800
                                                  : FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.subtitle,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            _ago(item.time),
                                            style: const TextStyle(
                                              color: AppColors.textSecondary,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (unread)
                                      Container(
                                        margin: const EdgeInsets.only(
                                          top: 6,
                                          left: AppSpacing.sm,
                                        ),
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

String _ago(DateTime time) {
  final diff = DateTime.now().difference(time);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return '${time.day}/${time.month}/${time.year}';
}