import 'dart:async';
import 'dart:ui';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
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

const String kAgoraAppId = "6682980a1c8948ad945fcf00ee47a4c1";

class VoiceSessionScreen extends StatefulWidget {
  final JoinSessionResponse joinResponse;
  final int sessionId;
  final String? teacherName;
  final String? teacherAvatar;
  final bool isVideo;
  final bool isPrivateCall;

  const VoiceSessionScreen({
    super.key,
    required this.joinResponse,
    required this.sessionId,
    this.teacherName,
    this.teacherAvatar,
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
  bool _speakerOn = true;
  late bool _isVideoEnabled;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  // Timer for call duration
  Timer? _timer;
  int _duration = 0;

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
    initAgora();
  }

  Future<void> initAgora() async {
    try {
      debugPrint("Initializing Agora with AppId: $kAgoraAppId");
      debugPrint("Token: ${widget.joinResponse.data?.agoraToken}");
      debugPrint("Channel: ${widget.joinResponse.data?.channelName}");
      debugPrint("UID: ${widget.joinResponse.data?.uid}");

      // request permissions
      if (widget.isVideo) {
        await [Permission.microphone, Permission.camera].request();
      } else {
        await [Permission.microphone].request();
      }

      // create the engine
      _engine = createAgoraRtcEngine();
      await _engine.initialize(RtcEngineContext(
        appId: kAgoraAppId,
        channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
      ));
      _engineInitialized = true;

      _engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
            debugPrint("local user ${connection.localUid} joined");
            setState(() {
              _localUserJoined = true;
            });
          },
          onUserJoined: (RtcConnection connection, int remoteUid, int elapsed) {
            debugPrint("remote user $remoteUid joined");
            setState(() {
              _remoteUid = remoteUid;
              _startTimer();
            });
          },
          onUserOffline: (RtcConnection connection, int remoteUid,
              UserOfflineReasonType reason) {
            debugPrint("remote user $remoteUid left channel");
            _stopTimer();
            if (mounted) {
              Navigator.of(context).pop();
              if (widget.isPrivateCall) {
                context.read<HomeCubit>().endCall(widget.sessionId);
              } else {
                context.read<QuranRecitationCubit>().leaveSession(widget.sessionId);
              }
            }
          },
          onTokenPrivilegeWillExpire: (RtcConnection connection, String token) {
            debugPrint(
                '[onTokenPrivilegeWillExpire] connection: ${connection.toJson()}, token: $token');
          },
        ),
      );

