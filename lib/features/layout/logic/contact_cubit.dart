import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/networking/api_result.dart';
import '../data/repo/contact_repo.dart';
import 'contact_state.dart';

class ContactCubit extends Cubit<ContactState> {
  final ContactRepo _contactRepo;

  ContactCubit(this._contactRepo) : super(const ContactInitial());

  Future<void> getContactSettings() async {
    emit(const ContactLoading());
    final result = await _contactRepo.getContactSettings();

    switch (result) {
      case Success(data: final response):
        if (response.data != null) {
          emit(ContactSuccess(response.data!));
        } else {
          emit(const ContactInitial());
        }
      case Failure(error: final error):
        emit(ContactError(error));
    }
  }
}
