import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/models/rate_teacher_request.dart';
import '../data/models/rate_teacher_response.dart';
import '../data/repo/teacher_repo.dart';
import '../../../../core/networking/api_result.dart';
import '../../../../core/networking/api_error_model.dart';

abstract class TeacherRatingState {
  const TeacherRatingState();
}

class TeacherRatingInitial extends TeacherRatingState {}

class TeacherRatingLoading extends TeacherRatingState {}

class TeacherRatingSuccess extends TeacherRatingState {
  final RateTeacherResponse response;
  const TeacherRatingSuccess(this.response);
}

class TeacherRatingError extends TeacherRatingState {
  final ApiErrorModel error;
  const TeacherRatingError(this.error);
}

class TeacherRatingCubit extends Cubit<TeacherRatingState> {
  final TeacherRepo _teacherRepo;

  TeacherRatingCubit(this._teacherRepo) : super(TeacherRatingInitial());

  Future<void> rateTeacher(RateTeacherRequest request) async {
    emit(TeacherRatingLoading());
    final result = await _teacherRepo.rateTeacher(request);

    switch (result) {
      case Success(data: final data):
        emit(TeacherRatingSuccess(data));
      case Failure(error: final error):
        emit(TeacherRatingError(error));
    }
  }
}
