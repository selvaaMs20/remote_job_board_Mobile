import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:remote_job_board/features/job_post/domain/entities/job_post_entity.dart';
import 'package:remote_job_board/features/job_post/presentation/pages/job_feed_shimmer.dart';
import 'package:remote_job_board/features/job_post/presentation/pages/job_filter_sheet.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/job_feed_bloc.dart';
import '../bloc/job_feed_event.dart';
import '../bloc/job_feed_state.dart';
import '../widgets/job_card.dart';

class JobFeedPage extends StatelessWidget {
  const JobFeedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthBloc>()),
        BlocProvider(
          create: (_) => sl<JobFeedBloc>()..add(JobFeedStarted()),
        ),
      ],
      child: const _JobFeedView(),
    );
  }
}

class _JobFeedView extends StatefulWidget {
  const _JobFeedView();

  @override
  State<_JobFeedView> createState() => _JobFeedViewState();
}

class _JobFeedViewState extends State<_JobFeedView> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<JobFeedBloc>().add(JobFeedLoadMore());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          context.go('/login');
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          title: const Text(
            'Remote Jobs',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          backgroundColor: AppTheme.surface,
          actions: [
            IconButton(
              icon: const Icon(Icons.assignment_outlined),
              tooltip: 'My Applications',
              onPressed: () => context.push('/my-applications'),
            ),
          ],
        ),
        body: Column(
          children: [
            _SearchAndFilterBar(searchController: _searchController),
            _ActiveFiltersRow(),
            Expanded(
              child: BlocBuilder<JobFeedBloc, JobFeedState>(
                builder: (context, state) {
                  if (state.status == JobFeedStatus.loading) {
                    return const JobFeedShimmer();
                  }

                  if (state.status == JobFeedStatus.failure) {
                    return _ErrorView(
                      message: state.errorMessage ?? 'Something went wrong',
                      onRetry: () =>
                          context.read<JobFeedBloc>().add(JobFeedRefreshed()),
                    );
                  }

                  if (state.jobs.isEmpty) {
                    return _EmptyView(
                      hasFilters: state.hasActiveFilters,
                      onClear: () => context
                          .read<JobFeedBloc>()
                          .add(JobFeedFiltersCleared()),
                    );
                  }

                  return RefreshIndicator(
                    color: AppTheme.primary,
                    onRefresh: () async =>
                        context.read<JobFeedBloc>().add(JobFeedRefreshed()),
                    child: _AnimatedJobList(
                      jobs: state.jobs,
                      isLoadingMore: state.status == JobFeedStatus.loadingMore,
                      scrollController: _scrollController,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchAndFilterBar extends StatelessWidget {
  final TextEditingController searchController;

  const _SearchAndFilterBar({required this.searchController});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: 'Search jobs, companies...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: BlocBuilder<JobFeedBloc, JobFeedState>(
                  builder: (context, state) {
                    if (state.searchQuery?.isNotEmpty == true) {
                      return IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          searchController.clear();
                          context
                              .read<JobFeedBloc>()
                              .add(JobFeedSearchChanged(''));
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onChanged: (value) {
                context.read<JobFeedBloc>().add(JobFeedSearchChanged(value));
              },
            ),
          ),
          const SizedBox(width: 10),
          BlocBuilder<JobFeedBloc, JobFeedState>(
            builder: (context, state) {
              return Badge(
                isLabelVisible: state.hasActiveFilters,
                child: IconButton(
                  onPressed: () => _showFilterSheet(context),
                  icon: const Icon(Icons.tune_outlined),
                  style: IconButton.styleFrom(
                    backgroundColor: AppTheme.background,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: AppTheme.border),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    final bloc = context.read<JobFeedBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => BlocProvider.value(
        value: bloc,
        child: const JobFilterSheet(),
      ),
    );
  }
}

class _ActiveFiltersRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JobFeedBloc, JobFeedState>(
      builder: (context, state) {
        final filters = <String>[];
        if (state.workModeFilter != null) filters.add(state.workModeFilter!);
        if (state.jobTypeFilter != null) filters.add(state.jobTypeFilter!);
        if (state.experienceLevelFilter != null) {
          filters.add(state.experienceLevelFilter!);
        }

        if (filters.isEmpty) return const SizedBox.shrink();

        return Container(
          color: AppTheme.surface,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 8,
                  children: filters
                      .map((f) => Chip(
                            label:
                                Text(f, style: const TextStyle(fontSize: 12)),
                            backgroundColor: AppTheme.primary.withOpacity(0.1),
                            labelStyle:
                                const TextStyle(color: AppTheme.primary),
                            deleteIconColor: AppTheme.primary,
                            onDeleted: () => context
                                .read<JobFeedBloc>()
                                .add(JobFeedFiltersCleared()),
                          ))
                      .toList(),
                ),
              ),
              TextButton(
                onPressed: () =>
                    context.read<JobFeedBloc>().add(JobFeedFiltersCleared()),
                child: const Text('Clear all'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppTheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  final bool hasFilters;
  final VoidCallback onClear;

  const _EmptyView({required this.hasFilters, required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.work_off_outlined,
                size: 64, color: AppTheme.textSecondary),
            const SizedBox(height: 16),
            Text(
              hasFilters
                  ? 'No jobs match your filters'
                  : 'No jobs available right now',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              hasFilters
                  ? 'Try adjusting your search or filters'
                  : 'Check back soon for new opportunities',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            if (hasFilters) ...[
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: onClear,
                child: const Text('Clear filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AnimatedJobList extends StatefulWidget {
  final List<JobPostEntity> jobs;
  final bool isLoadingMore;
  final ScrollController scrollController;

  const _AnimatedJobList({
    required this.jobs,
    required this.isLoadingMore,
    required this.scrollController,
  });

  @override
  State<_AnimatedJobList> createState() => _AnimatedJobListState();
}

class _AnimatedJobListState extends State<_AnimatedJobList>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
  }

  @override
  void didUpdateWidget(_AnimatedJobList oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Re-animate when new page loads
    if (widget.jobs.length != oldWidget.jobs.length) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: widget.scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: widget.jobs.length + (widget.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == widget.jobs.length) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        // Staggered animation — each card slides in with delay
        final delay = (index % 10) * 0.06;
        final animation = CurvedAnimation(
          parent: _controller,
          curve: Interval(
            delay.clamp(0.0, 0.8),
            (delay + 0.4).clamp(0.0, 1.0),
            curve: Curves.easeOutCubic,
          ),
        );

        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.1),
              end: Offset.zero,
            ).animate(animation),
            child: JobCard(job: widget.jobs[index]),
          ),
        );
      },
    );
  }
}
