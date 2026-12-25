import 'constants.dart';

/// Hasil evaluasi kecocokan bahan resep terhadap bahan yang dimiliki pengguna.
class IngredientMatchSummary {
  const IngredientMatchSummary({
    required this.totalRequired,
    required this.matchedIngredients,
    required this.pantryBasicIngredients,
    required this.missingIngredients,
  });

  final int totalRequired;
  final List<String> matchedIngredients;
  final List<String> pantryBasicIngredients;
  final List<String> missingIngredients;

  int get availableCount =>
      matchedIngredients.length + pantryBasicIngredients.length;

  int get matchPercent {
    if (totalRequired <= 0) return 0;
    return ((availableCount / totalRequired) * 100).round().clamp(0, 100);
  }

  double get score {
    if (totalRequired <= 0) return 0.0;
    return availableCount / totalRequired;
  }

  bool isIngredientOwned(String ingredientName) {
    final target = IngredientMatcher.canonicalize(ingredientName);
    return matchedIngredients.any(
      (item) => IngredientMatcher.isIngredientMatch(item, target),
    );
  }

  bool isIngredientBasic(String ingredientName) {
    final target = IngredientMatcher.canonicalize(ingredientName);
    return pantryBasicIngredients.any(
      (item) => IngredientMatcher.isIngredientMatch(item, target),
    );
  }

  bool isIngredientAvailable(String ingredientName) =>
      isIngredientOwned(ingredientName) || isIngredientBasic(ingredientName);
}

/// Mesin normalisasi & pencocokan nama bahan makanan Indonesia.
///
/// Menyelesaikan masalah ketidakcocokan penulisan seperti:
/// - "Telur Ayam" vs "telur" / "telor"
/// - "Dada Ayam" vs "ayam"
/// - "Nasi Putih" vs "nasi"
/// - "Tahu Putih" vs "tahu"
/// sekaligus mencegah false positive seperti:
/// - "bawang merah" != "bawang putih" != "daun bawang" != "bawang bombay"
/// - "cabai merah" != "cabai rawit"
/// - "gula" != "gula merah"
/// - "kacang tanah" != "kacang panjang"
/// - "tahu" != "tauge"
/// - "tomat" != "saus tomat"
class IngredientMatcher {
  IngredientMatcher._();

