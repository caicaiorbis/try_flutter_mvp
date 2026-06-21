import '../entities/plan.dart';

abstract class PlanRepository {
  Future<List<Plan>> getAllPlans();
  Future<List<Plan>> getPlansByType(PlanType type);
  Future<List<Plan>> getPlansByDateRange(DateTime start, DateTime end);
  Future<Plan?> getPlanById(String id);
  Future<void> savePlan(Plan plan);
  Future<void> updatePlan(Plan plan);
  Future<void> deletePlan(String id);
  Future<List<TimelineEntry>> getTimelineEntries(DateTime start, DateTime end);
}
