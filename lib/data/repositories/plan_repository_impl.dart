import 'dart:convert';

import '../../domain/entities/plan.dart';
import '../../domain/repositories/plan_repository.dart';
import '../datasources/database_helper.dart';
import '../models/plan_model.dart';

class PlanRepositoryImpl implements PlanRepository {
  @override
  Future<List<Plan>> getAllPlans() async {
    final db = await DatabaseHelper.database;
    final maps = await db.query('plans', orderBy: 'date DESC');
    return maps.map((map) => PlanModel.fromJson(_normalizePlanJson(map))).toList();
  }

  @override
  Future<List<Plan>> getPlansByType(PlanType type) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'plans',
      where: 'type = ?',
      whereArgs: [type.name],
      orderBy: 'date DESC',
    );
    return maps.map((map) => PlanModel.fromJson(_normalizePlanJson(map))).toList();
  }

  @override
  Future<List<Plan>> getPlansByDateRange(DateTime start, DateTime end) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'plans',
      where: 'date >= ? AND date <= ?',
      whereArgs: [start.toIso8601String(), end.toIso8601String()],
      orderBy: 'date ASC',
    );
    return maps.map((map) => PlanModel.fromJson(_normalizePlanJson(map))).toList();
  }

  @override
  Future<Plan?> getPlanById(String id) async {
    final db = await DatabaseHelper.database;
    final maps = await db.query(
      'plans',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return PlanModel.fromJson(_normalizePlanJson(maps.first));
  }

  @override
  Future<void> savePlan(Plan plan) async {
    final db = await DatabaseHelper.database;
    final model = PlanModel.fromEntity(plan);
    await db.insert('plans', model.toJson());
  }

  @override
  Future<void> updatePlan(Plan plan) async {
    final db = await DatabaseHelper.database;
    final model = PlanModel.fromEntity(plan);
    await db.update(
      'plans',
      model.toJson(),
      where: 'id = ?',
      whereArgs: [plan.id],
    );
  }

  @override
  Future<void> deletePlan(String id) async {
    final db = await DatabaseHelper.database;
    await db.delete(
      'plans',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<TimelineEntry>> getTimelineEntries(
    DateTime start,
    DateTime end,
  ) async {
    final plans = await getPlansByDateRange(start, end);
    return plans
        .map((plan) => TimelineEntry(
              date: plan.date,
              title: plan.title,
              planType: plan.type,
            ))
        .toList();
  }

  Map<String, dynamic> _normalizePlanJson(Map<String, dynamic> json) {
    // Handle stakeholders stored as JSON string
    return json;
  }
}
