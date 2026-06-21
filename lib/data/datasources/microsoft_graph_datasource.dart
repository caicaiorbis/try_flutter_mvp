import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

import '../../core/constants/app_constants.dart';
import '../../domain/entities/project.dart';
import '../models/project_model.dart';

class MicrosoftGraphDataSource {
  final _uuid = const Uuid();

  Future<List<ProjectItemModel>> fetchTeamsMessages(
    String accessToken, {
    String? teamId,
    String? channelId,
  }) async {
    final items = <ProjectItemModel>[];

    // If no specific team/channel, fetch all recent messages
    final url = teamId != null && channelId != null
        ? '${AppConstants.microsoftGraphBaseUrl}/teams/$teamId/channels/$channelId/messages'
        : '${AppConstants.microsoftGraphBaseUrl}/me/chats/getAllMessages';

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final messages = data['value'] as List<dynamic>? ?? [];

      for (final message in messages) {
        items.add(ProjectItemModel(
          id: _uuid.v4(),
          projectId: '',
          type: ProjectItemType.teamsMessage,
          title: message['subject'] as String? ?? 'Teams Message',
          content: message['body']?['content'] as String? ?? '',
          sender: message['from']?['user']?['displayName'] as String?,
          date: message['createdDateTime'] != null
              ? DateTime.parse(message['createdDateTime'] as String)
              : null,
          metadata: {
            'messageId': message['id'],
            'teamId': message['teamId'],
            'channelId': message['channelId'],
          },
        ));
      }
    }

    return items;
  }

  Future<List<ProjectItemModel>> fetchOutlookEmails(
    String accessToken, {
    String? filter,
    int top = 50,
  }) async {
    final items = <ProjectItemModel>[];

    var url = '${AppConstants.microsoftGraphBaseUrl}/me/messages';
    if (filter != null) {
      url += '?\$filter=$filter';
    }
    url += '&\$top=$top&\$select=id,subject,body,from,receivedDateTime,importance';

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final emails = data['value'] as List<dynamic>? ?? [];

      for (final email in emails) {
        items.add(ProjectItemModel(
          id: _uuid.v4(),
          projectId: '',
          type: ProjectItemType.outlookEmail,
          title: email['subject'] as String? ?? 'Email',
          content: email['body']?['content'] as String? ?? '',
          sender: email['from']?['emailAddress']?['name'] as String?,
          date: email['receivedDateTime'] != null
              ? DateTime.parse(email['receivedDateTime'] as String)
              : null,
          metadata: {
            'emailId': email['id'],
            'importance': email['importance'],
          },
        ));
      }
    }

    return items;
  }

  Future<List<ProjectItemModel>> fetchSharePointFiles(
    String accessToken,
    String siteUrl,
    String folderPath,
  ) async {
    final items = <ProjectItemModel>[];

    final encodedPath = Uri.encodeComponent(folderPath);
    final url =
        '${AppConstants.microsoftGraphBaseUrl}/sites/root/drive/root:/$encodedPath:/children';

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $accessToken',
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final files = data['value'] as List<dynamic>? ?? [];

      for (final file in files) {
        if (file['file'] != null) {
          items.add(ProjectItemModel(
            id: _uuid.v4(),
            projectId: '',
            type: ProjectItemType.sharepointFile,
            title: file['name'] as String,
            content: file['description'] as String? ?? '',
            sender: file['createdBy']?['user']?['displayName'] as String?,
            date: file['createdDateTime'] != null
                ? DateTime.parse(file['createdDateTime'] as String)
                : null,
            metadata: {
              'webUrl': file['webUrl'],
              'size': file['size'],
              'fileId': file['id'],
            },
          ));
        }
      }
    }

    return items;
  }
}
