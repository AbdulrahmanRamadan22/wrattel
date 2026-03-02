import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wrattel/core/theme/app_colors.dart';
import 'package:wrattel/core/theme/app_text_styles.dart';
import 'package:wrattel/features/home/data/models/join_session_response.dart';
import 'package:wrattel/features/home/logic/home_cubit.dart';
import 'package:wrattel/features/home/logic/home_state.dart';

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

class _VoiceSessionScreenState extends State<VoiceSessionScreen> {
  late RtcEngine _engine;
  bool _engineInitialized = false;
  bool _localUserJoined = false;
  int? _remoteUid;
  bool _muted = false;
  bool _speakerOn = true;
  late bool _isVideoEnabled;

  @override
  void initState() {
    super.initState();
    _isVideoEnabled = widget.isVideo;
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
            });
          },
          onUserOffline: (RtcConnection connection, int remoteUid,
              UserOfflineReasonType reason) {
            debugPrint("remote user $remoteUid left channel");
            if (mounted) {
              Navigator.of(context).pop();
              if (widget.isPrivateCall) {
                context.read<HomeCubit>().endCall(widget.sessionId);
              } else {
                context.read<HomeCubit>().leaveSession(widget.sessionId);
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
            content: Text("خطأ في الاتصال: $e"),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.of(context).pop();
      }
    }
  }

  @override
  void dispose() {
    _disposeAgora();
    super.dispose();
  }

  Future<void> _disposeAgora() async {
    if (!_engineInitialized) return;
    await _engine.leaveChannel();
    await _engine.release();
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
    return BlocListener<HomeCubit, HomeState>(
      listener: (context, state) {
        if (state is LeaveSessionSuccess || state is EndCallSuccess) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.textPrimaryColor,
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Spacer(),
                if (_isVideoEnabled && _remoteUid != null)
                  Container(
                    height: 400.h,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20.r),
                      child: AgoraVideoView(
                        controller: VideoViewController.remote(
                          rtcEngine: _engine,
                          canvas: VideoCanvas(uid: _remoteUid),
                          connection: RtcConnection(
                              channelId:
                                  widget.joinResponse.data?.channelName),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 120.w,
                    height: 120.w,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                      image: widget.teacherAvatar != null
                          ? DecorationImage(
                              image: NetworkImage(widget.teacherAvatar!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: widget.teacherAvatar == null
                        ? Center(
                            child: Icon(
                              Icons.person_rounded,
                              color: AppColors.primaryColor,
                              size: 60.sp,
                            ),
                          )
                        : null,
                  ),
                if (_isVideoEnabled && _localUserJoined)
                  Padding(
                    padding: EdgeInsets.only(top: 16.h),
                    child: SizedBox(
                      width: 120.w,
                      height: 160.h,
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
                SizedBox(height: 32.h),
                Text(
                  widget.teacherName ?? 'مقرأة الفجر المباشرة',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: Colors.white,
                    fontSize: 24.sp,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  _localUserJoined ? "متصل الآن" : "جاري الاتصال...",
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white70,
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ActionButton(
                      onPressed: _onToggleMute,
                      icon: _muted
                          ? Icons.mic_off_rounded
                          : Icons.mic_rounded,
                      label: _muted ? 'إلغاء الكتم' : 'كتم الصوت',
                      color: _muted ? Colors.white24 : Colors.white10,
                    ),
                    _ActionButton(
                      onPressed: _onToggleSpeaker,
                      icon: _speakerOn
                          ? Icons.volume_up_rounded
                          : Icons.volume_down_rounded,
                      label: _speakerOn ? 'مكبر الصوت' : 'سماعة الأذن',
                      color: _speakerOn
                          ? AppColors.primaryColor.withValues(alpha: 0.2)
                          : Colors.white10,
                    ),
                    _ActionButton(
                      onPressed: _onToggleVideo,
                      icon: _isVideoEnabled
                          ? Icons.videocam_rounded
                          : Icons.videocam_off_rounded,
                      label:
                          _isVideoEnabled ? 'إيقاف الفيديو' : 'تشغيل الفيديو',
                      color: _isVideoEnabled
                          ? AppColors.primaryColor.withValues(alpha: 0.2)
                          : Colors.white10,
                    ),
                    _ActionButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        if (widget.isPrivateCall) {
                          context
                              .read<HomeCubit>()
                              .endCall(widget.sessionId);
                        } else {
                          context
                              .read<HomeCubit>()
                              .leaveSession(widget.sessionId);
                        }
                      },
                      icon: Icons.call_end_rounded,
                      label: 'مغادرة',
                      color: Colors.redAccent,
                    ),
                  ],
                ),
                SizedBox(height: 48.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color color;

  const _ActionButton({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: onPressed,
          child: Container(
            width: 64.w,
            height: 64.w,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 32.sp,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}