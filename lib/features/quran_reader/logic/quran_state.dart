
import 'package:equatable/equatable.dart';

import '../data/models/quran_data.dart';

abstract class QuranState extends Equatable {
  const QuranState();

  @override
  List<Object?> get props => [];
}

class QuranInitial extends QuranState {}

class QuranLoading extends QuranState {}

class QuranLoaded extends QuranState {
  final QuranRemoteModel metadata;
  final int currentPage;
  final bool showControls;

  const QuranLoaded({
    required this.metadata,
    required this.currentPage,
    this.showControls = true,
  });

  QuranLoaded copyWith({
    QuranRemoteModel? metadata,
    int? currentPage,
    bool? showControls,
  }) {
    return QuranLoaded(
      metadata: metadata ?? this.metadata,
      currentPage: currentPage ?? this.currentPage,
      showControls: showControls ?? this.showControls,
    );
  }

  @override
  List<Object?> get props => [metadata, currentPage, showControls];
}

class QuranError extends QuranState {
  final String message;
  const QuranError(this.message);

  @override
  List<Object?> get props => [message];
}