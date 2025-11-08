import 'package:cats_offline/core/di/service_locator.dart';
import 'package:cats_offline/core/router/app_router.dart';
import 'package:cats_offline/cubits/daily_cat/daily_cat_cubit.dart';
import 'package:cats_offline/data/models/daily_cat.dart';
import 'package:cats_offline/presentation/widgets/cached_image.dart';
import 'package:cats_offline/presentation/widgets/cat_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DailyCatScreen extends StatelessWidget {
  final DailyCat? selectedCat;

  const DailyCatScreen({super.key, this.selectedCat});

  @override
  Widget build(BuildContext context) {
    // If a cat from history (not today's) is passed, show without cubit
    if (selectedCat != null && !selectedCat!.isToday) {
      return _DailyCatScreenView(fixedCat: selectedCat);
    }

    // load today cat from the cubit
    return BlocProvider(
      create: (context) => getIt<DailyCatCubit>()..loadDailyCat(),
      child: const _DailyCatScreenView(),
    );
  }
}

class _DailyCatScreenView extends StatelessWidget {
  final DailyCat? fixedCat;

  const _DailyCatScreenView({this.fixedCat});

  @override
  Widget build(BuildContext context) {
    if (fixedCat != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Cat from History'),
          actions: [
            IconButton(
              icon: const Icon(Icons.history),
              onPressed: () {
                context.push(AppRoutes.dailyCatHistoryPath);
              },
            ),
          ],
        ),
        body: _buildFixedCatView(context, fixedCat!),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cat of the Day'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'History',
            onPressed: () {
              context.push(AppRoutes.dailyCatHistoryPath);
            },
          ),
        ],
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
            DailyCatLoadedState() => _buildDailyCatView(context, state),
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
                        context.read<DailyCatCubit>().loadDailyCat();
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            DailyCatHistoryLoadedState() => const Center(
                child: Text('Use history via menu'),
              ),
          };
        },
      ),
    );
  }

  Widget _buildFixedCatView(BuildContext context, DailyCat dailyCat) {
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DailyCatDateHeader(dailyCat: dailyCat),
            CachedImage(
              localFilePath: dailyCat.localFilePath,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Information',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          _buildInfoRow('ID:', dailyCat.cat.id),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: dailyCat.localFilePath != null
                          ? () {
                              context.push(
                                  AppRoutes.catWebViewPath,
                                  extra: dailyCat.localFilePath);
                            }
                          : null,
                      icon: const Icon(Icons.open_in_browser),
                      label: const Text('Open in browser'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyCatView(BuildContext context, DailyCatLoadedState state) {
    final dailyCat = state.dailyCat;

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DailyCatDateHeader(dailyCat: dailyCat),
            CachedImage(
              localFilePath: dailyCat.localFilePath,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: dailyCat.localFilePath != null
                          ? () {
                              context.push(
                                  AppRoutes.catWebViewPath,
                                  extra: dailyCat.localFilePath);
                            }
                          : null,
                      icon: const Icon(Icons.open_in_browser),
                      label: const Text('Open in browser'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                  if (state.history.length > 1) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          context.push(AppRoutes.dailyCatHistoryPath);
                        },
                        icon: const Icon(Icons.history),
                        label: Text('View full history (${state.history.length})'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.all(16),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (dialogContext) => AlertDialog(
                            title: const Text('Make cat yesterday\'s?'),
                            content: const Text(
                              'This will shift today\'s cat to yesterday. '
                              'If a cat already exists for yesterday, all cats will be shifted back by one day.',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.of(dialogContext).pop();
                                },
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () {
                                  Navigator.of(dialogContext).pop();
                                  context.read<DailyCatCubit>().shiftCatsBackOneDay();
                                },
                                child: const Text('Confirm'),
                              ),
                            ],
                          ),
                        );
                      },
                      icon: const Icon(Icons.calendar_today),
                      label: const Text('Make yesterday\'s cat'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

}
