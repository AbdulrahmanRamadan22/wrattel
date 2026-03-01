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

class VoiceSessionScreen extends StatefulWidget {
  final JoinSessionResponse joinResponse;
  final int sessionId;
  final String? teacherName;
  final String? teacherAvatar;

  const VoiceSessionScreen({
    super.key,
    required this.joinResponse,
    required this.sessionId,
    this.teacherName,
    this.teacherAvatar,
  });

  @override
  State<VoiceSessionScreen> createState() => _VoiceSessionScreenState();
}

class _VoiceSessionScreenState extends State<VoiceSessionScreen> {
  late RtcEngine _engine;
  bool _localUserJoined = false;
  bool _muted = false;
  bool _speakerOn = true;

  @override
  void initState() {
    super.initState();
    initAgora();
  }

  Future<void> initAgora() async {
    // retrieve permissions
    await [Permission.microphone].request();

    // create the engine
    _engine = createAgoraRtcEngine();
    await _engine.initialize(RtcEngineContext(
      appId: widget.joinResponse.data?.appId ?? '',
      channelProfile: ChannelProfileType.channelProfileLiveBroadcasting,
    ));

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
        },
        onUserOffline: (RtcConnection connection, int remoteUid,
            UserOfflineReasonType reason) {
          debugPrint("remote user $remoteUid left channel");
          // If teacher leaves, student should leave too
          if (mounted) {
            Navigator.of(context).pop();
            context.read<HomeCubit>().leaveSession(widget.sessionId);
          }
        },
        onTokenPrivilegeWillExpire: (RtcConnection connection, String token) {
          debugPrint(
              '[onTokenPrivilegeWillExpire] connection: ${connection.toJson()}, token: $token');
        },
      ),
    );

    await _engine.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    
    // Join channel with voice only configuration
    await _engine.joinChannel(
      token: widget.joinResponse.data?.agoraToken ?? '',
      channelId: widget.joinResponse.data?.channelName ?? '',
      uid: widget.joinResponse.data?.uid ?? 0,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        publishCameraTrack: false,
        publishMicrophoneTrack: true,
        autoSubscribeAudio: true,
        autoSubscribeVideo: false,
      ),
    );
  }

  @override
  void dispose() {
    _disposeAgora();
    super.dispose();
  }

  Future<void> _disposeAgora() async {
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

  @override
  Widget build(BuildContext context) {
    return BlocListener<HomeCubit, HomeState>(
      listener: (context, state) {
        if (state is LeaveSessionSuccess) {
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
                      icon: _muted ? Icons.mic_off_rounded : Icons.mic_rounded,
                      label: _muted ? 'إلغاء الكتم' : 'كتم الصوت',
                      color: _muted ? Colors.white24 : Colors.white10,
                    ),
                    _ActionButton(
                      onPressed: _onToggleSpeaker,
                      icon: _speakerOn ? Icons.volume_up_rounded : Icons.volume_down_rounded,
                      label: _speakerOn ? 'مكبر الصوت' : 'سماعة الأذن',
                      color: _speakerOn ? AppColors.primaryColor.withValues(alpha: 0.2) : Colors.white10,
                    ),
                    _ActionButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.read<HomeCubit>().leaveSession(widget.sessionId);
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
