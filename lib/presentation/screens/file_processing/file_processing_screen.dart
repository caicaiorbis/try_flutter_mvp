import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:desktop_drop/desktop_drop.dart';

import '../../providers/file_processing_provider.dart';

class FileProcessingScreen extends ConsumerStatefulWidget {
  const FileProcessingScreen({super.key});

  @override
  ConsumerState<FileProcessingScreen> createState() => _FileProcessingScreenState();
}

class _FileProcessingScreenState extends ConsumerState<FileProcessingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _sharePointUrlController = TextEditingController();
  final _sharePointTokenController = TextEditingController();
  final _localPathController = TextEditingController();
  final _outputPathController = TextEditingController();
  bool _isDragging = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _sharePointUrlController.dispose();
    _sharePointTokenController.dispose();
    _localPathController.dispose();
    _outputPathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sqlFilesState = ref.watch(sqlFilesProvider);
    final processingResult = ref.watch(processingResultProvider);

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
          child: Row(
            children: [
              const Icon(Icons.folder_copy, size: 28),
              const SizedBox(width: 12),
              const Text(
                '文件处理',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (sqlFilesState.files.isNotEmpty)
                ElevatedButton.icon(
                  onPressed: () => _exportFiles(context),
                  icon: const Icon(Icons.download),
                  label: const Text('导出SQL文件'),
                ),
            ],
          ),
        ),

        // Tab Bar
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'SharePoint', icon: Icon(Icons.cloud)),
            Tab(text: '本地文件', icon: Icon(Icons.folder)),
          ],
        ),

        // Tab Content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildSharePointTab(sqlFilesState),
              _buildLocalFileTab(sqlFilesState),
            ],
          ),
        ),

        // Results Panel
        if (sqlFilesState.files.isNotEmpty || processingResult != null)
          _buildResultsPanel(sqlFilesState, processingResult),
      ],
    );
  }

  Widget _buildSharePointTab(SqlFilesState state) {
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
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _sharePointUrlController,
                    decoration: const InputDecoration(
                      labelText: 'SharePoint URL',
                      hintText: 'https://yourcompany.sharepoint.com/sites/yoursite',
                      prefixIcon: Icon(Icons.link),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _sharePointTokenController,
                    decoration: const InputDecoration(
                      labelText: '访问令牌 (Access Token)',
                      hintText: 'OAuth2 访问令牌',
                      prefixIcon: Icon(Icons.key),
                    ),
                    obscureText: true,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: state.isLoading ? null : () => _processSharePoint(),
                        icon: state.isLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.search),
                        label: const Text('扫描SQL文件'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          _sharePointUrlController.clear();
                          _sharePointTokenController.clear();
                        },
                        child: const Text('清除'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (state.error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Card(
                color: Colors.red[50],
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Icon(Icons.error, color: Colors.red),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildLocalFileTab(SqlFilesState state) {
    return DropTarget(
      onDragEntered: (_) => setState(() => _isDragging = true),
      onDragExited: (_) => setState(() => _isDragging = false),
      onDragDone: (details) {
        setState(() => _isDragging = false);
        if (details.files.isNotEmpty) {
          _localPathController.text = details.files.first.path;
        }
      },
      child: SingleChildScrollView(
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
                      '本地文件夹',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _localPathController,
                            decoration: const InputDecoration(
                              labelText: '文件夹路径',
                              hintText: '选择或拖拽文件夹到此处',
                              prefixIcon: Icon(Icons.folder_open),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: () => _pickDirectory(),
                          icon: const Icon(Icons.folder_open),
                          tooltip: '选择文件夹',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: state.isLoading ? null : () => _processLocalDirectory(),
                          icon: state.isLoading
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.search),
                          label: const Text('扫描SQL文件'),
                        ),
                        const SizedBox(width: 8),
                        TextButton(
                          onPressed: () => _localPathController.clear(),
                          child: const Text('清除'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              color: _isDragging ? Colors.blue[50] : null,
              child: Container(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      _isDragging ? Icons.file_download : Icons.folder_copy,
                      size: 48,
                      color: _isDragging ? Colors.blue : Colors.grey,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _isDragging ? '释放以添加文件夹' : '拖拽文件夹到此处',
                      style: TextStyle(
                        color: _isDragging ? Colors.blue : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Card(
                  color: Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.error, color: Colors.red),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            state.error!,
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsPanel(SqlFilesState state, dynamic result) {
    return Container(
      height: 250,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: Colors.grey[100],
            child: Row(
              children: [
                const Icon(Icons.list, size: 20),
                const SizedBox(width: 8),
                Text(
                  '找到 ${state.files.length} 个 SQL 文件',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    ref.read(sqlFilesProvider.notifier).clearFiles();
                  },
                  icon: const Icon(Icons.clear),
                  tooltip: '清除结果',
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: state.files.length,
              itemBuilder: (context, index) {
                final file = state.files[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.description, color: Colors.orange),
                  title: Text(file.name),
                  subtitle: Text(file.path),
                  trailing: file.modifiedDate != null
                      ? Text(
                          '${file.modifiedDate!.year}-${file.modifiedDate!.month.toString().padLeft(2, '0')}-${file.modifiedDate!.day.toString().padLeft(2, '0')}',
                          style: const TextStyle(fontSize: 12),
                        )
                      : null,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDirectory() async {
    final result = await FilePicker.platform.getDirectoryPath();
    if (result != null) {
      _localPathController.text = result;
    }
  }

  Future<void> _processSharePoint() async {
    final url = _sharePointUrlController.text.trim();
    final token = _sharePointTokenController.text.trim();

    if (url.isEmpty || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请填写 SharePoint URL 和访问令牌')),
      );
      return;
    }

    await ref.read(sqlFilesProvider.notifier).processSharePointUrl(url, token);
  }

  Future<void> _processLocalDirectory() async {
    final path = _localPathController.text.trim();

    if (path.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择文件夹路径')),
      );
      return;
    }

    await ref.read(sqlFilesProvider.notifier).processLocalDirectory(path);
  }

  Future<void> _exportFiles(BuildContext context) async {
    final outputPath = await FilePicker.platform.getDirectoryPath(
      dialogTitle: '选择导出文件夹',
    );

    if (outputPath != null) {
      final result = await ref.read(sqlFilesProvider.notifier).exportFiles(outputPath);
      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '成功导出 ${result.successCount} 个文件${result.failCount > 0 ? ', 失败 ${result.failCount} 个' : ''}',
            ),
            backgroundColor: result.failCount == 0 ? Colors.green : Colors.orange,
          ),
        );
      }
    }
  }
}
