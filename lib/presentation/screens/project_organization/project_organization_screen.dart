import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/project.dart';
import '../../providers/project_provider.dart';

class ProjectOrganizationScreen extends ConsumerStatefulWidget {
  const ProjectOrganizationScreen({super.key});

  @override
  ConsumerState<ProjectOrganizationScreen> createState() =>
      _ProjectOrganizationScreenState();
}

class _ProjectOrganizationScreenState
    extends ConsumerState<ProjectOrganizationScreen> {
  final _teamsTokenController = TextEditingController();
  final _outlookTokenController = TextEditingController();
  final _sharepointUrlController = TextEditingController();
  final _sharepointTokenController = TextEditingController();
  final _sharepointPathController = TextEditingController();

  @override
  void dispose() {
    _teamsTokenController.dispose();
    _outlookTokenController.dispose();
    _sharepointUrlController.dispose();
    _sharepointTokenController.dispose();
    _sharepointPathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final projectsState = ref.watch(projectsProvider);
    final selectedProject = ref.watch(selectedProjectProvider);
    final itemsState = ref.watch(projectItemsProvider);

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          child: Row(
            children: [
              const Icon(Icons.folder_special, size: 28),
              const SizedBox(width: 12),
              const Text(
                '项目信息整理',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () => _showAddProjectDialog(context),
                icon: const Icon(Icons.add),
                label: const Text('新建项目'),
              ),
            ],
          ),
        ),

        // Main content
        Expanded(
          child: Row(
            children: [
              // Project list
              SizedBox(
                width: 300,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        '项目列表 (${projectsState.projects.length})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      child: projectsState.isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : projectsState.projects.isEmpty
                              ? const Center(
                                  child: Text('暂无项目'),
                                )
                              : ListView.builder(
                                  itemCount: projectsState.projects.length,
                                  itemBuilder: (context, index) {
                                    final project = projectsState.projects[index];
                                    final isSelected =
                                        selectedProject?.id == project.id;

                                    return Card(
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      color: isSelected
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withOpacity(0.1)
                                          : null,
                                      child: ListTile(
                                        selected: isSelected,
                                        leading: Icon(
                                          Icons.folder,
                                          color: _getProjectStatusColor(
                                              project.status),
                                        ),
                                        title: Text(
                                          project.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        subtitle: Text(
                                          project.description,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        onTap: () {
                                          ref
                                              .read(selectedProjectProvider
                                                  .notifier)
                                              .state = project;
                                          ref
                                              .read(projectItemsProvider
                                                  .notifier)
                                              .loadProjectItems(project.id);
                                        },
                                        trailing: PopupMenuButton<String>(
                                          onSelected: (value) {
                                            if (value == 'delete') {
                                              _deleteProject(project.id);
                                            }
                                          },
                                          itemBuilder: (context) => [
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Text('删除'),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ],
                ),
              ),

              const VerticalDivider(width: 1),

              // Project details
              Expanded(
                child: selectedProject == null
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.folder_open,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              '选择或创建一个项目',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : _buildProjectDetails(selectedProject, itemsState),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProjectDetails(Project project, ProjectItemsState itemsState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Project header
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      project.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (project.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        project.description,
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                    if (project.stakeholders.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 4,
                        children: project.stakeholders.map((s) {
                          return Chip(
                            label: Text(s, style: const TextStyle(fontSize: 10)),
                            padding: EdgeInsets.zero,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              _buildProjectStatusBadge(project.status),
            ],
          ),
        ),

        const Divider(),

        // Data source tabs
        Expanded(
          child: DefaultTabController(
            length: 3,
            child: Column(
              children: [
                const TabBar(
                  tabs: [
                    Tab(text: 'Teams'),
                    Tab(text: 'Outlook'),
                    Tab(text: 'SharePoint'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _buildTeamsTab(),
                      _buildOutlookTab(),
                      _buildSharePointTab(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        // Project items list
        Container(
          height: 200,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Colors.grey[300]!)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  '已关联项目 (${itemsState.items.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                child: itemsState.items.isEmpty
                    ? const Center(child: Text('暂无关联项'))
                    : ListView.builder(
                        itemCount: itemsState.items.length,
                        itemBuilder: (context, index) {
                          final item = itemsState.items[index];
                          return ListTile(
                            dense: true,
                            leading: Icon(
                              _getItemTypeIcon(item.type),
                              size: 20,
                            ),
                            title: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              item.sender ?? '',
                              maxLines: 1,
                            ),
                            trailing: item.date != null
                                ? Text(
                                    DateFormat('MM/dd').format(item.date!),
                                    style: const TextStyle(fontSize: 12),
                                  )
                                : null,
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTeamsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Microsoft Teams 配置',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _teamsTokenController,
                    decoration: const InputDecoration(
                      labelText: '访问令牌',
                      hintText: '输入 Microsoft Graph API 访问令牌',
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => _fetchTeamsMessages(),
                    icon: const Icon(Icons.sync),
                    label: const Text('获取并分析 Teams 消息'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '说明',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '1. 在 Azure Portal 创建应用注册，获取 Microsoft Graph API 权限\n'
                    '2. 请求 Chat.Read.All 或 ChannelMessage.Read.All 权限\n'
                    '3. 使用 OAuth2 获取访问令牌\n'
                    '4. 系统将自动分析消息内容，提取项目信息',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOutlookTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Outlook 邮件配置',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _outlookTokenController,
                    decoration: const InputDecoration(
                      labelText: '访问令牌',
                      hintText: '输入 Microsoft Graph API 访问令牌',
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => _fetchOutlookEmails(),
                    icon: const Icon(Icons.sync),
                    label: const Text('获取并分析邮件'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '说明',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '1. 请求 Mail.Read 权限\n'
                    '2. 使用 OAuth2 获取访问令牌\n'
                    '3. 系统将自动分析邮件主题和内容，提取项目信息',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSharePointTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SharePoint 配置',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _sharepointUrlController,
                    decoration: const InputDecoration(
                      labelText: 'SharePoint 站点 URL',
                      hintText: 'https://yourcompany.sharepoint.com/sites/yoursite',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _sharepointTokenController,
                    decoration: const InputDecoration(
                      labelText: '访问令牌',
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _sharepointPathController,
                    decoration: const InputDecoration(
                      labelText: '文件夹路径',
                      hintText: 'Shared Documents/项目文档',
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => _fetchSharePointFiles(),
                    icon: const Icon(Icons.sync),
                    label: const Text('获取并分析文件'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getProjectStatusColor(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.active:
        return Colors.green;
      case ProjectStatus.onHold:
        return Colors.orange;
      case ProjectStatus.completed:
        return Colors.blue;
      case ProjectStatus.cancelled:
        return Colors.grey;
    }
  }

  Widget _buildProjectStatusBadge(ProjectStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: _getProjectStatusColor(status).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        _getProjectStatusLabel(status),
        style: TextStyle(
          color: _getProjectStatusColor(status),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _getProjectStatusLabel(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.active:
        return '进行中';
      case ProjectStatus.onHold:
        return '暂停';
      case ProjectStatus.completed:
        return '已完成';
      case ProjectStatus.cancelled:
        return '已取消';
    }
  }

  IconData _getItemTypeIcon(ProjectItemType type) {
    switch (type) {
      case ProjectItemType.teamsMessage:
        return Icons.chat;
      case ProjectItemType.outlookEmail:
        return Icons.email;
      case ProjectItemType.sharepointFile:
        return Icons.description;
    }
  }

  Future<void> _showAddProjectDialog(BuildContext context) async {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final stakeholdersController = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('新建项目'),
          content: SizedBox(
            width: 400,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '项目名称',
                    hintText: '输入项目名称',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: '项目描述',
                    hintText: '输入项目描述',
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: stakeholdersController,
                  decoration: const InputDecoration(
                    labelText: '相关人员 (逗号分隔)',
                    hintText: '张三, 李四',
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
              onPressed: () async {
                if (nameController.text.trim().isNotEmpty) {
                  final stakeholders = stakeholdersController.text
                      .split(',')
                      .map((s) => s.trim())
                      .where((s) => s.isNotEmpty)
                      .toList();

                  final project =
                      await ref.read(projectsProvider.notifier).addProject(
                            name: nameController.text.trim(),
                            description: descController.text.trim(),
                            stakeholders: stakeholders,
                          );

                  if (project != null && mounted) {
                    ref.read(selectedProjectProvider.notifier).state = project;
                  }

                  if (mounted) {
                    Navigator.pop(context);
                  }
                }
              },
              child: const Text('创建'),
            ),
          ],
        );
      },
    );
  }

  void _deleteProject(String id) {
    ref.read(projectsProvider.notifier).deleteProject(id);
    final selected = ref.read(selectedProjectProvider);
    if (selected?.id == id) {
      ref.read(selectedProjectProvider.notifier).state = null;
    }
  }

  Future<void> _fetchTeamsMessages() async {
    final project = ref.read(selectedProjectProvider);
    if (project == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择一个项目')),
      );
      return;
    }

    final token = _teamsTokenController.text.trim();
    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入访问令牌')),
      );
      return;
    }

    await ref.read(projectItemsProvider.notifier).fetchAndProcessTeamsMessages(
          token,
          [], // All channels
          project.id,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teams 消息获取完成')),
      );
    }
  }

  Future<void> _fetchOutlookEmails() async {
    final project = ref.read(selectedProjectProvider);
    if (project == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择一个项目')),
      );
      return;
    }

    final token = _outlookTokenController.text.trim();
    if (token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入访问令牌')),
      );
      return;
    }

    await ref.read(projectItemsProvider.notifier).fetchAndProcessEmails(
          token,
          '',
          project.id,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('邮件获取完成')),
      );
    }
  }

  Future<void> _fetchSharePointFiles() async {
    final project = ref.read(selectedProjectProvider);
    if (project == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先选择一个项目')),
      );
      return;
    }

    final url = _sharepointUrlController.text.trim();
    final token = _sharepointTokenController.text.trim();
    final path = _sharepointPathController.text.trim();

    if (url.isEmpty || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写 SharePoint 配置')),
      );
      return;
    }

    await ref.read(projectItemsProvider.notifier).fetchAndProcessSharePointFiles(
          token,
          url,
          path,
          project.id,
        );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('SharePoint 文件获取完成')),
      );
    }
  }
}
