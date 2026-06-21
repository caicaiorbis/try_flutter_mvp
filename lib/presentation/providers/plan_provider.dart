import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/repositories/plan_repository_impl.dart';
import '../../domain/entities/plan.dart';
import '../../domain/repositories/plan_repository.dart';

final planRepositoryProvider = Provider<PlanRepository>((ref) {
  return PlanRepositoryImpl();
});

final plansProvider = StateNotifierProvider<PlansNotifier, PlansState>((ref) {
  final repository = ref.watch(planRepositoryProvider);
  return PlansNotifier(repository);
});

final selectedDateProvider = StateProvider<DateTime>((ref) => DateTime.now());

final selectedPlanTypeProvider = StateProvider<PlanType?>((ref) => null);

class PlansState {
  final List<Plan> plans;
  final bool isLoading;
  final String? error;

  PlansState({
    this.plans = const [],
    this.isLoading = false,
    this.error,
  });

  PlansState copyWith({
    List<Plan>? plans,
    bool? isLoading,
    String? error,
  }) {
    return PlansState(
      plans: plans ?? this.plans,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class PlansNotifier extends StateNotifier<PlansState> {
  final PlanRepository _repository;
  final _uuid = const Uuid();

  PlansNotifier(this._repository) : super(PlansState());

  Future<void> loadAllPlans() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final plans = await _repository.getAllPlans();
      state = state.copyWith(plans: plans, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> loadPlansByType(PlanType type) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final plans = await _repository.getPlansByType(type);
      state = state.copyWith(plans: plans, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> loadPlansByDateRange(DateTime start, DateTime end) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final plans = await _repository.getPlansByDateRange(start, end);
      state = state.copyWith(plans: plans, isLoading: false);
    } catch (e) {
      state = state.copyWith(error: e.toString(), isLoading: false);
    }
  }

  Future<void> addPlan({
    required String title,
    String description = '',
    required PlanType type,
    required DateTime date,
  }) async {
    final plan = Plan(
      id: _uuid.v4(),
      title: title,
      description: description,
      type: type,
      date: date,
      createdAt: DateTime.now(),
    );

    try {
      await _repository.savePlan(plan);
      await loadAllPlans();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> updatePlan(Plan plan) async {
    try {
      await _repository.updatePlan(plan.copyWith(updatedAt: DateTime.now()));
      await loadAllPlans();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> deletePlan(String id) async {
    try {
      await _repository.deletePlan(id);
      await loadAllPlans();
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  Future<void> togglePlanCompletion(String id) async {
    final plan = state.plans.firstWhere((p) => p.id == id);
    final updated = plan.copyWith(
      isCompleted: !plan.isCompleted,
      updatedAt: DateTime.now(),
    );
    await updatePlan(updated);
  }

  Future<void> updatePlanProgress(String id, int progress) async {
    final plan = state.plans.firstWhere((p) => p.id == id);
    final updated = plan.copyWith(
      progress: progress,
      updatedAt: DateTime.now(),
    );
    await updatePlan(updated);
  }
}
