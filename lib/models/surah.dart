class Surah {
  final int number;
  final String name;
  final String englishName;
  final int numberOfAyahs;
  final String revelationType;

  Surah({
    required this.number,
    required this.name,
    required this.englishName,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  factory Surah.fromMap(Map<String, dynamic> map) {
    return Surah(
      number: map['number'] as int,
      name: map['name'] as String,
      englishName: map['englishName'] as String,
      numberOfAyahs: map['numberOfAyahs'] as int,
      revelationType: map['revelationType'] as String,
    );
  }

  String get revelationLabel => revelationType == 'Meccan' ? 'مكية' : 'مدنية';
}

class Ayah {
  final int numberInSurah;
  final String text;

  Ayah({required this.numberInSurah, required this.text});

  factory Ayah.fromMap(Map<String, dynamic> map) {
    return Ayah(
      numberInSurah: map['numberInSurah'] as int,
      text: map['text'] as String,
    );
  }
}