      await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);

      if (widget.isVideo) {
        await _engine.enableVideo();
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
          autoSubscribeVideo: widget.isVideo,
        ),
      );
    } catch (e) {
      debugPrint("Error initializing Agora: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "خطأ في الاتصال: $e",
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _disposeAgora();
    super.dispose();
  }

  Future<void> _disposeAgora() async {
    _stopTimer();
    if (!_engineInitialized) return;
    await _engine.leaveChannel();
    await _engine.release();
  }

  void _startTimer() {
    _timer?.cancel();
    _duration = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _duration++;
        });
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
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
            if (state is EndCallSuccess) {
              Navigator.of(context).pop();
            }
          },
        ),
        BlocListener<QuranRecitationCubit, QuranRecitationState>(
          listener: (context, state) {
            if (state is LeaveSessionSuccess) {
              Navigator.of(context).pop();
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

            // 3. Audio Avatar & Info (If Audio Call or Video hasn't started)
            if (!_isVideoEnabled || _remoteUid == null)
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
                        shadows: const [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      _remoteUid != null 
                          ? _formatDuration(_duration) 
                          : (_isVideoEnabled ? "جاري الاتصال فيديو..." : "جاري الاتصال الصوتي..."),
                      style: TextStyle(
                        color: _remoteUid != null ? AppColors.primaryColor : Colors.white70,
                        fontSize: _remoteUid != null ? 20.sp : 16.sp,
                        fontWeight: _remoteUid != null ? FontWeight.bold : FontWeight.normal,
                        fontFamily: 'Cairo',
                        letterSpacing: 1.2,
                        shadows: const [
                          Shadow(
                            color: Colors.black54,
                            blurRadius: 5,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

            // 4. Local Video PIP (Top Right)
            if (_isVideoEnabled && _localUserJoined && _remoteUid != null)
              Positioned(
                top: MediaQuery.paddingOf(context).top + 16.h,
                right: 16.w,
                child: Container(
                  width: 110.w,
                  height: 150.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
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

            // 5. Back Button (Top Left)
            Positioned(
              top: MediaQuery.paddingOf(context).top + 16.h,
              left: 16.w,
              child: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                  child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20.sp),
                ),
              ),
            ),

            // 6. Glassmorphic Control Panel (Bottom)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(bottom: 40.h, left: 24.w, right: 24.w),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(30.r),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(30.r),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.2),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _ControlBtn(
                            icon: _muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                            isOff: _muted,
                            onTap: _onToggleMute,
                          ),
                          _ControlBtn(
                            icon: _speakerOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                            isOff: !_speakerOn,
                            onTap: _onToggleSpeaker,
                          ),
                          _ControlBtn(
                            icon: _isVideoEnabled ? Icons.videocam_rounded : Icons.videocam_off_rounded,
                            isOff: !_isVideoEnabled,
                            onTap: _onToggleVideo,
                          ),
                          _EndCallBtn(
                            onTap: () {
                              Navigator.of(context).pop();
                              if (widget.isPrivateCall) {
                                context.read<HomeCubit>().endCall(widget.sessionId);
                              } else {
                                context.read<QuranRecitationCubit>().leaveSession(widget.sessionId);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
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
    if (_isVideoEnabled && _remoteUid != null) {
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
            Image.network(
              widget.teacherAvatar!,
              fit: BoxFit.cover,
            ),
            BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
              child: Container(
                color: Colors.black.withValues(alpha: 0.4),
              ),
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
          colors: [
            AppColors.primaryColor.withValues(alpha: 0.8),
            AppColors.textPrimaryColor,
          ],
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
            // Outermost pulse ring
            if (_remoteUid == null) ...[
              Container(
                width: (160 + 40 * _pulseAnimation.value).w,
                height: (160 + 40 * _pulseAnimation.value).w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor.withValues(
                      alpha: 0.08 * (1 - _pulseAnimation.value)),
                ),
              ),
              Container(
                width: (160 + 20 * _pulseAnimation.value).w,
                height: (160 + 20 * _pulseAnimation.value).w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor.withValues(
                      alpha: 0.12 * (1 - _pulseAnimation.value)),
                ),
              ),
            ],
            // Main avatar container
            Container(
              width: 160.w,
              height: 160.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.1),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.3),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                    blurRadius: 50,
                    spreadRadius: 10,
                  ),
                ],
              ),
              padding: EdgeInsets.all(12.w),
              child: Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor.withValues(alpha: 0.2),
                  image: widget.teacherAvatar != null &&
                          widget.teacherAvatar!.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(widget.teacherAvatar!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: widget.teacherAvatar == null ||
                        widget.teacherAvatar!.isEmpty
                    ? Center(
                        child: Icon(
                          Icons.person_rounded,
                          color: Colors.white,
                          size: 60.sp,
                        ),
                      )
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
  final bool isOff;
  final VoidCallback onTap;

  const _ControlBtn({
    required this.icon,
    required this.isOff,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isOff ? Colors.white : Colors.white.withValues(alpha: 0.25),
        ),
        child: Icon(
          icon,
          color: isOff ? Colors.black87 : Colors.white,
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
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFE63946), // Premium vibrant red
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE63946).withValues(alpha: 0.4),
              blurRadius: 15,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          Icons.call_end_rounded,
          color: Colors.white,
          size: 28.sp,
        ),
      ),
    );
  }
}