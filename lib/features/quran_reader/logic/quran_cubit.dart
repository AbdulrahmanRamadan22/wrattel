import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wrattel/features/quran_reader/data/models/quran_data.dart';
import 'package:wrattel/features/quran_reader/data/repo/quran_repository.dart';

import 'quran_state.dart';

class QuranCubit extends Cubit<QuranState> {
  final QuranRepository _repo;

  QuranCubit(this._repo) : super(QuranInitial());

  Future<void> loadMetadata({int? initialPage}) async {
    emit(QuranLoading());
    final metadata = await _repo.getQuranMetadata();
    if (metadata == null) {
      emit(const QuranError('فشل تحميل بيانات القرآن'));
      return;
    }
    final lastPage = initialPage ?? _repo.getLastReadPage();
    emit(QuranLoaded(metadata: metadata, currentPage: lastPage));
  }

  void changePage(int page) {
    final current = state;
    if (current is QuranLoaded) {
      _repo.saveLastReadPage(page);
      emit(current.copyWith(currentPage: page));
    }
  }

  void toggleControls() {
    final current = state;
    if (current is QuranLoaded) {
      emit(current.copyWith(showControls: !current.showControls));
    }
  }

  String getPageImageUrl(int page) {
    final current = state;
    if (current is QuranLoaded) {
      return _repo.getPageImageUrl(current.metadata, page);
    }
    return 'https://your-domain.hostinger.com/quran/madina/${page.toString().padLeft(3, '0')}.png';
  }

  String getCurrentPageTitle(int currentPage) {
    final current = state;
    if (current is! QuranLoaded) return 'جاري التحميل...';

    final surah = current.metadata.surahs.reversed.firstWhere(
      (s) => currentPage >= s.startPage,
      orElse: () => current.metadata.surahs.first,
    );

    final juz = current.metadata.juzs.reversed.firstWhere(
      (j) => currentPage >= j.startPage,
      orElse: () => current.metadata.juzs.first,
    );

    return 'سورة ${surah.name} - ${juz.name}';
  }

  int getTotalPages() {
    final current = state;
    if (current is QuranLoaded) return current.metadata.mushaf.totalPages;
    return 604;
  }

  List<SurahModel> getSurahs() {
    final current = state;
    if (current is QuranLoaded) return current.metadata.surahs;
    return [];
  }

  List<JuzModel> getJuzs() {
    final current = state;
    if (current is QuranLoaded) return current.metadata.juzs;
    return [];
  }
}