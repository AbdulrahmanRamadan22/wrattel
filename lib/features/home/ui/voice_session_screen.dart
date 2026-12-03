import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/features/home/data/models/join_session_response.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import 'package:wrattel/features/home/logic/home_state.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_cubit.dart';
import 'package:wrattel/features/quran_recitation/logic/quran_recitation_state.dart';
import 'package:wrattel/core/config/env_config.dart';
import 'package:wrattel/features/teacher/logic/teacher_rating_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';

import '../../../core/routing/routes_name.dart';
import '../../../core/widgets/call_connecting_dialog.dart';
import '../../../core/networking/pusher_service.dart';
import '../../teacher/ui/widgets/rating_dialog.dart';

const String kAgoraAppId = EnvConfig.agoraAppId;

class VoiceSessionScreen extends StatefulWidget {
  final JoinSessionResponse joinResponse;
  final int sessionId;
  final int? teacherId;
  final String? teacherName;
  final String? teacherAvatar;
  final String? targetType; // 'call', 'slot', or 'session'
  final bool isVideo;
  final bool isPrivateCall;

  const VoiceSessionScreen({
    super.key,
    required this.joinResponse,
    required this.sessionId,
    this.teacherId,
    this.teacherName,
    this.teacherAvatar,
    this.targetType,
    this.isVideo = false,
    this.isPrivateCall = false,
  });

  @override
  State<VoiceSessionScreen> createState() => _VoiceSessionScreenState();
}

