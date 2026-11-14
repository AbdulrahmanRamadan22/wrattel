import 'dart:async';
import 'dart:ui';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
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
import 'package:wrattel/features/teacher/logic/teacher_cubit.dart';
import 'package:wrattel/features/booking/logic/booking_cubit.dart';

import '../../../core/routing/routes_name.dart';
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

  // Timer for call duration
  Timer? _timer;
  int _duration = 0;

  // تايمر انتظار رد المعلم (35 ثانية)
  Timer? _ringingTimeoutTimer;

  @override
  void initState() {
    super.initState();
    _isVideoEnabled = widget.isVideo;
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // إذا كانت مكالمة مباشرة، نستمع لأحداث إنهاء المكالمة من الطرف الآخر
    // ونشغل تايمر أقصى مدة للرنين (35 ثانية) لو المعلم ماردش
    if (widget.isPrivateCall) {
      _startRingingTimeout();
      try {
        context.read<TeacherCubit>().onCallEndedByPeer = (callId) {
          if (mounted && (callId == 0 || callId == widget.sessionId)) {
            _handleTeacherNoAnswerOrRejected(
              message: 'تم إنهاء أو رفض المكالمة من طرف المعلم',
            );
          }
        };
      } catch (e) {
        debugPrint('⚠️ VoiceSessionScreen: TeacherCubit listener error: $e');
      }
    }

    initAgora();
  }

  void _startRingingTimeout() {
    _ringingTimeoutTimer?.cancel();
    _ringingTimeoutTimer = Timer(const Duration(seconds: 35), () {
      // إذا انقضت 35 ثانية ولم ينضم المعلم بعد (_remoteUid == null)
      if (mounted && _remoteUid == null && !_isCallEnded) {
        _handleTeacherNoAnswerOrRejected(
          message: 'المعلم لم يقم بالرد على المكالمة، يرجى المحاولة لاحقاً.',
        );
      }
    });
  }

  void _handleTeacherNoAnswerOrRejected({required String message}) {
    if (!mounted || _isCallEnded) return;

    setState(() {
      _isCallEnded = true;
    });

    _ringingTimeoutTimer?.cancel();
    _stopTimer();
    _disposeAgora();

    // إرسال إشعار للخادم بإنهاء المكالمة
    if (widget.isPrivateCall) {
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

    Navigator.of(context).pop();
  }

  Future<void> initAgora() async {
    try {
      String appId = (widget.joinResponse.data?.appId ?? kAgoraAppId).trim();
      if (appId.isEmpty) {
        appId = kAgoraAppId.trim();
      }

      // request permissions
      if (widget.isVideo) {
        await [Permission.microphone, Permission.camera].request();
      } else {
        await [Permission.microphone].request();
      }

      // create the engine
      _engine = createAgoraRtcEngine();
      await _engine.initialize(RtcEngineContext(
        appId: appId.trim(),
        channelProfile: widget.isPrivateCall 
            ? ChannelProfileType.channelProfileCommunication
            : ChannelProfileType.channelProfileLiveBroadcasting,
        audioScenario: AudioScenarioType.audioScenarioDefault,
      ));
      _engineInitialized = true;

      _engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            if (mounted) {
              setState(() {
                _localUserJoined = true;
              });
            }
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            if (mounted) {
              setState(() {
                _remoteUid = remoteUid;
                _ringingTimeoutTimer?.cancel(); // ألغِ تايمر الرنين لأن المعلم انضم للمكالمة بنجاح
                _startTimer();
              });
            }
          },
          onUserEnableVideo: (RtcConnection connection, int remoteUid, bool enabled) {
            if (mounted && _remoteUid == remoteUid) {
              setState(() {
                _remoteVideoEnabled = enabled;
              });
            }
          },
          onUserEnableLocalVideo: (RtcConnection connection, int remoteUid, bool enabled) {
            if (mounted && _remoteUid == remoteUid) {
              setState(() {
                _remoteVideoEnabled = enabled;
              });
            }
          },
          onUserOffline: (RtcConnection connection, int remoteUid,
              UserOfflineReasonType reason) {
            if (mounted && _remoteUid == remoteUid) {
              _handleEndCall();
            }
          },
        ),
      );

      await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

      // Enable video module so we can at least receive remote video
      if (widget.targetType != 'session' || widget.isVideo) {
        await _engine.enableVideo();
      }

      if (widget.isVideo) {
        await _engine.startPreview();
      }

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
    } catch (e) {
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  @override
  void dispose() {
    _ringingTimeoutTimer?.cancel();
    try {
      context.read<TeacherCubit>().onCallEndedByPeer = null;
    } catch (_) {}
    _pulseController.dispose();
    _disposeAgora();
    super.dispose();
  }

  Future<void> _disposeAgora() async {
    _ringingTimeoutTimer?.cancel();
    _stopTimer();
    if (!_engineInitialized) return;
    await _engine.leaveChannel();
    await _engine.release();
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

  void _handleEndCall() {
    if (!mounted || _isCallEnded) return;

    setState(() {
      _isCallEnded = true;
    });

    _stopTimer();
    _disposeAgora();
    
    final currentContext = context;
    final teacherId = widget.teacherId;
    final teacherName = widget.teacherName;
    final teacherAvatar = widget.teacherAvatar;
    final sessionId = widget.sessionId;
    final isPrivateCall = widget.isPrivateCall;

    if (widget.targetType == 'slot') {
      context.read<BookingCubit>().leaveScheduledCall(sessionId);
    } else if (isPrivateCall) {
      context.read<HomeCubit>().endCall(sessionId);
    } else {
      context.read<QuranRecitationCubit>().leaveSession(sessionId);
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
      Navigator.of(context).pop();
    }
  }

  String _formatDuration(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final remainingSeconds = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$remainingSeconds';
  }

  void _onToggleMute() {
    setState(() {
      _muted = !_muted;
    });
    _engine.muteLocalAudioStream(_muted);
  }

  void _onToggleSpeaker() {
    setState(() {
      _speakerOn = !_speakerOn;
    });
    _engine.setEnableSpeakerphone(_speakerOn);
  }

  Future<void> _onToggleVideo() async {
    if (!_isVideoEnabled) {
      await Permission.camera.request();
    }

    setState(() {
      _isVideoEnabled = !_isVideoEnabled;
    });

    if (_isVideoEnabled) {
      await _engine.enableVideo();
      await _engine.startPreview();
    } else {
      await _engine.stopPreview();
      await _engine.disableVideo();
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
            // 1. Background Layer (Remote Video or Blurred Avatar)
            _buildBackground(),

            // 2. Dark Overlay
            Container(
              color: Colors.black.withValues(alpha: 0.4),
            ),

            // 3. Audio Avatar & Info
            if (!_remoteVideoEnabled || _remoteUid == null)
              Align(
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildAudioAvatar(),
                    SizedBox(height: 32.h),
                    Text(
                      widget.teacherName ?? 'مقرأة الفجر المباشرة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
                    ),
                    if (_remoteUid == null) ...[
                      SizedBox(height: 8.h),
                      Text(
                        _isVideoEnabled ? "جاري الاتصال فيديو..." : "جاري الاتصال الصوتي...",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 16.sp,
                          fontFamily: 'Cairo',
                        ),
                      ),
                    ],
                  ],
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
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      _formatDuration(_duration),
                      style: TextStyle(
                        color: AppColors.primaryColor,
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Cairo',
                      ),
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
                        _handleEndCall();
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
                ],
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
                          onTap: _handleEndCall,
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
    
    if (widget.teacherAvatar != null && widget.teacherAvatar!.isNotEmpty) {
      return SizedBox.expand(
        child: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: widget.teacherAvatar!,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(color: Colors.black45),
              errorWidget: (context, url, error) => Container(color: Colors.black45),
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(color: Colors.black45),
            ),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.primaryColor.withValues(alpha: 0.8), AppColors.textPrimaryColor],
        ),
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
            if (_remoteUid == null) ...[
              Container(
                width: (160 + 40 * _pulseAnimation.value).w,
                height: (160 + 40 * _pulseAnimation.value).w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor.withValues(alpha: 0.08 * (1 - _pulseAnimation.value)),
                ),
              ),
            ],
            Container(
              width: 160.w,
              height: 160.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white10,
                border: Border.all(color: Colors.white30, width: 2),
              ),
              padding: EdgeInsets.all(12.w),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: widget.teacherAvatar != null && widget.teacherAvatar!.isNotEmpty
                      ? DecorationImage(
                          image: CachedNetworkImageProvider(widget.teacherAvatar!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: widget.teacherAvatar == null || widget.teacherAvatar!.isEmpty
                    ? Center(child: Icon(Icons.person_rounded, color: Colors.white, size: 60.sp))
                    : null,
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