  /// Peta sinonim & variasi umum bahan masakan Indonesia → nama kanonik.
  static const Map<String, String> _synonyms = {
    // Telur
    'telor': 'telur',
    'telor ayam': 'telur',
    'telur ayam': 'telur',
    'telur bebek': 'telur',
    'telur kampung': 'telur',
    'telur rebus': 'telur',
    'telur omega': 'telur',
    'kuning telur': 'telur',
    'putih telur': 'telur',
    // Ayam
    'dada ayam': 'ayam',
    'paha ayam': 'ayam',
    'fillet ayam': 'ayam',
    'filet ayam': 'ayam',
    'daging ayam': 'ayam',
    'ayam kampung': 'ayam',
    'ayam broiler': 'ayam',
    'ayam negeri': 'ayam',
    'ayam suwir': 'ayam',
    'ayam panggang': 'ayam',
    'ayam potong': 'ayam',
    'sayap ayam': 'ayam',
    'ceker ayam': 'ceker',
    // Nasi
    'nasi putih': 'nasi',
    'nasi hangat': 'nasi',
    'nasi merah': 'nasi',
    'nasi sisa': 'nasi',
    'nasi dingin': 'nasi',
    // Tahu & Tempe
    'tahu putih': 'tahu',
    'tahu kuning': 'tahu',
    'tahu pong': 'tahu',
    'tahu sutra': 'tahu',
    'tahu sutera': 'tahu',
    'tahu cina': 'tahu',
    'tahu sumedang': 'tahu',
    'tahu kotak': 'tahu',
    'tempe kedelai': 'tempe',
    'tempe papan': 'tempe',
    // Cabai
    'cabe': 'cabai',
    'cabe merah': 'cabai merah',
    'cabai keriting': 'cabai merah',
    'cabe keriting': 'cabai merah',
    'cabai merah keriting': 'cabai merah',
    'cabe merah keriting': 'cabai merah',
    'cabai merah besar': 'cabai merah',
    'cabe rawit': 'cabai rawit',
    'cabai rawit merah': 'cabai rawit',
    'cabai rawit hijau': 'cabai rawit',
    'cengek': 'cabai rawit',
    'lombok': 'cabai',
    // Bawang & rempah
    'sereh': 'serai',
    'bawang bombai': 'bawang bombay',
    'bombay': 'bawang bombay',
    'bombai': 'bawang bombay',
    'kemangi': 'daun kemangi',
    'bawang putih cincang': 'bawang putih',
    'bawang putih halus': 'bawang putih',
    'bawang putih geprek': 'bawang putih',
    'bawang merah iris': 'bawang merah',
    'bawang goreng': 'bawang merah',
    'daun bawang iris': 'daun bawang',
    'bawang prei': 'daun bawang',
    'kunci': 'temu kunci',
    'laos': 'lengkuas',
    // Sayuran
    'kubis': 'kol',
    'kol putih': 'kol',
    'kol ungu': 'kol',
    'sawi hijau': 'sawi',
    'sawi putih': 'sawi',
    'caisim': 'sawi',
    'pokcoy': 'sawi',
    'pakcoy': 'sawi',
    'tomat ceri': 'tomat',
    'tomat merah': 'tomat',
    'tomat hijau': 'tomat',
    'kentang dieng': 'kentang',
    'wortel lokal': 'wortel',
    'wortel impor': 'wortel',
    'wortel parut': 'wortel',
    'bayam hijau': 'bayam',
    'bayam merah': 'bayam',
    'kangkung darat': 'kangkung',
    'kangkung air': 'kangkung',
    'jagung manis': 'jagung',
    'jagung pipil': 'jagung',
    'terong ungu': 'terong',
    'terong hijau': 'terong',
    'terung': 'terong',
    'brokoli segar': 'brokoli',
    'toge': 'tauge',
    'taoge': 'tauge',
    'kecambah': 'tauge',
    'mentimun': 'timun',
    'ketimun': 'timun',
    'seledri cincang': 'seledri',
    'daun seledri': 'seledri',
    // Mie, tepung, bahan kering
    'mi telur': 'mie telur',
    'mie kuning': 'mie telur',
    'mi kuning': 'mie telur',
    'mie instan': 'mie telur',
    'mi instan': 'mie telur',
    'terigu': 'tepung terigu',
    'maizena': 'tepung maizena',
    'tapioka': 'tepung tapioka',
    'aci': 'tepung tapioka',
    'tepung kanji': 'tepung tapioka',
    'tepung sagu': 'tepung tapioka',
    'tepung roti': 'tepung panir',
    // Santan & susu
    'santan kelapa': 'santan',
    'santan instan': 'santan',
    'santan kental': 'santan',
    'santan cair': 'santan',
    'susu cair': 'susu',
    'susu uht': 'susu',
    'susu full cream': 'susu',
    'skm': 'susu kental manis',
    'keju cheddar': 'keju',
    'keju parut': 'keju',
    'keju mozarella': 'keju',
    'keju mozzarella': 'keju',
    // Protein laut & olahan
    'ikan kembung': 'ikan',
    'ikan lele': 'ikan',
    'ikan tongkol': 'ikan',
    'ikan nila': 'ikan',
    'ikan patin': 'ikan',
    'ikan bandeng': 'ikan',
    'ikan gurame': 'ikan',
    'ikan cue': 'ikan',
    'ikan pindang': 'ikan',
    'udang kupas': 'udang',
    'udang segar': 'udang',
    'daging': 'daging sapi',
    'sapi': 'daging sapi',
    'tetelan sapi': 'daging sapi',
    'sandung lamur': 'daging sapi',
    'daging sapi giling': 'daging sapi',
    'bakso sapi': 'bakso',
    'bakso ayam': 'bakso',
    'sosis sapi': 'sosis',
    'sosis ayam': 'sosis',
    // Bumbu dasar
    'gula pasir': 'gula',
    'gula putih': 'gula',
    'gula aren': 'gula merah',
    'gula jawa': 'gula merah',
    'lada': 'merica',
    'lada putih': 'merica',
    'lada hitam': 'merica',
    'merica bubuk': 'merica',
    'lada bubuk': 'merica',
    'minyak': 'minyak goreng',
    'minyak sayur': 'minyak goreng',
    'minyak kelapa': 'minyak goreng',
    'kecap': 'kecap manis',
    'air matang': 'air',
    'air panas': 'air',
    'air hangat': 'air',
    'garam dapur': 'garam',
    'garam halus': 'garam',
    // Buah
    'pisang kepok': 'pisang',
    'pisang raja': 'pisang',
    'pisang uli': 'pisang',
    'pisang tanduk': 'pisang',
    'pisang ambon': 'pisang',
    'pisang matang': 'pisang',
    // Kedelai & kacang
    'kacang kedelai rendam': 'kacang kedelai',
    'kedelai': 'kacang kedelai',
    // Lainnya
    'bubuk agar-agar coklat': 'agar-agar',
    'agar agar': 'agar-agar',
    'bubuk agar-agar': 'agar-agar',
    'roti tawar': 'roti',
  };

