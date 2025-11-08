import 'package:cats_offline/core/di/service_locator.dart';
import 'package:cats_offline/core/router/app_router.dart';
import 'package:cats_offline/cubits/daily_cat/daily_cat_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<DailyCatCubit>()..loadDailyCat(),
      child: const _SplashScreenView(),
    );
  }
}

class _SplashScreenView extends StatelessWidget {
  const _SplashScreenView();

  @override
  Widget build(BuildContext context) {
    return BlocListener<DailyCatCubit, DailyCatState>(
      listener: (context, state) {
        if (state is DailyCatLoadedState) {
          // Navigate to home when cat is loaded, passing the cat as extra
          context.go(AppRoutes.homePath, extra: state.dailyCat);
        } else if (state is DailyCatErrorState) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => AlertDialog(
              title: const Text('Error'),
              content: Text('Failed to load cat: ${state.errorMessage}'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.read<DailyCatCubit>().loadDailyCat();
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.primary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.pets,
                size: 100,
                color: Colors.white,
              ),
              const SizedBox(height: 24),
              Text(
                'Cats App',
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              const CircularProgressIndicator(
                color: Colors.white,
              ),
              const SizedBox(height: 16),
              BlocBuilder<DailyCatCubit, DailyCatState>(
                builder: (context, state) {
                  if (state is DailyCatLoadingState) {
                    return const Text(
                      'Loading cat of the day...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