class _VoiceSessionScreenState extends State<VoiceSessionScreen>
    with SingleTickerProviderStateMixin {
  /// Fallback فقط: السيرفر بيعلّم المكالمة missed عند 35ث ويبث الحدث للطالب،
  /// فنستنى بعده بهامش. (قبل كده كان 35ث بالظبط وبيقفل المكالمة لو المعلم
  /// رد على السيرفر بس لسه ما دخلش قناة Agora)
  static const Duration _ringingFallbackTimeout = Duration(seconds: 50);

  /// مهلة إضافية لو السيرفر أبلغنا إن المعلم رد (ongoing) وAgora لسه ما وصلش
  static const Duration _ringingAfterAcceptTimeout = Duration(seconds: 30);

  /// مهلة انتظار رجوع المعلم بعد انقطاع مؤقت (userOfflineDropped)
  static const Duration _offlineGrace = Duration(seconds: 15);

  late RtcEngine _engine;
  bool _engineInitialized = false;
  bool _localUserJoined = false;
  int? _remoteUid;
  bool _muted = false;
  bool _speakerOn = false;
  late bool _isVideoEnabled;
  bool _remoteVideoEnabled = false;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  // Flag to track if the call has technically ended (for UI/Timer)
  bool _isCallEnded = false;
  bool _isDisposed = false;
  String? _connectionStage;
  final List<String> _debugLogs = [];
  bool _showDebugLogs = true;

  void _addLog(String message) {
    final now = DateTime.now();
    final ts =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}.${now.millisecond.toString().padLeft(3, '0')}';
    final line = '[$ts] $message';
    debugPrint(line);
    if (mounted) {
      setState(() {
        _debugLogs.add(line);
      });
    } else {
      _debugLogs.add(line);
    }
  }

  String? get _effectiveAvatar {
    final avatar = widget.teacherAvatar ?? widget.joinResponse.data?.teacherImage;
    if (avatar != null && avatar.isNotEmpty && !avatar.contains('default-avatar')) {
      if (!avatar.startsWith('http')) {
        return 'https://wartil.com$avatar';
      }
      return avatar;
    }
    return null;
  }

  String get _effectiveTeacherName {
    final name = widget.teacherName ?? widget.joinResponse.data?.teacherName;
    if (name != null && name.trim().isNotEmpty) {
      return name;
    }
    return 'معلم ورتل';
  }

  // Timer for call duration
  Timer? _timer;
  int _duration = 0;

  // تايمر انتظار رد المعلم (Fallback)
  Timer? _ringingTimeoutTimer;

  // تايمر سماح بعد انقطاع المعلم المؤقت
  Timer? _offlineGraceTimer;

  @override
  void initState() {
    super.initState();
    _isVideoEnabled = widget.isVideo;
    _speakerOn = widget.isVideo;
    _addLog(
      'initState: sessionId=${widget.sessionId}, isVideo=${widget.isVideo}, isPrivate=${widget.isPrivateCall}, target=${widget.targetType}, uid=${widget.joinResponse.data?.uid}, ch=${widget.joinResponse.data?.channelName}, tokenLen=${widget.joinResponse.data?.agoraToken?.length ?? 0}',
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // مكالمة مباشرة: نستمع لحدث call.status.updated على قناة الطالب (مسار واحد فقط)
    // ونشغل تايمر Fallback لانتظار رد المعلم.
    if (widget.isPrivateCall) {
      _startRingingTimeout();

      try {
        final pusher = PusherService();
        pusher.addEventHandler(_onPusherEvent);

        // نضمن الاشتراك (آمن: PusherService بيمنع التكرار) — لكن ما بنلغيش الاشتراك
        // في dispose لأن القناة دي بتخدم باقي أحداث الطالب طول الجلسة.
        final studentUid = widget.joinResponse.data?.uid;
        if (studentUid != null && studentUid != 0) {
          pusher.subscribeToChannel('private-student.$studentUid');
        }
      } catch (e) {
        debugPrint('⚠️ VoiceSessionScreen: Pusher subscription error: $e');
      }
    }

    initAgora();
  }

  void _startRingingTimeout([Duration after = _ringingFallbackTimeout]) {
    _ringingTimeoutTimer?.cancel();
    _ringingTimeoutTimer = Timer(after, () {
      _addLog('Timeout fired after ${after.inSeconds}s (remoteUid=$_remoteUid, localJoined=$_localUserJoined)');
      // لو انقضت المهلة ولم ينضم المعلم لقناة Agora (_remoteUid == null)
      if (mounted && _remoteUid == null && !_isCallEnded && !_isDisposed) {
        _handleTeacherNoAnswerOrRejected(
          message: 'المعلم لم يقم بالرد على المكالمة، يرجى المحاولة لاحقاً.',
        );
      }
    });
  }

  void _handleTeacherNoAnswerOrRejected({
    required String message,
    bool notifyBackend = true,
  }) {
    if (!mounted || _isCallEnded || _isDisposed) return;

    _ringingTimeoutTimer?.cancel();

    setState(() {
      _isCallEnded = true;
    });

    _stopTimer();
    _disposeAgora();
    hideCallConnectingDialog(context);

    // إرسال إشعار للخادم بإنهاء المكالمة فقط إذا لم تكن منتهية مسبقاً من السيرفر
    if (widget.isPrivateCall && notifyBackend) {
      context.read<HomeCubit>().endCall(widget.sessionId);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
        ),
        backgroundColor: AppColors.errorColor,
        duration: const Duration(seconds: 3),
      ),
    );

    hideCallConnectingDialog(context);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _setStage(String stage) {
    if (mounted && !_isDisposed && !_isCallEnded) {
      setState(() {
        _connectionStage = stage;
      });
    }
  }

  Future<void> initAgora() async {
    if (_isDisposed || _isCallEnded || !mounted) return;

    try {
      String appId = (widget.joinResponse.data?.appId ?? kAgoraAppId).trim();
      if (appId.isEmpty) {
        appId = kAgoraAppId.trim();
      }

      _setStage('جاري التحقق من الصلاحيات...');
      final maskedAppId = appId.length >= 6
          ? '${appId.substring(0, 3)}...${appId.substring(appId.length - 3)}'
          : appId;
      _addLog('initAgora start: appId=$maskedAppId (len=${appId.length})');

      // Request permissions BEFORE initializing Agora engine with a safety timeout
      if (widget.isVideo) {
        _addLog('Requesting mic+camera permissions...');
        final statuses = await [Permission.microphone, Permission.camera]
            .request()
            .timeout(
              const Duration(seconds: 10),
              onTimeout: () {
                _addLog('Permission request TIMED OUT (10s)');
                return <Permission, PermissionStatus>{};
              },
            );
        _addLog('Permissions result: $statuses');
        if (statuses.isNotEmpty &&
            statuses[Permission.microphone] != PermissionStatus.granted &&
            mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'يرجى السماح بالوصول للميكروفون من إعدادات الجهاز لإتمام المكالمة',
                style: TextStyle(fontFamily: 'Cairo'),
              ),
              action: (statuses[Permission.microphone]?.isPermanentlyDenied ?? false)
                  ? SnackBarAction(label: 'الإعدادات', onPressed: openAppSettings)
                  : null,
            ),
          );
        }
      } else {
        _addLog('Requesting mic permission...');
        final micStatus = await Permission.microphone.request().timeout(
              const Duration(seconds: 10),
              onTimeout: () {
                _addLog('Mic permission request TIMED OUT (10s)');
                return PermissionStatus.denied;
              },
            );
        _addLog('Mic permission result: $micStatus');
        if (!micStatus.isGranted && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'يرجى السماح بالوصول للميكروفون من إعدادات الجهاز لإتمام المكالمة',
                style: TextStyle(fontFamily: 'Cairo'),
              ),
              action: micStatus.isPermanentlyDenied
                  ? SnackBarAction(label: 'الإعدادات', onPressed: openAppSettings)
                  : null,
            ),
          );
        }
      }

      if (!mounted || _isDisposed || _isCallEnded) {
        _addLog('Aborted before createAgoraRtcEngine (disposed=$_isDisposed, ended=$_isCallEnded)');
        return;
      }

      _setStage('جاري تهيئة المحرك...');
      _addLog('Calling createAgoraRtcEngine()...');

      _engine = createAgoraRtcEngine();
      _addLog('Calling _engine.initialize()...');
      final sw = Stopwatch()..start();
      await _engine
          .initialize(RtcEngineContext(
            appId: appId.trim(),
            channelProfile: widget.isPrivateCall
                ? ChannelProfileType.channelProfileCommunication
                : ChannelProfileType.channelProfileLiveBroadcasting,
            audioScenario: AudioScenarioType.audioScenarioDefault,
          ))
          .timeout(const Duration(seconds: 10));
      sw.stop();
      _addLog('_engine.initialize() SUCCESS in ${sw.elapsedMilliseconds}ms');

      if (!mounted || _isDisposed || _isCallEnded) {
        try {
          await _engine.release();
        } catch (_) {}
        return;
      }

      _engineInitialized = true;

      _engine.registerEventHandler(
        RtcEngineEventHandler(
          onError: (ErrorCodeType err, String msg) {
            _addLog('Agora onError: ${err.name} ($err) | msg=$msg');
            if (mounted && !_isCallEnded && !_isDisposed && _remoteUid == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'تعذر الاتصال بخدمة المكالمات (${err.name})',
                    style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                  ),
                  backgroundColor: AppColors.errorColor,
                  duration: const Duration(seconds: 4),
                ),
              );
            }
          },
          onConnectionStateChanged: (RtcConnection connection,
              ConnectionStateType state, ConnectionChangedReasonType reason) {
            _addLog('Agora connState: ${state.name} (${reason.name})');
            if (state == ConnectionStateType.connectionStateFailed &&
                mounted &&
                !_isCallEnded &&
                !_isDisposed) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'فشل الاتصال بقناة المكالمة (${reason.name})',
                    style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
                  ),
                  backgroundColor: AppColors.errorColor,
                  duration: const Duration(seconds: 4),
                ),
              );
            }
          },
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            _addLog('Agora onJoinChannelSuccess! ch=${connection.channelId}, uid=${connection.localUid}, elapsed=${elapsed}ms');
            if (mounted && !_isCallEnded && !_isDisposed) {
              setState(() {
                _localUserJoined = true;
              });
              try {
                _engine.setEnableSpeakerphone(_speakerOn);
              } catch (_) {}
            }
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            _addLog('Agora onUserJoined: remoteUid=$remoteUid, elapsed=${elapsed}ms');
            if (mounted && !_isCallEnded && !_isDisposed) {
              // المعلم رجع بعد انقطاع مؤقت → نلغي مهلة السماح
              _offlineGraceTimer?.cancel();
              setState(() {
                _remoteUid = remoteUid;
                _ringingTimeoutTimer?.cancel();
                // ما نصفّرش عداد المكالمة لو المعلم رجع بعد انقطاع
                if (_timer == null) _startTimer();
              });
            }
          },
          onUserEnableVideo: (RtcConnection connection, int remoteUid, bool enabled) {
            if (mounted && _remoteUid == remoteUid && !enabled && !_isCallEnded && !_isDisposed) {
              setState(() {
                _remoteVideoEnabled = false;
              });
            }
          },
          onUserMuteVideo: (RtcConnection connection, int remoteUid, bool muted) {
            if (mounted && _remoteUid == remoteUid && muted && !_isCallEnded && !_isDisposed) {
              setState(() {
                _remoteVideoEnabled = false;
              });
            }
          },
          onRemoteVideoStateChanged: (RtcConnection connection, int remoteUid,
              RemoteVideoState state, RemoteVideoStateReason reason, int elapsed) {
            if (mounted && !_isCallEnded && !_isDisposed) {
              if (_remoteUid == null &&
                  (state == RemoteVideoState.remoteVideoStateStarting ||
                      state == RemoteVideoState.remoteVideoStateDecoding)) {
                _offlineGraceTimer?.cancel();
                setState(() {
                  _remoteUid = remoteUid;
                  _ringingTimeoutTimer?.cancel();
                  if (_timer == null) _startTimer();
                });
              }
              if (_remoteUid == remoteUid) {
                setState(() {
                  if (reason == RemoteVideoStateReason.remoteVideoStateReasonRemoteMuted ||
                      state == RemoteVideoState.remoteVideoStateStopped ||
                      state == RemoteVideoState.remoteVideoStateFailed ||
                      state == RemoteVideoState.remoteVideoStateFrozen) {
                    _remoteVideoEnabled = false;
                  } else if (state == RemoteVideoState.remoteVideoStateDecoding) {
                    _remoteVideoEnabled = true;
                  }
                });
              }
            }
          },
          onUserOffline: (RtcConnection connection, int remoteUid,
              UserOfflineReasonType reason) {
            if (!mounted || _remoteUid != remoteUid || _isCallEnded || _isDisposed) {
              return;
            }

            if (reason == UserOfflineReasonType.userOfflineDropped) {
              // انقطاع محتمل (نت المعلم) — نستنى رجوعه قبل ما ننهي المكالمة
              debugPrint(
                  '⚠️ VoiceSessionScreen: teacher dropped, waiting ${_offlineGrace.inSeconds}s for rejoin');
              _offlineGraceTimer?.cancel();
              _offlineGraceTimer = Timer(_offlineGrace, () {
                if (mounted && !_isCallEnded && !_isDisposed) {
                  _handleEndCall(notifyBackend: true);
                }
              });
            } else {
              // المعلم خرج بإرادته (quit)
              _handleEndCall(notifyBackend: true);
            }
          },
        ),
      );

      _setStage('جاري تفعيل الصوت...');
      _addLog('Enabling audio...');
      if (!widget.isPrivateCall) {
        await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
      }
      await _engine.enableAudio().timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              _addLog('enableAudio() TIMED OUT (5s)');
            },
          );
      _addLog('enableAudio() done, setting speaker=$_speakerOn');
      try {
        await _engine
            .setDefaultAudioRouteToSpeakerphone(_speakerOn)
            .timeout(const Duration(seconds: 3));
        _addLog('setDefaultAudioRouteToSpeakerphone() done');
      } catch (e) {
        _addLog('setDefaultAudioRouteToSpeakerphone() err/timeout: $e');
      }

      if (_isDisposed || _isCallEnded || !mounted) {
        await _disposeAgora();
        return;
      }

      // Only enable video module when the call is actually a video call
      // Calling enableVideo() on iOS without camera permission or on Simulator causes a native crash
      if (widget.isVideo) {
        _addLog('Enabling video & preview...');
        try {
          await _engine.enableVideo().timeout(const Duration(seconds: 5));
          await _engine.enableLocalVideo(true).timeout(const Duration(seconds: 5));
          await _engine.startPreview().timeout(const Duration(seconds: 5));
          _addLog('Video & preview enabled');
        } catch (e) {
          _addLog('Video init warning: $e');
          debugPrint('⚠️ VoiceSessionScreen: Video init warning: $e');
        }
      }

      if (_isDisposed || _isCallEnded || !mounted) {
        await _disposeAgora();
        return;
      }

      _setStage('جاري الاتصال بالقناة...');
      _addLog('Calling joinChannel(ch=${widget.joinResponse.data?.channelName}, uid=${widget.joinResponse.data?.uid})...');

      await _engine.joinChannel(
        token: widget.joinResponse.data?.agoraToken ?? '',
        channelId: widget.joinResponse.data?.channelName ?? '',
        uid: widget.joinResponse.data?.uid ?? 0,
        options: ChannelMediaOptions(
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
          publishCameraTrack: widget.isVideo,
          publishMicrophoneTrack: true,
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
        ),
      );
      _addLog('joinChannel() returned');
      try {
        final v = await _engine.getVersion();
        _addLog('agora sdk ${v.version} build ${v.build}');
      } catch (e) {
        _addLog('getVersion error: $e');
      }
      unawaited(() async {
        for (var i = 1; i <= 4; i++) {
          await Future.delayed(const Duration(seconds: 3));
          if (!mounted || _isDisposed || _isCallEnded) return;
          try {
            final st = await _engine.getConnectionState();
            _addLog('poll#$i state=${st.name} localJoined=$_localUserJoined remoteUid=$_remoteUid');
          } catch (e) {
            _addLog('poll#$i error: $e');
          }
        }
      }());
    } catch (e) {
      _addLog('initAgora CATCH ERROR: $e');
      debugPrint('⚠️ VoiceSessionScreen: Agora init error: $e');
      if (mounted && !_isCallEnded && !_isDisposed) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تعذر تجهيز المكالمة (${e.runtimeType})',
              style: const TextStyle(color: Colors.white, fontFamily: 'Cairo'),
            ),
            backgroundColor: AppColors.errorColor,
            duration: const Duration(seconds: 4),
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  /// المسار الوحيد لأحداث إنهاء المكالمة من السيرفر.
  /// أسماء الأحداث دقيقة (بدون contains) وبنقارن الـ call_id بالمكالمة الحالية.
  void _onPusherEvent(String channel, String event, dynamic data) {
    final name = event.toLowerCase().trim().replaceFirst(RegExp(r'^\.'), '');
    if (name != 'call.status.updated' && name != 'updated.status.call') return;

    dynamic parsed = data;
    if (data is String) {
      try {
        parsed = jsonDecode(data);
      } catch (_) {}
    }
    if (parsed is! Map) return;

    final rawCallId = parsed['call_id'] ?? parsed['callId'];
    final callId = int.tryParse(rawCallId?.toString() ?? '') ?? 0;
    final status = (parsed['status'] ?? '').toString().toLowerCase().trim();

    debugPrint(
        '📡 VoiceSessionScreen: Pusher event ($event, status=$status, callId=$callId)');
    _onCallStatus(callId, status);
  }

  void _onCallStatus(int callId, String status) {
    // مكالمة تانية أو حدث من غير id → نتجاهله
    if (callId != widget.sessionId) return;
    if (!mounted || _isCallEnded || _isDisposed) return;

    switch (status) {
      case 'ongoing':
      case 'initiated':
        // المعلم رد على السيرفر (أو لسه بيرن): ما نقفلش، ونديه وقت يدخل Agora
        if (status == 'ongoing' && _remoteUid == null) {
          _startRingingTimeout(_ringingAfterAcceptTimeout);
        }
        break;

      case 'rejected':
        _handleTeacherNoAnswerOrRejected(
          message: 'تم رفض المكالمة من قِبل المعلم',
          notifyBackend: false,
        );
        break;

      case 'missed':
        _handleTeacherNoAnswerOrRejected(
          message: 'المعلم لم يقم بالرد على المكالمة، يرجى المحاولة لاحقاً.',
          notifyBackend: false,
        );
        break;

      case 'cancelled':
      case 'ended':
        if (_remoteUid == null) {
          _handleTeacherNoAnswerOrRejected(
            message: 'انتهت المكالمة',
            notifyBackend: false,
          );
        } else {
          _handleEndCall(notifyBackend: false);
        }
        break;

      default:
        debugPrint('ℹ️ VoiceSessionScreen: unknown call status "$status"');
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _ringingTimeoutTimer?.cancel();
    _offlineGraceTimer?.cancel();
    try {
      // نشيل الـ handler فقط — ما بنلغيش الاشتراك في قنوات الطالب
      // (private-student.* مشترك فيها طول الجلسة لباقي الأحداث)
      PusherService().removeEventHandler(_onPusherEvent);
    } catch (_) {}
    _pulseController.dispose();
    _disposeAgora();
    super.dispose();
  }

  Future<void> _disposeAgora() async {
    _ringingTimeoutTimer?.cancel();
    _offlineGraceTimer?.cancel();
    _stopTimer();
    if (!_engineInitialized) return;
    _engineInitialized = false;
    try {
      await _engine.leaveChannel();
    } catch (e) {
      debugPrint('⚠️ Agora leaveChannel error: $e');
    }
    try {
      await _engine.release();
    } catch (e) {
      debugPrint('⚠️ Agora release error: $e');
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _duration = 0;
    final maxMinutes = widget.joinResponse.data?.maxMinutesAllowed;
    final maxSeconds = maxMinutes != null ? maxMinutes * 60 : null;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _duration++;
        });

        if (maxSeconds != null && _duration >= maxSeconds) {
          _handleEndCall();
        }
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// [endedByUser]: الطالب هو اللي ضغط إنهاء/رجوع (عشان ما نعرضش رسالة
  /// "رفض أو إنهاء من المعلم" وهو اللي أنهى المكالمة).
  void _handleEndCall({bool notifyBackend = true, bool endedByUser = false}) {
    if (!mounted || _isCallEnded || _isDisposed) return;

    final bool callWasConnected = _remoteUid != null && _duration > 0;

    setState(() {
      _isCallEnded = true;
    });

    _ringingTimeoutTimer?.cancel();
    _offlineGraceTimer?.cancel();
    _stopTimer();
    _disposeAgora();
    hideCallConnectingDialog(context);

    final currentContext = context;
    final teacherId = widget.teacherId;
    final teacherName = widget.teacherName;
    final teacherAvatar = widget.teacherAvatar;
    final sessionId = widget.sessionId;
    final isPrivateCall = widget.isPrivateCall;

    if (notifyBackend) {
      if (widget.targetType == 'slot') {
        context.read<BookingCubit>().leaveScheduledCall(sessionId);
      } else if (isPrivateCall) {
        context.read<HomeCubit>().endCall(sessionId);
      } else {
        context.read<QuranRecitationCubit>().leaveSession(sessionId);
      }
    }

    // إذا لم ينضم المعلم أصلاً للمكالمة، لا نعرض تقييم المعلم بل نغلق فوراً
    if (!callWasConnected) {
      if (!endedByUser) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'انتهت المكالمة قبل اتصال المعلم',
              style: TextStyle(color: Colors.white, fontFamily: 'Cairo'),
            ),
            backgroundColor: AppColors.errorColor,
            duration: Duration(seconds: 3),
          ),
        );
      }
      if (mounted) {
        Navigator.of(context).pop();
      }
      return;
    }

    if (teacherId != null && teacherName != null) {
      final ratingCubit = currentContext.read<TeacherRatingCubit>();
      RatingDialog.show(
        currentContext,
        teacherId: teacherId,
        teacherName: teacherName,
        teacherAvatar: teacherAvatar,
        targetId: sessionId,
        targetType: widget.targetType ?? (isPrivateCall ? 'call' : 'session'),
        ratingCubit: ratingCubit,
      ).then((_) {
        if (mounted) {
          Navigator.of(context).pop();
        }
      });
    } else {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }

  Future<void> _onToggleMute() async {
    setState(() {
      _muted = !_muted;
    });
    if (_engineInitialized) {
      await _engine.muteLocalAudioStream(_muted);
    }
  }

  Future<void> _onToggleSpeaker() async {
    setState(() {
      _speakerOn = !_speakerOn;
    });
    if (_engineInitialized) {
      try {
        await _engine.setEnableSpeakerphone(_speakerOn);
      } catch (e) {
        debugPrint('⚠️ VoiceSessionScreen: setEnableSpeakerphone error: $e');
      }
    }
  }

  Future<void> _onToggleVideo() async {
    if (!_isVideoEnabled) {
      final status = await Permission.camera.request();
      if (!status.isGranted) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text(
                'يرجى السماح بالوصول للكاميرا من إعدادات الجهاز',
                style: TextStyle(fontFamily: 'Cairo'),
              ),
              action: status.isPermanentlyDenied
                  ? SnackBarAction(label: 'الإعدادات', onPressed: openAppSettings)
                  : null,
            ),
          );
        }
        return;
      }
    }

    setState(() {
      _isVideoEnabled = !_isVideoEnabled;
    });

    if (!_engineInitialized) return;

    if (_isVideoEnabled) {
      await _engine.enableVideo();
      await _engine.enableLocalVideo(true);
      await _engine.startPreview();
    } else {
      await _engine.stopPreview();
      await _engine.enableLocalVideo(false);
    }

    await _engine.updateChannelMediaOptions(
      ChannelMediaOptions(
        publishCameraTrack: _isVideoEnabled,
        publishMicrophoneTrack: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<HomeCubit, HomeState>(
          listener: (context, state) {
            if (state is EndCallFailure) {
              debugPrint("EndCallFailure: ${state.error.getErrorMessage()}");
            }
          },
        ),
        BlocListener<QuranRecitationCubit, QuranRecitationState>(
          listener: (context, state) {
            if (state is LeaveSessionFailure) {
              debugPrint("LeaveSessionFailure: ${state.error.message}");
            }
          },
        ),
      ],
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // 1. Background Layer (Remote Video or Luxurious Audio Background)
            _buildBackground(),

            // 2. Audio Avatar & Info (Shown whenever camera is not broadcasting)
            if (!_remoteVideoEnabled || _remoteUid == null)
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildAudioAvatar(),
                      SizedBox(height: 28.h),
                      Text(
                        _effectiveTeacherName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22.sp,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Cairo',
                          shadows: [
                            Shadow(
                              color: Colors.black.withValues(alpha: 0.6),
                              blurRadius: 12,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 10.h),
                      if (_remoteUid != null)
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: const Color(0xFF10B981).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: const Color(0xFF10B981).withValues(alpha: 0.4),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 8.w,
                                height: 8.w,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF10B981),
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Color(0xFF10B981),
                                      blurRadius: 8,
                                      spreadRadius: 1.5,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                widget.targetType == 'slot'
                                    ? 'جلسة حجز مجدولة • متصل الآن'
                                    : 'مكالمة مباشرة • متصل الآن',
                                style: TextStyle(
                                  color: const Color(0xFF34D399),
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w700,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ],
                          ),
                        )
                      else ...[
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.15),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 12.w,
                                height: 12.w,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                                ),
                              ),
                              SizedBox(width: 8.w),
                              Text(
                                _localUserJoined
                                    ? 'في انتظار انضمام المعلم...'
                                    : (_connectionStage ??
                                        (_isVideoEnabled
                                            ? "جاري الاتصال فيديو..."
                                            : "جاري الاتصال الصوتي...")),
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.sp,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

            // Duration Timer
            if (_remoteUid != null && !_isCallEnded)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 16.h,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 7.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(24.r),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.15),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8.w,
                          height: 8.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFF10B981),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          _formatDuration(_duration),
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Cairo',
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            // 4. Local Video PIP
            if (_isVideoEnabled && _localUserJoined && !_isCallEnded)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 16.h,
                right: 16.w,
                child: Container(
                  width: 110.w,
                  height: 150.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: Colors.white30, width: 1.5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: AgoraVideoView(
                      controller: VideoViewController(
                        rtcEngine: _engine,
                        canvas: const VideoCanvas(uid: 0),
                      ),
                    ),
                  ),
                ),
              ),

            // 5. Back Button
            Positioned(
              top: MediaQuery.paddingOf(context).top + 16.h,
              left: 16.w,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (_isCallEnded) {
                        Navigator.pop(context);
                      } else {
                        _handleEndCall(endedByUser: true);
                      }
                    },
                    child: Container(
                      padding: EdgeInsets.all(10.w),
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black38,
                      ),
                      child: Icon(Icons.arrow_forward_ios_rounded,
                          color: Colors.white, size: 20.sp),
                    ),
                  ),
                  if (widget.joinResponse.data?.isRecording == true) ...[
                    SizedBox(width: 12.w),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8.w,
                            height: 8.w,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            'REC',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.sp,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Cairo',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  SizedBox(width: 10.w),
                  GestureDetector(
                    onTap: () => setState(() => _showDebugLogs = !_showDebugLogs),
                    child: Container(
                      padding: EdgeInsets.all(8.w),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _showDebugLogs
                            ? AppColors.primaryColor.withValues(alpha: 0.8)
                            : Colors.black38,
                      ),
                      child: Icon(Icons.bug_report_outlined,
                          color: Colors.white, size: 18.sp),
                    ),
                  ),
                ],
              ),
            ),

            // 5b. Release Debug Log Overlay
            if (_showDebugLogs)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 64.h,
                left: 12.w,
                right: 12.w,
                child: Container(
                  constraints: BoxConstraints(maxHeight: 220.h),
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.greenAccent.withValues(alpha: 0.4)),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Call Debug Log (${_debugLogs.length})',
                            style: TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 11.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () async {
                              final messenger = ScaffoldMessenger.of(context);
                              await Clipboard.setData(
                                ClipboardData(text: _debugLogs.join('\n')),
                              );
                              if (mounted) {
                                messenger.showSnackBar(
                                  const SnackBar(
                                    content: Text('تم نسخ اللوج بنجاح'),
                                    duration: Duration(seconds: 2),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                              decoration: BoxDecoration(
                                color: Colors.white12,
                                borderRadius: BorderRadius.circular(6.r),
                              ),
                              child: Text(
                                'نسخ',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.sp,
                                  fontFamily: 'Cairo',
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: () => setState(() => _showDebugLogs = false),
                            child: const Icon(Icons.close, color: Colors.white70, size: 18),
                          ),
                        ],
                      ),
                      SizedBox(height: 6.h),
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: _debugLogs.length,
                          itemBuilder: (context, index) => Text(
                            _debugLogs[index],
                            style: TextStyle(
                              color: Colors.greenAccent.shade100,
                              fontSize: 10.sp,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // 6. Control Panel
            if (!_isCallEnded)
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: EdgeInsets.only(bottom: 40.h, left: 24.w, right: 24.w),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 20.h),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(30.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _ControlBtn(
                          icon: _muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                          isHighlighted: _muted,
                          onTap: _onToggleMute,
                        ),
                        _ControlBtn(
                          icon: _speakerOn ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                          isHighlighted: _speakerOn,
                          onTap: _onToggleSpeaker,
                        ),
                        if (widget.targetType != 'session')
                          _ControlBtn(
                            icon: _isVideoEnabled ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                            isHighlighted: !_isVideoEnabled,
                            onTap: _onToggleVideo,
                          ),
                        _ControlBtn(
                          icon: Icons.menu_book_rounded,
                          isHighlighted: false,
                          backgroundColor: AppColors.primaryColor,
                          onTap: () => Navigator.pushNamed(
                            context,
                            RoutesName.quranReaderScreen,
                          ),
                        ),
                        _EndCallBtn(
                          onTap: () => _handleEndCall(endedByUser: true),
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

  Widget _buildBackground() {
    if (_remoteVideoEnabled && _remoteUid != null) {
      return SizedBox.expand(
        child: AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: _engine,
            canvas: VideoCanvas(uid: _remoteUid),
            connection: RtcConnection(channelId: widget.joinResponse.data?.channelName),
          ),
        ),
      );
    }

    // Luxurious spiritual gradient background
    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Deep emerald-night base gradient
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFF041710), // Rich dark emerald
                  Color(0xFF07241A),
                  Color(0xFF051811),
                  Color(0xFF020906),
                ],
                stops: [0.0, 0.35, 0.7, 1.0],
              ),
            ),
          ),

          // 2. Ambient blurred teacher avatar glow (if available)
          if (_effectiveAvatar != null)
            Opacity(
              opacity: 0.22,
              child: CachedNetworkImage(
                imageUrl: _effectiveAvatar!,
                fit: BoxFit.cover,
                placeholder: (_, __) => const SizedBox(),
                errorWidget: (_, __, ___) => const SizedBox(),
              ),
            ),

          if (_effectiveAvatar != null)
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 60, sigmaY: 60),
              child: Container(
                color: Colors.black.withValues(alpha: 0.35),
              ),
            ),

          // 3. Radial ambient glow around the center
          Center(
            child: Container(
              width: 320.w,
              height: 320.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.primaryColor.withValues(alpha: 0.18),
                    AppColors.primaryColor.withValues(alpha: 0.05),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioAvatar() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outermost soft glowing breathing ring
            Container(
              width: (170 + 35 * _pulseAnimation.value).w,
              height: (170 + 35 * _pulseAnimation.value).w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.25 * (1 - _pulseAnimation.value)),
                  width: 1.5,
                ),
                color: AppColors.primaryColor.withValues(alpha: 0.05 * (1 - _pulseAnimation.value)),
              ),
            ),

            // Middle pulsing ring
            Container(
              width: (150 + 15 * _pulseAnimation.value).w,
              height: (150 + 15 * _pulseAnimation.value).w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primaryColor.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
            ),

            // Inner avatar with rich emerald gradient border & glow
            Container(
              width: 136.w,
              height: 136.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF34D399),
                    AppColors.primaryColor,
                    Color(0xFF047857),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.45),
                    blurRadius: 26,
                    spreadRadius: 2,
                  ),
                ],
              ),
              padding: EdgeInsets.all(3.5.w),
              child: ClipOval(
                child: Container(
                  color: const Color(0xFF0A2217),
                  child: _effectiveAvatar != null
                      ? CachedNetworkImage(
                          imageUrl: _effectiveAvatar!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Center(
                            child: SizedBox(
                              width: 24.w,
                              height: 24.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor),
                              ),
                            ),
                          ),
                          errorWidget: (context, url, error) => Image.asset(
                            'assets/images/default_avatar.jpg',
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.person_rounded,
                              color: Colors.white70,
                              size: 58.sp,
                            ),
                          ),
                        )
                      : Image.asset(
                          'assets/images/default_avatar.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.person_rounded,
                            color: Colors.white70,
                            size: 58.sp,
                          ),
                        ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ControlBtn extends StatelessWidget {
  final IconData icon;
  final bool isHighlighted;
  final VoidCallback onTap;
  final Color? backgroundColor;

  const _ControlBtn({
    required this.icon,
    required this.isHighlighted,
    required this.onTap,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: backgroundColor ?? (isHighlighted ? Colors.white : Colors.white24),
        ),
        child: Icon(
          icon,
          color: backgroundColor != null
              ? Colors.white
              : (isHighlighted ? AppColors.primaryColor : Colors.white),
          size: 26.sp,
        ),
      ),
    );
  }
}

class _EndCallBtn extends StatelessWidget {
  final VoidCallback onTap;
  const _EndCallBtn({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: Color(0xFFE63946),
        ),
        child: Icon(Icons.call_end_rounded, color: Colors.white, size: 28.sp),
      ),
    );
  }
}