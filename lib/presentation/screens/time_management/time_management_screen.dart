import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/plan.dart';
import '../../providers/plan_provider.dart';

class TimeManagementScreen extends ConsumerStatefulWidget {
  const TimeManagementScreen({super.key});

  @override
  ConsumerState<TimeManagementScreen> createState() => _TimeManagementScreenState();
}

class _TimeManagementScreenState extends ConsumerState<TimeManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  CalendarFormat _calendarFormat = CalendarFormat.month;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final plansState = ref.watch(plansProvider);

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, size: 28),
              const SizedBox(width: 12),
              const Text(
                '时间管理',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showAddPlanDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('添加计划'),
              ),
            ],
          ),
        ),

        // Tab Bar
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '年计划'),
            Tab(text: '月计划'),
            Tab(text: '日计划'),
            Tab(text: '时间轴'),
          ],
        ),

        // Tab Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildYearlyView(plansState),
              _buildMonthlyView(plansState),
              _buildDailyView(plansState),
              _buildTimelineView(plansState),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildYearlyView(PlansState state) {
    final yearlyPlans = state.plans.where((p) => p.type == PlanType.yearly).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Year selector
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _focusedDay = DateTime(_focusedDay.year - 1);
                      });
                    },
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Text(
                    '${_focusedDay.year}年',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _focusedDay = DateTime(_focusedDay.year + 1);
                      });
                    },
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
          ),

          // Month grid
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 1.5,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              final month = index + 1;
              final monthPlans = yearlyPlans.where((p) => p.date.month == month).toList();
              final completedCount = monthPlans.where((p) => p.isCompleted).length;

              return Card(
                color: monthPlans.isEmpty
                    ? null
                    : completedCount == monthPlans.length
                        ? Colors.green[50]
                        : Colors.orange[50],
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _focusedDay = DateTime(_focusedDay.year, month, 1);
                      _tabController.animateTo(1); // Switch to monthly view
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$month月',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (monthPlans.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            '$completedCount/${monthPlans.length}',
                            style: TextStyle(
                              fontSize: 12,
                              color: completedCount == monthPlans.length
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          // Yearly plans list
          const SizedBox(height: 16),
          const Text(
            '年度目标',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...yearlyPlans.map((plan) => _buildPlanCard(plan)),
        ],
      ),
    );
  }

  Widget _buildMonthlyView(PlansState state) {
    final monthlyPlans = state.plans.where((p) => p.type == PlanType.monthly).toList();
    final filteredPlans = monthlyPlans.where((p) =>
        p.date.year == _focusedDay.year && p.date.month == _focusedDay.month).toList();

    return Row(
      children: [
        // Calendar
        Expanded(
          flex: 2,
          child: Card(
            margin: const EdgeInsets.all(16),
            child: TableCalendar(
              firstDay: DateTime(2020),
              lastDay: DateTime(2030),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              calendarFormat: _calendarFormat,
              onFormatChanged: (format) {
                setState(() {
                  _calendarFormat = format;
                });
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              onPageChanged: (focusedDay) {
                setState(() {
                  _focusedDay = focusedDay;
                });
              },
              calendarStyle: const CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: Colors.blue,
                  shape: BoxShape.circle,
                ),
                selectedDecoration: BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: true,
                titleCentered: true,
              ),
            ),
          ),
        ),

        // Plans for selected month
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  '${_focusedDay.year}年${_focusedDay.month}月计划',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Expanded(
                child: filteredPlans.isEmpty
                    ? const Center(
                        child: Text('暂无月计划'),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredPlans.length,
                        itemBuilder: (context, index) {
                          return _buildPlanCard(filteredPlans[index]);
                        },
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDailyView(PlansState state) {
    final dailyPlans = state.plans.where((p) => p.type == PlanType.daily).toList();
    final filteredPlans = dailyPlans.where((p) =>
        p.date.year == _selectedDay.year &&
        p.date.month == _selectedDay.month &&
        p.date.day == _selectedDay.day).toList();

    return Row(
      children: [
        // Date picker
        SizedBox(
          width: 200,
          child: Card(
            margin: const EdgeInsets.all(16),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    DateFormat('yyyy年MM月').format(_selectedDay),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: TableCalendar(
                    firstDay: DateTime(2020),
                    lastDay: DateTime(2030),
                    focusedDay: _focusedDay,
                    selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                    onDaySelected: (selectedDay, focusedDay) {
                      setState(() {
                        _selectedDay = selectedDay;
                        _focusedDay = focusedDay;
                      });
                    },
                    calendarStyle: const CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      selectedDecoration: BoxDecoration(
                        color: Colors.orange,
                        shape: BoxShape.circle,
                      ),
                    ),
                    headerVisible: false,
                    daysOfWeekHeight: 20,
                    rowHeight: 40,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Daily plans
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.today, size: 24),
                    const SizedBox(width: 8),
                    Text(
                      DateFormat('yyyy年MM月dd日').format(_selectedDay),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: filteredPlans.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.event_available,
                                size: 64,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '今日无计划',
                                style: TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 8),
                              TextButton.icon(
                                onPressed: () => _showAddPlanDialog(
                                  context,
                                  defaultDate: _selectedDay,
                                  defaultType: PlanType.daily,
                                ),
                                icon: const Icon(Icons.add),
                                label: const Text('添加日计划'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredPlans.length,
                          itemBuilder: (context, index) {
                            return _buildPlanCard(filteredPlans[index]);
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineView(PlansState state) {
    final sortedPlans = List<Plan>.from(state.plans)
      ..sort((a, b) => a.date.compareTo(b.date));

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedPlans.length,
      itemBuilder: (context, index) {
        final plan = sortedPlans[index];
        final isLast = index == sortedPlans.length - 1;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline indicator
            SizedBox(
              width: 60,
              child: Column(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: plan.isCompleted ? Colors.green : Colors.orange,
                      shape: BoxShape.circle,
                    ),
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 80,
                      color: Colors.grey[300],
                    ),
                ],
              ),
            ),

            // Date and plan
            Expanded(
              child: Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: _getPlanTypeColor(plan.type).withOpacity(0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _getPlanTypeLabel(plan.type),
                              style: TextStyle(
                                fontSize: 10,
                                color: _getPlanTypeColor(plan.type),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('MM月dd日').format(plan.date),
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        plan.title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          decoration: plan.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      if (plan.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          plan.description,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                      if (plan.progress > 0) ...[
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: plan.progress / 100,
                          backgroundColor: Colors.grey[200],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${plan.progress}%',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPlanCard(Plan plan) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Checkbox(
          value: plan.isCompleted,
          onChanged: (value) {
            ref.read(plansProvider.notifier).togglePlanCompletion(plan.id);
          },
        ),
        title: Text(
          plan.title,
          style: TextStyle(
            decoration: plan.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (plan.description.isNotEmpty)
              Text(
                plan.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getPlanTypeColor(plan.type).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    _getPlanTypeLabel(plan.type),
                    style: TextStyle(
                      fontSize: 10,
                      color: _getPlanTypeColor(plan.type),
                    ),
                  ),
                ),
                if (plan.progress > 0) ...[
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 100,
                    child: LinearProgressIndicator(
                      value: plan.progress / 100,
                      backgroundColor: Colors.grey[200],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'delete') {
              _deletePlan(plan.id);
            } else if (value == 'edit') {
              _showEditPlanDialog(context, plan);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'edit', child: Text('编辑')),
            const PopupMenuItem(value: 'delete', child: Text('删除')),
          ],
        ),
      ),
    );
  }

  Color _getPlanTypeColor(PlanType type) {
    switch (type) {
      case PlanType.yearly:
        return Colors.blue;
      case PlanType.monthly:
        return Colors.orange;
      case PlanType.daily:
        return Colors.green;
    }
  }

  String _getPlanTypeLabel(PlanType type) {
    switch (type) {
      case PlanType.yearly:
        return '年度';
      case PlanType.monthly:
        return '月度';
      case PlanType.daily:
        return '日计划';
    }
  }

  Future<void> _showAddPlanDialog(
    BuildContext context, {
    DateTime? defaultDate,
    PlanType? defaultType,
  }) async {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    PlanType selectedType = defaultType ?? PlanType.daily;
    DateTime selectedDate = defaultDate ?? DateTime.now();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('添加计划'),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: '计划标题',
                        hintText: '输入计划标题',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: '描述 (可选)',
                        hintText: '输入计划描述',
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<PlanType>(
                      value: selectedType,
                      decoration: const InputDecoration(
                        labelText: '计划类型',
                      ),
                      items: PlanType.values.map((type) {
                        return DropdownMenuItem(
                          value: type,
                          child: Text(_getPlanTypeLabel(type)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedType = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('日期'),
                      subtitle: Text(DateFormat('yyyy年MM月dd日').format(selectedDate)),
                      trailing: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedDate = picked;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      ref.read(plansProvider.notifier).addPlan(
                            title: titleController.text.trim(),
                            description: descController.text.trim(),
                            type: selectedType,
                            date: selectedDate,
                          );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('添加'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showEditPlanDialog(BuildContext context, Plan plan) async {
    final titleController = TextEditingController(text: plan.title);
    final descController = TextEditingController(text: plan.description);
    int progress = plan.progress;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('编辑计划'),
              content: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: '计划标题',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: '描述 (可选)',
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text('进度: '),
                        Expanded(
                          child: Slider(
                            value: progress.toDouble(),
                            min: 0,
                            max: 100,
                            divisions: 10,
                            label: '$progress%',
                            onChanged: (value) {
                              setState(() {
                                progress = value.round();
                              });
                            },
                          ),
                        ),
                        Text('$progress%'),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('取消'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      ref.read(plansProvider.notifier).updatePlan(
                            plan.copyWith(
                              title: titleController.text.trim(),
                              description: descController.text.trim(),
                              progress: progress,
                            ),
                          );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('保存'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deletePlan(String id) {
    ref.read(plansProvider.notifier).deletePlan(id);
  }
}
