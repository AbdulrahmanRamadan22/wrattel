import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dio/dio.dart';
import '../data/models/chat_message.dart';
import 'ai_chat_state.dart';

class AiChatCubit extends Cubit<AiChatState> {
  
  final String apiKey;
  final Dio _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 60),
    ),
  );

  // OpenRouter: fast free model (Arabic-capable, confirmed available)
  final String _model = 'meta-llama/llama-3.3-70b-instruct:free';
  final String _baseUrl = 'https://openrouter.ai/api/v1/chat/completions';

  AiChatCubit(this.apiKey) : super(const AiChatInitial());

  Future<void> sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final userMessage = ChatMessage(
      text: text,
      sender: MessageSender.user,
      timestamp: DateTime.now(),
    );

    final updatedMessages = List<ChatMessage>.from(state.messages)..add(userMessage);
    emit(AiChatUpdated(messages: updatedMessages, isTyping: true));

    try {
      final List<Map<String, String>> history = [
        {
          'role': 'system',
          'content': 'أنت مساعد ذكي لتطبيق "ورتل" (Wrattel). تطبيق ورتل هو تطبيق لتعليم القرآن الكريم وتجويده. ساعد المستخدمين في استفساراتهم حول التطبيق أو القرآن الكريم بأسلوب مهذب وودود باللغة العربية. اجعل إجاباتك مختصرة ومفيدة.'
        },
        ...updatedMessages.map((m) => {
              'role': m.sender == MessageSender.user ? 'user' : 'assistant',
              'content': m.text,
            }),
      ];

      final response = await _dio.post(
        _baseUrl,
        data: {
          'model': _model,
          'messages': history,
          'stream': true,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
            'HTTP-Referer': 'https://wrattel.app',
            'X-Title': 'Wrattel AI Chat',
          },
          responseType: ResponseType.stream,
        ),
      );

      final assistantMessage = ChatMessage(
        text: '',
        sender: MessageSender.ai,
        timestamp: DateTime.now(),
      );

      final streamingMessages = List<ChatMessage>.from(updatedMessages)..add(assistantMessage);
      String fullResponseText = '';

      // ── SSE buffer: handles chunks that arrive split mid-line ───────────────
      String sseBuffer = '';

      // ── Throttle: rebuild UI at most every 80ms, not on every single token ──
      DateTime lastEmitTime = DateTime.now();
      const emitThrottle = Duration(milliseconds: 80);

      final Stream<List<int>> stream = response.data.stream;

      await for (final chunk in stream) {
        sseBuffer += utf8.decode(chunk);

        // Process only fully-received lines from the buffer
        while (sseBuffer.contains('\n')) {
          final newlineIndex = sseBuffer.indexOf('\n');
          final line = sseBuffer.substring(0, newlineIndex).trim();
          sseBuffer = sseBuffer.substring(newlineIndex + 1);

          if (!line.startsWith('data: ')) continue;

          final dataText = line.substring(6).trim();
          if (dataText == '[DONE]') break;

          try {
            final Map<String, dynamic> json = jsonDecode(dataText);
            final String content = json['choices'][0]['delta']['content'] ?? '';
            if (content.isEmpty) continue;

            fullResponseText += content;
            streamingMessages[streamingMessages.length - 1] =
                assistantMessage.copyWith(text: fullResponseText);

            // Throttled emit: only rebuild UI every 80ms instead of every token
            final now = DateTime.now();
            if (now.difference(lastEmitTime) >= emitThrottle) {
              emit(AiChatUpdated(messages: List.from(streamingMessages), isTyping: true));
              lastEmitTime = now;
            }
          } catch (_) {
            // Ignore invalid JSON chunks (partial or malformed data)
          }
        }
      }

      // Final emit: show full message with isTyping set to false
      emit(AiChatUpdated(messages: List.from(streamingMessages), isTyping: false));
    } catch (e) {
      print('AiChatCubit Error: $e');
      String errorMessage = 'حدث خطأ في الاتصال. يرجى التأكد من مفتاح API.';
      
      if (e is DioException) {
        if (e.response?.statusCode == 429) {
          errorMessage = 'تم تجاوز حد الطلبات المسموح به (Rate Limit). يرجى المحاولة بعد لحظات.';
        } else if (e.response?.statusCode == 401) {
          errorMessage = 'مفتاح API غير صالح أو منتهي الصلاحية.';
        } else if (e.response?.statusCode == 404) {
          errorMessage = 'النموذج غير متاح حالياً. يرجى المحاولة لاحقاً.';
        } else if (e.type == DioExceptionType.connectionTimeout || 
                   e.type == DioExceptionType.receiveTimeout) {
          errorMessage = 'انتهت مهلة الاتصال. يرجى التحقق من اتصالك بالإنترنت.';
        }
      }

      emit(AiChatError(message: errorMessage, messages: state.messages));
    }
  }

  void clearChat() {
    emit(const AiChatInitial());
  }
}
