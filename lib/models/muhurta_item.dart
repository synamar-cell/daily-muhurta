class MuhurtaItem {
  const MuhurtaItem({
    required this.id,
    required this.englishName,
    required this.teluguName,
    required this.category,
  });

  final String id;
  final String englishName;
  final String teluguName;
  final MuhurtaCategory category;
}

enum MuhurtaCategory { auspicious, avoid }

const auspiciousItems = <MuhurtaItem>[
  MuhurtaItem(
      id: 'brahma',
      englishName: 'Brahma Muhurta',
      teluguName: 'బ్రహ్మ ముహూర్తం',
      category: MuhurtaCategory.auspicious),
  MuhurtaItem(
      id: 'pratah',
      englishName: 'Pratah Sandhya',
      teluguName: 'ప్రాతః సంధ్య',
      category: MuhurtaCategory.auspicious),
  MuhurtaItem(
      id: 'abhijit',
      englishName: 'Abhijit Muhurta',
      teluguName: 'అభిజిత్ ముహూర్తం',
      category: MuhurtaCategory.auspicious),
  MuhurtaItem(
      id: 'vijaya',
      englishName: 'Vijaya Muhurta',
      teluguName: 'విజయ ముహూర్తం',
      category: MuhurtaCategory.auspicious),
  MuhurtaItem(
      id: 'godhuli',
      englishName: 'Godhuli Bela',
      teluguName: 'గోధూళి వేళ',
      category: MuhurtaCategory.auspicious),
  MuhurtaItem(
      id: 'sayam',
      englishName: 'Sayam Sandhya',
      teluguName: 'సాయం సంధ్య',
      category: MuhurtaCategory.auspicious),
  // Computed by PanchangCalculator (nakshatra ghati scaling), merged
  // into the auspicious section by the home screen.
  MuhurtaItem(
      id: 'amrit',
      englishName: 'Amrit Kalam',
      teluguName: 'అమృత కాలం',
      category: MuhurtaCategory.auspicious),
];

const avoidItems = <MuhurtaItem>[
  MuhurtaItem(
      id: 'rahu',
      englishName: 'Rahu Kala',
      teluguName: 'రాహు కాలం',
      category: MuhurtaCategory.avoid),
  MuhurtaItem(
      id: 'yama',
      englishName: 'Yamaganda',
      teluguName: 'యమగండం',
      category: MuhurtaCategory.avoid),
  MuhurtaItem(
      id: 'gulika',
      englishName: 'Gulika Kala',
      teluguName: 'గుళిక కాలం',
      category: MuhurtaCategory.avoid),
  MuhurtaItem(
      id: 'nishita',
      englishName: 'Nishita Kala',
      teluguName: 'నిశిత కాలం',
      category: MuhurtaCategory.avoid),
  // Computed by PanchangCalculator, merged into the avoid section by
  // the home screen.
  MuhurtaItem(
      id: 'durmuhurta',
      englishName: 'Durmuhurta',
      teluguName: 'దుర్ముహూర్తం',
      category: MuhurtaCategory.avoid),
  MuhurtaItem(
      id: 'varjyam',
      englishName: 'Varjyam',
      teluguName: 'వర్జ్యం',
      category: MuhurtaCategory.avoid),
];
