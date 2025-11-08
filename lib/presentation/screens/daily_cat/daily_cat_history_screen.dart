import 'package:cats_offline/core/di/service_locator.dart';
import 'package:cats_offline/core/router/app_router.dart';
import 'package:cats_offline/cubits/daily_cat/daily_cat_cubit.dart';
import 'package:cats_offline/data/models/daily_cat.dart';
import 'package:cats_offline/presentation/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DailyCatHistoryScreen extends StatelessWidget {
  const DailyCatHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<DailyCatCubit>()..loadHistory(),
      child: const _DailyCatHistoryScreenView(),
    );
  }
}

class _DailyCatHistoryScreenView extends StatelessWidget {
  const _DailyCatHistoryScreenView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cat History'),
      ),
      body: BlocBuilder<DailyCatCubit, DailyCatState>(
        builder: (context, state) {
          return switch (state) {
            DailyCatInitialState() => const Center(
                child: Text('Initializing...'),
              ),
            DailyCatLoadingState() => const Center(
                child: CircularProgressIndicator(),
              ),
            DailyCatHistoryLoadedState() => _buildHistoryList(context, state.history),
            DailyCatErrorState() => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text(
                      'Error: ${state.errorMessage}',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<DailyCatCubit>().loadHistory();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            DailyCatLoadedState() => _buildHistoryList(context, state.history),
          };
        },
      ),
    );
  }

  Widget _buildHistoryList(BuildContext context, List<DailyCat> history) {
    if (history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.history, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            Text(
              'History is empty',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text('Open "Cat of the Day" to start collecting history'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final dailyCat = history[index];
        final isToday = dailyCat.isToday;

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: ListTile(
            minTileHeight: 70,
            leading: SizedBox(
              width: 56,
              height: 56,
              child: Stack(
                children: [
                  ClipOval(
                    child: CachedImage(
                      localFilePath: dailyCat.localFilePath,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    ),
                  ),
                  if (isToday)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.green,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.star,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            title: Row(
              children: [
                Text(dailyCat.formattedDate),
                if (isToday) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'Today',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            subtitle: Row(
              children: [
                const Icon(Icons.access_time, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(
                  dailyCat.formattedTime,
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.homePath, extra: dailyCat),
          ),
        );
      },
    );
  }
}
