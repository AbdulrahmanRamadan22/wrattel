import '../../../../core/networking/api_error_model.dart';
import '../data/models/contact_settings_response.dart';

sealed class ContactState {
  const ContactState();
}

final class ContactInitial extends ContactState {
  const ContactInitial();
}

final class ContactLoading extends ContactState {
  const ContactLoading();
}

final class ContactSuccess extends ContactState {
  final ContactData contactData;
  const ContactSuccess(this.contactData);
}

final class ContactError extends ContactState {
  final ApiErrorModel errorModel;
  const ContactError(this.errorModel);
}
