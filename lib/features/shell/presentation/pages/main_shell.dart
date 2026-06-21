import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/storage_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../application/presentation/pages/my_applications_page.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../job_post/presentation/pages/job_feed_page.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../recruiter/presentation/pages/manage_applicants_page.dart';
import '../../../recruiter/presentation/pages/post_job_page.dart';
import '../../../saved_jobs/presentation/pages/saved_jobs_page.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  final String role; // ← receive from router

  const MainShell({
    super.key,
    required this.child,
    required this.role,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell>
    with SingleTickerProviderStateMixin {
  int _currentIndex = 0;

  // Remove _loadRole() — role comes from widget.role now

  List<_NavItem> get _navItems {
    if (widget.role == 'Recruiter') {
      return [
        _NavItem(
          icon: Icons.work_outline,
          activeIcon: Icons.work_rounded,
          label: 'Jobs',
          page: const JobFeedPage(),
        ),
        _NavItem(
          icon: Icons.add_circle_outline,
          activeIcon: Icons.add_circle_rounded,
          label: 'Post Job',
          page: const PostJobPage(),
        ),
        _NavItem(
          icon: Icons.people_outline,
          activeIcon: Icons.people_rounded,
          label: 'Applicants',
          page: const ManageApplicantsPage(),
        ),
        _NavItem(
          icon: Icons.person_outline,
          activeIcon: Icons.person_rounded,
          label: 'Profile',
          page: const ProfilePage(),
        ),
      ];
    }

    return [
      _NavItem(
        icon: Icons.work_outline,
        activeIcon: Icons.work_rounded,
        label: 'Jobs',
        page: const JobFeedPage(),
      ),
      _NavItem(
        icon: Icons.bookmark_outline,
        activeIcon: Icons.bookmark_rounded,
        label: 'Saved',
        page: const SavedJobsPage(),
      ),
      _NavItem(
        icon: Icons.assignment_outlined,
        activeIcon: Icons.assignment_rounded,
        label: 'Applications',
        page: const MyApplicationsPage(),
      ),
      _NavItem(
        icon: Icons.person_outline,
        activeIcon: Icons.person_rounded,
        label: 'Profile',
        page: const ProfilePage(),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final items = _navItems;

    return BlocProvider<AuthBloc>(
      create: (_) => sl<AuthBloc>(),
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) {
            context.go('/login');
          }
        },
        child: Scaffold(
          body: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.03, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey(_currentIndex),
              child: items[_currentIndex].page,
            ),
          ),
          bottomNavigationBar: _AnimatedBottomNav(
            items: items,
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Widget page;

  _NavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.page,
  });
}

class _AnimatedBottomNav extends StatelessWidget {
  final List<_NavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _AnimatedBottomNav({
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          top: BorderSide(color: AppTheme.border, width: 0.5),
        ),
      ),
      child: SafeArea(
        child: SizedBox(
          height: 60,
          child: Row(
            children: items.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final isSelected = index == currentIndex;

              return Expanded(
                child: _NavTabItem(
                  item: item,
                  isSelected: isSelected,
                  onTap: () => onTap(index),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatefulWidget {
  final _NavItem item;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavTabItem({
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_NavTabItem> createState() => _NavTabItemState();
}

class _NavTabItemState extends State<_NavTabItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      value: widget.isSelected ? 1.0 : 0.0,
    );
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void didUpdateWidget(_NavTabItem old) {
    super.didUpdateWidget(old);
    if (widget.isSelected != old.isSelected) {
      widget.isSelected ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1 * _controller.value),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: ScaleTransition(
                  scale: widget.isSelected
                      ? _scaleAnim
                      : const AlwaysStoppedAnimation(1.0),
                  child: Icon(
                    widget.isSelected
                        ? widget.item.activeIcon
                        : widget.item.icon,
                    size: 22,
                    color: widget.isSelected
                        ? AppTheme.primary
                        : AppTheme.textSecondary,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 2),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 200),
            style: TextStyle(
              fontSize: 11,
              fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w400,
              color:
                  widget.isSelected ? AppTheme.primary : AppTheme.textSecondary,
            ),
            child: Text(widget.item.label),
          ),
        ],
      ),
    );
  }
}
