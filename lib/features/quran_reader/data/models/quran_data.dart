class QuranRemoteModel {
  final String version;
  final String lastUpdated;
  final QuranCdnModel cdn;
  final MushafModel mushaf;
  final List<SurahModel> surahs;
  final List<JuzModel> juzs;

  QuranRemoteModel({
    required this.version,
    required this.lastUpdated,
    required this.cdn,
    required this.mushaf,
    required this.surahs,
    required this.juzs,
  });

  factory QuranRemoteModel.fromJson(Map<String, dynamic> json) {
    return QuranRemoteModel(
      version: json['version'] ?? '1.0.0',
      lastUpdated: json['last_updated'] ?? '',
      cdn: QuranCdnModel.fromJson(json['cdn'] ?? {}),
      mushaf: MushafModel.fromJson(json['mushaf'] ?? {}),
      surahs: (json['surahs'] as List?)?.map((e) => SurahModel.fromJson(e)).toList() ?? [],
      juzs: (json['juz'] as List?)?.map((e) => JuzModel.fromJson(e)).toList() ?? [],
    );
  }
}

class QuranCdnModel {
  final String baseUrl;
  final String imagePath;
  final String imageFormat;

  QuranCdnModel({required this.baseUrl, required this.imagePath, required this.imageFormat});

  factory QuranCdnModel.fromJson(Map<String, dynamic> json) {
    return QuranCdnModel(
      baseUrl: json['base_url'] ?? '',
      imagePath: json['image_path'] ?? '',
      imageFormat: json['image_format'] ?? 'png',
    );
  }
}

class MushafModel {
  final String id;
  final String name;
  final String nameEn;
  final String description;
  final int totalPages;
  final int totalSurahs;
  final int totalJuz;

  MushafModel({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.description,
    required this.totalPages,
    required this.totalSurahs,
    required this.totalJuz,
  });

  factory MushafModel.fromJson(Map<String, dynamic> json) {
    return MushafModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      nameEn: json['name_en'] ?? '',
      description: json['description'] ?? '',
      totalPages: json['total_pages'] ?? 604,
      totalSurahs: json['total_surahs'] ?? 114,
      totalJuz: json['total_juz'] ?? 30,
    );
  }
}

class SurahModel {
  final int number;
  final String name;
  final String nameEn;
  final String type;
  final int verses;
  final int startPage;
  final int endPage;
  final int juz;

  SurahModel({
    required this.number,
    required this.name,
    required this.nameEn,
    required this.type,
    required this.verses,
    required this.startPage,
    required this.endPage,
    required this.juz,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) {
    return SurahModel(
      number: json['number'] ?? 0,
      name: json['name'] ?? '',
      nameEn: json['name_en'] ?? '',
      type: json['type'] ?? '',
      verses: json['verses'] ?? 0,
      startPage: json['start_page'] ?? 0,
      endPage: json['end_page'] ?? 0,
      juz: json['juz'] ?? 0,
    );
  }
}

class JuzModel {
  final int number;
  final String name;
  final int startPage;
  final int endPage;

  JuzModel({required this.number, required this.name, required this.startPage, required this.endPage});

  factory JuzModel.fromJson(Map<String, dynamic> json) {
    return JuzModel(
      number: json['number'] ?? 0,
      name: json['name'] ?? '',
      startPage: json['start_page'] ?? 0,
      endPage: json['end_page'] ?? 0,
    );
  }
}