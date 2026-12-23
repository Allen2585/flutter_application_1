import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../checkin/checkin_models.dart';

class GuideMessage {
  const GuideMessage({
    required this.role,
    required this.content,
    required this.timestamp,
    this.isCrisis = false,
  });

  /// Must be either 'user' or 'assistant'.
  final String role;
  final String content;
  final DateTime timestamp;
  final bool isCrisis;

  bool get isUser => role == 'user';

  Map<String, String> toJson() => {'role': role, 'content': content};
  factory GuideMessage.fromJson(Map<String, dynamic> json) {
    final role = json['role'] == 'user' ? 'user' : 'assistant';
    final rawTime = json['created_at'];
    final parsedTime = rawTime is String
        ? DateTime.tryParse(rawTime)?.toLocal()
        : null;
    return GuideMessage(
      role: role,
      content: (json['content'] ?? '').toString(),
      timestamp: parsedTime ?? DateTime.now(),
      isCrisis: json['is_crisis'] == true,
    );
  }
}

class GuideReply {
  const GuideReply({required this.text, this.isCrisis = false});

  final String text;
  final bool isCrisis;
}

class GuideException implements Exception {
  const GuideException(this.message);
  final String message;

  @override
  String toString() => message;
}

class GuideService {
  const GuideService._();

  static const String _functionName = 'hyper-endpoint';
  static const String _tableName = 'guide_messages';
  static const int _historyLimit = 100;

  static Future<List<GuideMessage>> loadHistory() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return [];

    try {
      final rows = await client
          .from(_tableName)
          .select('role, content, is_crisis, created_at')
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(_historyLimit);

      return rows
          .map<GuideMessage>(
            (row) => GuideMessage.fromJson(Map<String, dynamic>.from(row)),
          )
          .toList()
          .reversed
          .toList();
    } catch (_) {
      throw const GuideException(
        'Could not load your saved conversation right now.',
      );
    }
  }

  static Future<void> saveMessage(GuideMessage message) async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;

    try {
      await client.from(_tableName).insert({
        'user_id': user.id,
        'role': message.role,
        'content': message.content,
        'is_crisis': message.isCrisis,
        'created_at': message.timestamp.toUtc().toIso8601String(),
      });
    } catch (_) {
      throw const GuideException(
        'Message sent, but it could not be saved to your history.',
      );
    }
  }

  static Future<void> clearHistory() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;
    if (user == null) return;

    try {
      await client.from(_tableName).delete().eq('user_id', user.id);
    } catch (_) {
      throw const GuideException(
        'Could not clear your saved conversation right now.',
      );
    }
  }

  static Map<String, dynamic> buildContext(SteadfastStore store) {
    final nameParts = store.userProfile.fullName.trim().split(RegExp(r'\s+'));
    final firstName = nameParts.isNotEmpty ? nameParts.first : 'friend';

    final recentCheckIns = store.entries
        .take(5)
        .map((entry) {
          final triggers = entry.triggers.isEmpty
              ? 'none logged'
              : entry.triggers.join(', ');
          final notePart = entry.note.trim().isEmpty
              ? ''
              : ' | Note: "${entry.note.trim()}"';
          return '- Day ${entry.dayNumber} (${entry.period.label}): '
              'mood ${entry.mood.label}, '
              '${entry.stayedClean ? "stayed clean" : "slipped"}, '
              'urge ${entry.urgeLevel}/5, '
              'triggers: $triggers$notePart';
        })
        .join('\n');

    final recentMissed = store.missedSurveys
        .take(3)
        .map((m) {
          final notePart = m.note.trim().isEmpty ? '' : ' ("${m.note.trim()}")';
          return 'Day ${m.dayNumber}: ${m.reason}$notePart';
        })
        .join('; ');

    return {
      'firstName': firstName,
      'faithLabel': store.faith.label,
      'faithSubtitle': store.faith.subtitle,
      'dayNumber': store.currentDay,
      'streakDays': store.streakDays,
      'consecutiveMissedDays': store.consecutiveMissedDays,
      'morningDone': store.morningDone,
      'nightDone': store.nightDone,
      'recentCheckIns': recentCheckIns,
      'recentMissed': recentMissed,
    };
  }

  static Future<GuideReply> sendMessage({
    required SteadfastStore store,
    required List<GuideMessage> history,
  }) async {
    final client = Supabase.instance.client;
    if (client.auth.currentSession == null) {
      throw const GuideException(
        'Please sign in with an active account to chat with your guide.',
      );
    }

    try {
      final response = await client.functions.invoke(
        _functionName,
        body: {
          'messages': history.map((m) => m.toJson()).toList(),
          'context': buildContext(store),
        },
      );

      final dynamic raw = response.data;
      final Map<String, dynamic> data;
      if (raw is Map<String, dynamic>) {
        data = raw;
      } else if (raw is Map) {
        data = Map<String, dynamic>.from(raw);
      } else if (raw is String && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          data = Map<String, dynamic>.from(decoded);
        } else {
          throw const GuideException('Unexpected response from the guide.');
        }
      } else {
        throw const GuideException('Empty response from the guide.');
      }

      final errorText = data['error'];
      if (errorText is String && errorText.trim().isNotEmpty) {
        throw GuideException(errorText.trim());
      }

      final replyText = data['reply'];
      if (replyText is! String || replyText.trim().isEmpty) {
        throw const GuideException('The guide returned an empty message.');
      }

      return GuideReply(
        text: replyText.trim(),
        isCrisis: data['isCrisis'] == true,
      );
    } on FunctionException catch (e) {
      final details = e.details;
      String? serverMsg;
      if (details is Map) {
        serverMsg = (details['error'] ?? details['message'] ?? details['msg'])
            ?.toString()
            .trim();
      } else if (details is String && details.trim().isNotEmpty) {
        serverMsg = details.trim();
      }
      final fallback = e.reasonPhrase?.trim().isNotEmpty == true
          ? e.reasonPhrase!.trim()
          : 'Unknown error';
      throw GuideException(
        'Guide error (${e.status}): ${serverMsg?.isNotEmpty == true ? serverMsg : fallback}',
      );
    } on GuideException {
      rethrow;
    } catch (_) {
      throw const GuideException(
        'Network error while reaching the guide. Check your connection and retry.',
      );
    }
  }
}