  /// Kata dasar aman yang boleh dicocokkan sebagai frasa (mis. "telur kampung" ↔ "telur").
  static const Set<String> _safeBaseNouns = {
    'telur',
    'ayam',
    'nasi',
    'tahu',
    'tempe',
    'ikan',
    'sawi',
    'pisang',
    'kentang',
    'wortel',
    'tomat',
    'udang',
    'bakso',
    'sosis',
    'keju',
    'bayam',
    'kangkung',
    'jagung',
    'terong',
    'brokoli',
    'jamur',
    'roti',
  };

  /// Modifier olahan/bumbu yang mengubah identitas bahan (mis. "saus tomat" != "tomat").
  static const Set<String> _excludedModifiers = {
    'saus',
    'kecap',
    'bubuk',
    'tepung',
    'minyak',
    'kaldu',
    'daun',
    'kulit',
    'kerupuk',
    'sambal',
    'abon',
    'selai',
    'pasta',
    'sirup',
    'essence',
    'perisa',
    'bumbu',
  };

  /// Daftar saran bahan kanonik untuk autocomplete di form tambah/edit bahan.
  static const List<String> canonicalIngredientSuggestions = [
    'air',
    'asam jawa',
    'ayam',
    'bakso',
    'bawang bombay',
    'bawang merah',
    'bawang putih',
    'bayam',
    'bihun',
    'brokoli',
    'buncis',
    'cabai merah',
    'cabai rawit',
    'cumi',
    'daging sapi',
    'daun bawang',
    'daun jeruk',
    'daun kemangi',
    'daun pandan',
    'daun salam',
    'garam',
    'gula',
    'gula merah',
    'ikan',
    'jagung',
    'jahe',
    'jamur',
    'jeruk limau',
    'jeruk nipis',
    'kacang panjang',
    'kacang tanah',
    'kaldu bubuk',
    'kangkung',
    'kecap asin',
    'kecap manis',
    'keju',
    'kembang kol',
    'kemiri',
    'kencur',
    'kentang',
    'ketumbar',
    'kol',
    'kunyit',
    'labu siam',
    'lengkuas',
    'margarin',
    'merica',
    'mie telur',
    'minyak goreng',
    'nasi',
    'oyong',
    'pala',
    'pare',
    'petai',
    'pisang',
    'roti',
    'santan',
    'saus sambal',
    'saus tiram',
    'saus tomat',
    'sawi',
    'seledri',
    'serai',
    'sosis',
    'soun',
    'susu',
    'tahu',
    'tauge',
    'telur',
    'tempe',
    'temu kunci',
    'tepung maizena',
    'tepung panir',
    'tepung tapioka',
    'tepung terigu',
    'terasi',
    'terong',
    'timun',
    'tomat',
    'udang',
    'wortel',
  ];

  /// Normalisasi dasar: lowercase, hapus catatan dalam kurung, tanda baca akhir,
  /// dan rapikan spasi ganda.
  static String normalize(String input) {
    var cleaned = input.trim().toLowerCase();
    // Hapus keterangan di dalam tanda kurung, mis. "selada (romaine atau iceberg)"
    cleaned = cleaned.replaceAll(RegExp(r'\([^)]*\)'), ' ');
    // Hapus angka takaran di belakang bila terbawa, mis. "telur ayam 3 butir" tidak diubah agresif,
    // cukup bersihkan tanda baca ujung.
    cleaned = cleaned.replaceAll(RegExp(r'[.,;:!?]+$'), '');
    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();
    return cleaned;
  }

  /// Ubah nama bahan menjadi bentuk kanonik menggunakan peta sinonim.
  static String canonicalize(String raw) {
    final normalized = normalize(raw);
    if (normalized.isEmpty) return '';
    final direct = _synonyms[normalized];
    if (direct != null) return direct;

    // Tangani bentuk jamak atau imbuhan "segar" / "matang" di akhir bila aman.
    if (normalized.endsWith(' segar')) {
      final base = normalized.substring(0, normalized.length - 6).trim();
      return _synonyms[base] ?? base;
    }
    return normalized;
  }

  /// Mengecek apakah dua nama bahan merujuk ke bahan yang sama.
  static bool isIngredientMatch(
    String recipeIngredient,
    String pantryIngredient,
  ) {
    final req = canonicalize(recipeIngredient);
    final owned = canonicalize(pantryIngredient);
    if (req.isEmpty || owned.isEmpty) return false;
    if (req == owned) return true;

    return _isSafeBaseNounMatch(req, owned) ||
        _isSafeBaseNounMatch(owned, req);
  }

  static bool _isSafeBaseNounMatch(String baseCandidate, String phrase) {
    if (!_safeBaseNouns.contains(baseCandidate)) return false;

    final phraseTokens = phrase.split(' ');
    if (phraseTokens.length < 2) return false;

    // Tolak jika frasa mengandung modifier olahan/bumbu/bagian lain
    if (phraseTokens.any(_excludedModifiers.contains)) return false;

    return phrase.startsWith('$baseCandidate ') ||
        phrase.endsWith(' $baseCandidate');
  }

  /// Mengecek apakah bahan termasuk bumbu/bahan dasar yang selalu tersedia.
  static bool isAlwaysAvailable(String ingredientName) {
    final canonical = canonicalize(ingredientName);
    if (canonical.isEmpty) return false;
    return AppConstants.alwaysAvailableIngredients.any(
      (basic) => canonicalize(basic) == canonical,
    );
  }

  /// Evaluasi daftar bahan resep terhadap bahan milik pengguna.
  static IngredientMatchSummary evaluate({
    required List<String> requiredIngredients,
    required Iterable<String> ownedIngredients,
  }) {
    final cleanedOwned = ownedIngredients
        .map(canonicalize)
        .where((name) => name.isNotEmpty)
        .toList();

    final matched = <String>[];
    final basics = <String>[];
    final missing = <String>[];

    for (final rawReq in requiredIngredients) {
      final req = rawReq.trim();
      if (req.isEmpty) continue;

      final ownedMatch = cleanedOwned.any(
        (owned) => isIngredientMatch(req, owned),
      );
      if (ownedMatch) {
        matched.add(req);
      } else if (isAlwaysAvailable(req)) {
        basics.add(req);
      } else {
        missing.add(req);
      }
    }

    return IngredientMatchSummary(
      totalRequired: matched.length + basics.length + missing.length,
      matchedIngredients: matched,
      pantryBasicIngredients: basics,
      missingIngredients: missing,
    );
  }

  /// Cari saran bahan autocomplete berdasarkan query pengguna.
  static List<String> suggest(
    String query, {
    Iterable<String> extraSuggestions = const [],
    int limit = 5,
  }) {
    final q = normalize(query);
    if (q.isEmpty) return const [];

    final pool = <String>{
      ...canonicalIngredientSuggestions,
      ...extraSuggestions.map(canonicalize).where((e) => e.isNotEmpty),
    }.toList()
      ..sort();

    final canonicalQ = canonicalize(q);
    final startsWithMatches = <String>[];
    final containsMatches = <String>[];

    for (final candidate in pool) {
      if (candidate == q && pool.length == 1) continue;
      if (candidate.startsWith(q) ||
          (canonicalQ.isNotEmpty && candidate.startsWith(canonicalQ))) {
        startsWithMatches.add(candidate);
      } else if (candidate.contains(q) ||
          (canonicalQ.isNotEmpty && candidate.contains(canonicalQ))) {
        containsMatches.add(candidate);
      }
    }

    final combined = [...startsWithMatches, ...containsMatches];
    return combined.take(limit).toList();
  }
}
