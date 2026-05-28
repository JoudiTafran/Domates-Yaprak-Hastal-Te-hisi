import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;
  AppLocalizations(this.locale);

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('tr'),
  ];

  bool get isTurkish => locale.languageCode == 'tr';

  String get appTitle => isTurkish ? 'Domates Yaprak Teşhisi' : 'Tomato Leaf Diagnosis';
  String get takePhoto => isTurkish ? 'Fotoğraf Çek' : 'Take Photo';
  String get uploadImage => isTurkish ? 'Resim Yükle' : 'Upload Image';
  String get homeWelcome => isTurkish ? 'Domates yaprağının fotoğrafını çekin veya galerinizden seçin' : 'Capture or select a tomato leaf image to detect diseases';
  String get howItWorks => isTurkish ? 'Nasıl Çalışır?' : 'How It Works';
  String get step1 => isTurkish ? 'Yaprak Fotoğrafla' : 'Capture Leaf';
  String get step1Desc => isTurkish ? 'Kamera veya galeriden resim seç' : 'Use camera or pick from gallery';
  String get step2 => isTurkish ? 'AI Analizi' : 'AI Analysis';
  String get step2Desc => isTurkish ? 'MobileNetV3 modeli hastalığı tespit eder' : 'MobileNetV3 model detects disease';
  String get step3 => isTurkish ? 'Sonuçları Görüntüle' : 'View Results';
  String get step3Desc => isTurkish ? 'Teşhis, Grad-CAM ve tedavi önerileri' : 'Diagnosis, Grad-CAM & treatment guide';
  String get recentScans => isTurkish ? 'Son Taramalar' : 'Recent Scans';
  String get noScansYet => isTurkish ? 'Henüz tarama yok' : 'No scans yet';
  String get language => isTurkish ? 'Dil' : 'Language';
  String get analyzing => isTurkish ? 'Analiz ediliyor...' : 'Analyzing...';
  String get analyzingDesc => isTurkish ? 'Model hastalığı tespit ediyor ve Grad-CAM hazırlanıyor' : 'Model is detecting disease and generating Grad-CAM';
  String get selectedImage => isTurkish ? 'Seçilen Görüntü' : 'Selected Image';
  String get analyzeButton => isTurkish ? 'Analiz Et' : 'Analyze';
  String get changeImage => isTurkish ? 'Resmi Değiştir' : 'Change Image';
  String get imageSelected => isTurkish ? 'Görüntü seçildi, analiz için hazır' : 'Image selected, ready to analyze';
  String get results => isTurkish ? 'Sonuçlar' : 'Results';
  String get diagnosis => isTurkish ? 'Teşhis' : 'Diagnosis';
  String get confidence => isTurkish ? 'Güven Skoru' : 'Confidence';
  String get visualFocus => isTurkish ? 'Görsel Odak' : 'Visual Focus';
  String get predictionOverview => isTurkish ? 'Tahmin Özeti' : 'Prediction Overview';
  String get topPredictions => isTurkish ? 'En Yüksek Tahminler' : 'Top Predictions';
  String get detectedClass => isTurkish ? 'Tespit Edilen Sınıf' : 'Detected Class';
  String get gradcamView => isTurkish ? 'Grad-CAM Görünümü' : 'Grad-CAM View';
  String get originalImage => isTurkish ? 'Orijinal Görüntü' : 'Original Image';
  String get gradcamOverlay => isTurkish ? 'Grad-CAM Bindirme' : 'Grad-CAM Overlay';
  String get gradcamHeatmap => isTurkish ? 'Grad-CAM Isı Haritası' : 'Grad-CAM Heatmap';
  String get explanation => isTurkish ? 'Açıklama' : 'Explanation';
  String get evidenceStrength => isTurkish ? 'Kanıt Gücü' : 'Evidence Strength';
  String get highlightedRegions => isTurkish ? 'Vurgulanan Bölgeler' : 'Highlighted Regions';
  String get treatmentRecommendation => isTurkish ? 'Tedavi Önerisi' : 'Treatment Recommendation';
  String get cause => isTurkish ? 'Neden' : 'Cause';
  String get summary => isTurkish ? 'Özet' : 'Summary';
  String get recommendedActions => isTurkish ? 'Önerilen Eylemler' : 'Recommended Actions';
  String get notes => isTurkish ? 'Notlar' : 'Notes';
  String get sources => isTurkish ? 'Kaynaklar' : 'Sources';
  String get newScan => isTurkish ? 'Yeni Tarama' : 'New Scan';
  String get saveResult => isTurkish ? 'Sonucu Kaydet' : 'Save Result';
  String get highConfidence => isTurkish ? 'Yüksek Güven' : 'High Confidence';
  String get moderateConfidence => isTurkish ? 'Orta Güven' : 'Moderate Confidence';
  String get lowConfidence => isTurkish ? 'Düşük Güven' : 'Low Confidence';
  String get focusPattern => isTurkish ? 'Odak Deseni' : 'Focus Pattern';
  String get aboutApp => isTurkish ? 'Uygulama Hakkında' : 'About App';
  String get modelInfo => isTurkish ? 'Model Bilgisi' : 'Model Info';
  String get accuracy => isTurkish ? 'Doğruluk' : 'Accuracy';
  String get classes => isTurkish ? 'Sınıflar' : 'Classes';
  String get backendUrl => isTurkish ? 'Sunucu URL' : 'Backend URL';
  String get saveSettings => isTurkish ? 'Ayarları Kaydet' : 'Save Settings';
  String get settings => isTurkish ? 'Ayarlar' : 'Settings';
  String get errorNoImage => isTurkish ? 'Lütfen önce bir resim seçin' : 'Please select an image first';
  String get errorConnection => isTurkish ? 'Sunucuya bağlanılamadı.' : 'Cannot connect to server.';
  String get retry => isTurkish ? 'Tekrar Dene' : 'Retry';
  String get region => isTurkish ? 'Bölge' : 'Region';
  String get appSubtitle => isTurkish ? 'Açıklanabilir Yapay Zeka ile Hastalık Tespiti' : 'AI-Powered Disease Detection with XAI';

  // Disease display names
  String diseaseDisplayName(String key) {
    final names = isTurkish ? _trDiseaseNames : _enDiseaseNames;
    return names[key] ?? key.replaceAll('Tomato_', '').replaceAll('_', ' ');
  }

  // Static disease description
  String diseaseStaticText(String classKey) {
    final map = isTurkish ? _trStaticText : _enStaticText;
    return map[classKey] ?? (isTurkish ? 'Hastalık tespit edildi.' : 'Disease detected.');
  }

  // Grad-CAM translations
  String translateStrength(String s) {
    if (!isTurkish) return s[0].toUpperCase() + s.substring(1);
    const m = {'strong':'Güçlü','moderate':'Orta','weak':'Zayıf'};
    return m[s.toLowerCase()] ?? s;
  }

  String translateSpread(String s) {
    if (!isTurkish) return s;
    final t = s.toLowerCase().trim();
    // All possible spread_label values from gradcam.py
    const m = {
      'a broad region':                   'geniş bir bölge',
      'multiple broad regions':           'birden fazla geniş bölge',
      'a moderately focused region':      'orta düzeyde odaklı bir bölge',
      'several moderate regions':         'birkaç orta düzey bölge',
      'a small localized region':         'küçük bir yerelleşmiş bölge',
      'a limited set of localized regions': 'sınırlı sayıda yerelleşmiş bölge',
      'very small isolated regions':      'çok küçük izole bölgeler',
      'very weak and diffuse evidence':   'çok zayıf ve yayılmış kanıt',
    };
    return m[t] ?? s;
  }

  String translateLocation(String s) {
    if (!isTurkish) return s;
    String t = s.trim().toLowerCase();
    // All possible location_label values from gradcam.py
    if (t.contains('upper-left'))   return 'yaprağın sol üst kısmı';
    if (t.contains('upper-right'))  return 'yaprağın sağ üst kısmı';
    if (t.contains('lower-left'))   return 'yaprağın sol alt kısmı';
    if (t.contains('lower-right'))  return 'yaprağın sağ alt kısmı';
    if (t.contains('upper-center')) return 'yaprağın üst ortası';
    if (t.contains('lower-center')) return 'yaprağın alt ortası';
    if (t.contains('upper part'))   return 'yaprağın üst kısmı';
    if (t.contains('lower part'))   return 'yaprağın alt kısmı';
    if (t.contains('central part')) return 'yaprağın merkezi';
    if (t.contains('left side'))    return 'yaprağın sol tarafı';
    if (t.contains('right side'))   return 'yaprağın sağ tarafı';
    if (t.contains('entire leaf'))  return 'yaprağın tamamı';
    if (t.contains('unclear'))      return 'belirsiz bölge';
    return s;
  }

  String translateFocus(String s) {
    if (!isTurkish) return s;
    // All possible focus_label values from gradcam.py
    const m = {
      'broad':                  'geniş',
      'widely distributed':     'geniş dağılımlı',
      'moderately concentrated':'orta düzeyde yoğunlaşmış',
      'multi-region':           'çok bölgeli',
      'localized':              'yerelleşmiş',
      'diffuse':                'yayılmış',
    };
    return m[s.toLowerCase().trim()] ?? s;
  }

  String translateDynamicText(String t) {
    if (!isTurkish) return t;
    return t
      // Main verb
      .replaceAll('Grad-CAM highlighted', 'Grad-CAM vurguladı')
      // Strength
      .replaceAll('strong attention', 'güçlü dikkat')
      .replaceAll('moderate attention', 'orta düzeyde dikkat')
      .replaceAll('weak attention', 'zayıf dikkat')
      // Spread — longer patterns first
      .replaceAll('over a limited set of localized regions', 'sınırlı sayıda yerelleşmiş bölge üzerinde')
      .replaceAll('over very small isolated regions', 'çok küçük izole bölgeler üzerinde')
      .replaceAll('over a very weak and diffuse evidence', 'çok zayıf ve yayılmış kanıt üzerinde')
      .replaceAll('over several moderate regions', 'birkaç orta düzey bölge üzerinde')
      .replaceAll('over a moderately focused region', 'orta düzeyde odaklı bir bölge üzerinde')
      .replaceAll('over a small localized region', 'küçük bir yerelleşmiş bölge üzerinde')
      .replaceAll('over multiple broad regions', 'birden fazla geniş bölge üzerinde')
      .replaceAll('over a broad region', 'geniş bir bölge üzerinde')
      // Spread with "in" or "across"
      .replaceAll('in multiple broad regions', 'birden fazla geniş bölgede')
      .replaceAll('in a broad region', 'geniş bir bölgede')
      .replaceAll('across multiple broad regions', 'birden fazla geniş bölge genelinde')
      .replaceAll('across a broad region', 'geniş bir bölge genelinde')
      // Location — longer/combined patterns first
      .replaceAll('mainly around the upper-left part of the leaf', 'ağırlıklı olarak yaprağın sol üst kısmında')
      .replaceAll('mainly around the upper-right part of the leaf', 'ağırlıklı olarak yaprağın sağ üst kısmında')
      .replaceAll('mainly around the lower-left part of the leaf', 'ağırlıklı olarak yaprağın sol alt kısmında')
      .replaceAll('mainly around the lower-right part of the leaf', 'ağırlıklı olarak yaprağın sağ alt kısmında')
      .replaceAll('mainly around the upper part of the leaf', 'ağırlıklı olarak yaprağın üst kısmında')
      .replaceAll('mainly around the lower part of the leaf', 'ağırlıklı olarak yaprağın alt kısmında')
      .replaceAll('mainly around the left side of the leaf', 'ağırlıklı olarak yaprağın sol tarafında')
      .replaceAll('mainly around the right side of the leaf', 'ağırlıklı olarak yaprağın sağ tarafında')
      .replaceAll('mainly around the central part of the leaf', 'ağırlıklı olarak yaprağın merkezinde')
      .replaceAll('mainly around the entire leaf', 'ağırlıklı olarak yaprağın tamamında')
      .replaceAll('mainly around the unclear region', 'ağırlıklı olarak belirsiz bir bölgede')
      .replaceAll('mainly around', 'ağırlıklı olarak')
      // Remaining location words
      .replaceAll('the upper-left part of the leaf', 'yaprağın sol üst kısmında')
      .replaceAll('the upper-right part of the leaf', 'yaprağın sağ üst kısmında')
      .replaceAll('the lower-left part of the leaf', 'yaprağın sol alt kısmında')
      .replaceAll('the lower-right part of the leaf', 'yaprağın sağ alt kısmında')
      .replaceAll('the upper part of the leaf', 'yaprağın üst kısmında')
      .replaceAll('the lower part of the leaf', 'yaprağın alt kısmında')
      .replaceAll('the left side of the leaf', 'yaprağın sol tarafında')
      .replaceAll('the right side of the leaf', 'yaprağın sağ tarafında')
      .replaceAll('the central part of the leaf', 'yaprağın merkezinde')
      .replaceAll('the entire leaf', 'yaprağın tamamında')
      .replaceAll('the unclear region', 'belirsiz bir bölgede')
      .replaceAll('upper part of the leaf', 'yaprağın üst kısmında')
      .replaceAll('lower part of the leaf', 'yaprağın alt kısmında')
      .replaceAll('left side of the leaf', 'yaprağın sol tarafında')
      .replaceAll('right side of the leaf', 'yaprağın sağ tarafında')
      .replaceAll('upper part of', 'üst kısmında')
      .replaceAll('lower part of', 'alt kısmında')
      .replaceAll('left side of', 'sol tarafında')
      .replaceAll('right side of', 'sağ tarafında')
      // Explanation map — numbers
      .replaceAll('The explanation map contained', 'Açıklama haritasında')
      .replaceAll('one main highlighted region', '1 ana vurgulanan bölge bulundu.')
      .replaceAll(' one ', ' 1 ')
      .replaceAll(' two ', ' 2 ')
      .replaceAll(' three ', ' 3 ')
      .replaceAll(' four ', ' 4 ')
      .replaceAll(' five ', ' 5 ')
      .replaceAll(' six ', ' 6 ')
      .replaceAll('highlighted regions.', 'vurgulanan bölge bulundu.')
      .replaceAll('highlighted region.', 'vurgulanan bölge bulundu.')
      // Weak/diffuse fallback text
      .replaceAll("Grad-CAM produced weak or diffuse evidence, so the model's visual focus was not sharply localized in this image.",
                  "Grad-CAM zayıf veya yayılmış kanıt üretti; model bu görüntüde net bir odak noktası belirleyemedi.")
      // Healthy-specific phrases
      .replaceAll('suggesting that the model relied on general leaf appearance rather than a clear lesion pattern.',
                  'model net bir lezyon deseni yerine genel yaprak görünümüne dayandığını göstermektedir.')
      .replaceAll('suggesting that the model relied on overall texture, color consistency, and healthy leaf structure.',
                  'model genel doku, renk tutarlılığı ve sağlıklı yaprak yapısına dayandığını göstermektedir.')
      // "in {spread}" pattern for healthy single region
      .replaceAll('attention in a broad region,', 'dikkat geniş bir bölgede,')
      .replaceAll('attention in a small localized region,', 'dikkat küçük bir yerelleşmiş bölgede,')
      .replaceAll('attention in a moderately focused region,', 'dikkat orta düzeyde odaklı bir bölgede,')
      .replaceAll('attention in a limited set of localized regions,', 'dikkat sınırlı sayıda yerelleşmiş bölgede,')
      .replaceAll('attention in several moderate regions,', 'dikkat birkaç orta düzey bölgede,')
      .replaceAll('attention in multiple broad regions,', 'dikkat birden fazla geniş bölgede,')
      // "across {spread}" pattern for healthy multiple regions
      .replaceAll('attention across a broad region,', 'dikkat geniş bir bölge genelinde,')
      .replaceAll('attention across multiple broad regions,', 'dikkat birden fazla geniş bölge genelinde,')
      .replaceAll('attention across several moderate regions,', 'dikkat birkaç orta düzey bölge genelinde,');
  }

  String translateCause(String s) {
    if (!isTurkish) return s;
    const m = {
      'A fungal disease caused by Septoria lycopersici.': 'Septoria lycopersici tarafından neden olunan mantar hastalığı.',
      'A fungal disease mainly caused by Alternaria species.': 'Ağırlıklı olarak Alternaria türleri tarafından neden olunan mantar hastalığı.',
      'A destructive oomycete disease caused by Phytophthora infestans.': 'Phytophthora infestans tarafından neden olunan yıkıcı bir oomikot hastalığı.',
      'Caused by the oomycete pathogen Phytophthora infestans.': 'Phytophthora infestans oomikot patojeni tarafından neden olunur.',
      'A bacterial disease caused by Xanthomonas species.': 'Xanthomonas türleri tarafından neden olunan bakteriyel hastalık.',
      'A bacterial disease caused by Xanthomonas campestris pv. vesicatoria.': 'Xanthomonas campestris pv. vesicatoria bakterisi tarafından neden olunan bakteriyel hastalık.',
      'A fungal disease favored by high humidity, especially in protected cultivation.': 'Özellikle örtü altı yetiştiriciliğinde yüksek nem koşullarında gelişen mantar hastalığı.',
      'A fungal disease caused by Passalora fulva (formerly Cladosporium fulvum).': 'Passalora fulva (eski adıyla Cladosporium fulvum) tarafından neden olunan mantar hastalığı.',
      'A fungal disease caused by Corynespora cassiicola.': 'Corynespora cassiicola tarafından neden olunan mantar hastalığı.',
      'No disease detected.': 'Hastalık tespit edilmedi.',
      'No disease detected. The plant appears healthy.': 'Hastalık tespit edilmedi. Bitki sağlıklı görünüyor.',
    };
    return m[s] ?? s;
  }

  String translateSummary(String s) {
    if (!isTurkish) return s;
    const m = {
      'This disease causes many small spots on leaves, often beginning on lower foliage and leading to defoliation.': 'Bu hastalık yapraklarda çok sayıda küçük lekeye neden olur; genellikle alt yapraklardan başlar ve yaprak dökülmesine yol açar.',
      'This disease usually appears as brown lesions with concentric ring-like patterns.': 'Bu hastalık genellikle halka şeklinde desenlerle kahverengi lezyonlar olarak görünür.',
      'It usually starts on older lower leaves and produces brown lesions with concentric rings.': 'Genellikle yaşlı alt yapraklardan başlar ve halka şeklinde kahverengi lezyonlar oluşturur.',
      'A rapidly spreading disease that causes water-soaked lesions which turn brown and can destroy entire plants.': 'Su emmiş görünümlü lezyonlara neden olan, bunların kahverengiye döndüğü ve tüm bitkileri tahrip edebilen hızla yayılan bir hastalık.',
      'This disease can spread rapidly and cause water-soaked leaf lesions, stem damage, and fruit rot.': 'Bu hastalık hızla yayılabilir; yapraklarda su emmiş lezyonlara, gövde hasarına ve meyve çürümesine neden olabilir.',
      'This disease causes yellow spots on upper leaf surfaces and olive-green to grayish mold on lower surfaces.': 'Bu hastalık yaprak üst yüzeylerinde sarı lekeler ve alt yüzeylerde zeytin yeşili ile griye dönen küfe neden olur.',
      'Leaf mold often develops under humid greenhouse or tunnel conditions and can lead to severe leaf damage.': 'Yaprak küfü genellikle nemli sera veya tünel koşullarında gelişir ve ciddi yaprak hasarına yol açabilir.',
      'This disease causes brown circular spots with a target-like appearance on tomato leaves.': 'Bu hastalık domates yapraklarında hedef benzeri görünümde kahverengi dairesel lekeler oluşturur.',
      'This disease is favored by high humidity and long periods of leaf wetness and can damage leaves, stems, and fruit.': 'Bu hastalık yüksek nem ve uzun süreli yaprak ıslaklığında gelişir; yapraklara, gövdeye ve meyveye zarar verebilir.',
      'This disease causes small dark leaf spots, yellowing, and can also damage fruit.': 'Bu hastalık yapraklarda küçük koyu lekeler ve sararma oluşturur; meyveye de zarar verebilir.',
      'The leaf appears healthy. Continue preventive care and regular monitoring.': 'Yaprak sağlıklı görünüyor. Önleyici bakım ve düzenli izlemeye devam edin.',
      'The plant appears healthy with no visible disease symptoms.': 'Bitki sağlıklı görünüyor, görünür hastalık belirtisi yok.',
    };
    return m[s] ?? s;
  }

  String translateAction(String s) {
    if (!isTurkish) return s;
    const m = {
      // Bacterial spot
      'Use disease-free seeds or transplants.': 'Hastalıksız tohum veya fide kullanın.',
      'Keep foliage as dry as possible and avoid overhead irrigation.': 'Yaprakları mümkün olduğunca kuru tutun ve havai sulamadan kaçının.',
      'Water at the base of the plant using drip irrigation or a soaker hose.': 'Damla sulama veya sızıntı hortumu kullanarak bitkinin tabanından sulayın.',
      'Improve airflow by proper spacing and staking or caging plants.': 'Uygun aralama ve destek/kafes kullanarak hava akışını iyileştirin.',
      'Remove infected leaves or severely infected plants.': 'Enfekte yaprakları veya ciddi şekilde enfekte bitkileri kaldırın.',
      'Sanitize tools and avoid handling plants when they are wet.': 'Aletleri dezenfekte edin ve bitkiler ıslakken onlara dokunmaktan kaçının.',
      'Rotate away from tomato and related crops.': 'Domates ve ilgili bitkilerden uzaklaşarak rotasyon yapın.',
      'Where disease pressure is recurrent, consider preventive copper-based products that are locally registered for tomato.': 'Hastalık baskısı tekrarlayan yerlerde domates için yerel onaylı önleyici bakır bazlı ürünleri değerlendirin.',
      // Early blight
      'Rotate away from tomato and related solanaceous crops for at least two years.': 'En az iki yıl boyunca domates ve ilgili solanaceae bitkilerinden uzaklaşarak rotasyon yapın.',
      'Remove volunteer tomato plants and manage susceptible weeds.': 'Gönüllü domates bitkilerini kaldırın ve hassas yabani otları yönetin.',
      'Maintain balanced fertility and avoid plant stress.': 'Dengeli beslemeyi koruyun ve bitki stresinden kaçının.',
      'Avoid prolonged leaf wetness and prefer drip irrigation.': 'Uzun süreli yaprak ıslaklığından kaçının ve damla sulamayı tercih edin.',
      'Use resistant varieties when available.': 'Mevcut olduğunda dirençli çeşitler kullanın.',
      'Where the disease is expected or recurrent, use preventive fungicides according to local recommendations.': 'Hastalığın beklenen veya tekrarlayan olduğu yerlerde yerel önerilere göre önleyici fungisit kullanın.',
      // Late blight
      'Plant resistant varieties when possible.': 'Mümkün olduğunda dirençli çeşitler ekin.',
      'Keep leaves dry and avoid overhead irrigation.': 'Yaprakları kuru tutun ve havai sulamadan kaçının.',
      'Use drip irrigation or soaker hoses and water early in the day.': 'Damla sulama veya sızıntı hortumu kullanın ve günün erken saatlerinde sulayın.',
      'Stake or cage plants and maintain spacing for better airflow.': 'Bitkileri destekleyin veya kafese alın ve daha iyi hava akışı için aralığı koruyun.',
      'Scout frequently and remove infected plants, fruit, volunteers, and weeds.': 'Sık sık kontrol edin; enfekte bitkiler, meyveler, gönüllüler ve yabani otları kaldırın.',
      'Remove or destroy infected crop debris.': 'Enfekte bitki artıklarını kaldırın veya imha edin.',
      'Use protective fungicides when recommended locally.': 'Yerel olarak önerildiğinde koruyucu fungisit kullanın.',
      // Leaf Mold
      'Reduce humidity around plants.': 'Bitkiler etrafındaki nemi azaltın.',
      'Use drip irrigation and avoid wetting foliage.': 'Damla sulama kullanın ve yaprakların ıslanmasından kaçının.',
      'Increase airflow by spacing, staking, pruning, and ventilation.': 'Aralama, destek, budama ve havalandırma yoluyla hava akışını artırın.',
      'Sanitize stakes, ties, trellises, walls, and benches when relevant.': 'Gerektiğinde destekleri, bağları, kafesleri, duvarları ve tezgâhları dezenfekte edin.',
      'Remove crop residue at the end of the season.': 'Sezon sonunda bitki artıklarını kaldırın.',
      'Use preventive fungicides before infection when local guidance recommends them.': 'Yerel rehberlik önerdiğinde enfeksiyondan önce önleyici fungisit kullanın.',
      // Septoria
      'Rotate away from tomato for two or more years.': 'İki veya daha fazla yıl boyunca domatesin dışında rotasyon yapın.',
      'Remove infected plant debris and infected plants when possible.': 'Mümkün olduğunda enfekte bitki artıklarını ve enfekte bitkileri kaldırın.',
      'Reduce the time that leaves stay wet.': 'Yaprakların ıslak kalma süresini azaltın.',
      'Stake plants and improve spacing for airflow.': 'Bitkileri destekleyin ve hava akışı için aralığı iyileştirin.',
      'Use mulch to reduce soil splash onto leaves.': 'Toprak sıçramasını azaltmak için malç kullanın.',
      'Avoid working among plants when foliage is wet.': 'Yapraklar ıslakken bitkiler arasında çalışmaktan kaçının.',
      'Where disease pressure is recurrent, consider preventive fungicides such as locally registered copper- or chlorothalonil-based products.': 'Hastalık baskısı tekrarlayan yerlerde bakır veya klorotalonil bazlı yerel onaylı önleyici fungisitleri düşünün.',
      // Target spot
      'Start with clean, healthy transplants.': 'Temiz ve sağlıklı fidelerle başlayın.',
      'Rotate with non-solanaceous crops.': 'Solanaceae dışı bitkilerle rotasyon yapın.',
      'Remove weeds, volunteers, and crop debris that may carry inoculum.': 'İnokülüm taşıyabilecek yabani otları, gönüllüleri ve bitki artıklarını kaldırın.',
      'Reduce humidity and leaf wetness as much as possible.': 'Nemi ve yaprak ıslaklığını mümkün olduğunca azaltın.',
      'Improve canopy airflow and avoid conditions that keep the inner canopy wet for long periods.': 'Taç hava akışını iyileştirin ve iç tacı uzun süre ıslak tutan koşullardan kaçının.',
      'Use timely fungicides when recommended locally.': 'Yerel olarak önerildiğinde zamanında fungisit kullanın.',
      // Healthy
      'Maintain steady soil moisture and avoid large swings between dry and wet conditions.': 'Düzenli toprak nemini koruyun ve kuru ile ıslak koşullar arasında büyük dalgalanmalardan kaçının.',
      'Keep foliage dry when watering.': 'Sulama sırasında yaprakları kuru tutun.',
      'Provide adequate spacing for airflow.': 'Hava akışı için yeterli aralık bırakın.',
      'Use staking, pruning, and mulching as needed.': 'Gerektiğinde destek, budama ve malçlama kullanın.',
      'Grow plants in full sun and well-drained soil.': 'Bitkileri tam güneşte ve iyi drene olan toprakta yetiştirin.',
      'Choose disease-resistant varieties when available.': 'Mevcut olduğunda hastalığa dirençli çeşitler seçin.',
      'Continue routine scouting for early symptoms.': 'Erken belirtiler için rutin kontrole devam edin.',
      // Old entries kept for backward compat
      'Apply copper-based bactericides or other locally registered products.': 'Bakır bazlı bakterisitler veya yerel onaylı diğer ürünleri uygulayın.',
      'Use certified disease-free seed.': 'Sertifikalı hastalıksız tohum kullanın.',
      'Avoid overhead irrigation; use drip irrigation where possible.': 'Yüksekten sulamadan kaçının; mümkün olduğunda damla sulama kullanın.',
      'Ensure good air circulation by proper spacing and pruning.': 'Uygun aralama ve budama ile iyi hava sirkülasyonu sağlayın.',
      'Remove and destroy infected leaves and plant material.': 'Enfekte yaprakları ve bitki materyalini kaldırıp imha edin.',
      'Apply fungicides containing chlorothalonil, mancozeb, or copper hydroxide.': 'Klorotalonil, mankozeb veya bakır hidroksit içeren fungisitler uygulayın.',
      'Destroy infected plant material; do not compost.': 'Enfekte bitki materyalini imha edin; kompost yapmayın.',
      'Consider systemic fungicides (e.g. metalaxyl-based) if disease spreads rapidly.': 'Hastalık hızla yayılıyorsa sistemik fungisitler (örn. metalaksil bazlı) düşünün.',
      'Continue regular monitoring and maintain plant health through good cultural practices.': 'Düzenli izlemeye devam edin ve iyi kültürel uygulamalarla bitki sağlığını koruyun.',
      'No treatment needed.': 'Tedavi gerekmez.',
    };
    return m[s] ?? s;
  }
  String translateNote(String s) {
    if (!isTurkish) return s;
    const m = {
      // Bacterial spot
      'Copper resistance has been reported in bacterial spot populations.': 'Bakteriyel leke popülasyonlarında bakıra direnç bildirilmiştir.',
      'Do not rely on chemical control alone.': 'Yalnızca kimyasal kontrole güvenmeyin.',
      'Always follow local pesticide labels and extension guidance.': 'Her zaman yerel pestisit etiketlerine ve tavsiye rehberlerine uyun.',
      // Early blight
      'Fungicides are generally preventive rather than curative.': 'Fungisitler genellikle tedavi edici değil, önleyici niteliktedir.',
      'Local extension guidance should be used for product choice and spray intervals.': 'Ürün seçimi ve ilaçlama aralıkları için yerel rehberlik kullanılmalıdır.',
      // Late blight
      'Once plants are infected, control options become limited.': 'Bitkiler enfekte olduğunda kontrol seçenekleri kısıtlanır.',
      'This disease can progress quickly under favorable conditions.': 'Bu hastalık uygun koşullarda hızla ilerleme gösterebilir.',
      // Leaf mold
      'This disease is especially important in greenhouses and high tunnels.': 'Bu hastalık özellikle seralarda ve yüksek tünellerde önem taşır.',
      'Fungicide programs should rotate modes of action to reduce resistance risk.': 'Fungisit programları direnç riskini azaltmak için etki mekanizmalarını değiştirmelidir.',
      // Septoria
      'Control is more effective when started early.': 'Erken başlandığında kontrol daha etkilidir.',
      'Preventive management is more reliable than trying to rescue heavily infected plants.': 'Önleyici yönetim, yoğun enfekte bitkileri kurtarmaya çalışmaktan daha güvenilirdir.',
      // Target spot
      'Target spot can be difficult to control when weather strongly favors disease development.': 'Hedef leke, hava koşulları hastalık gelişimini güçlü biçimde desteklediğinde kontrol edilmesi güç olabilir.',
      'Management should combine cultural practices and fungicides rather than relying on one measure alone.': 'Yönetim, tek bir önleme güvenmek yerine kültürel uygulamaları ve fungisitleri birleştirmelidir.',
      // Healthy
      'Healthy plants are more resilient to disease pressure.': 'Sağlıklı bitkiler hastalık baskısına karşı daha dirençlidir.',
      'Preventive care is more effective than late intervention.': 'Önleyici bakım, geç müdahaleden daha etkilidir.',
      // Old entries kept for backward compat
      'Warm, wet conditions favor disease development.': 'Sıcak ve ıslak koşullar hastalık gelişimini destekler.',
      'Copper sprays may help reduce bacterial populations.': 'Bakır spreyleri bakteri popülasyonlarını azaltmaya yardımcı olabilir.',
      'High humidity and moderate temperatures promote the disease.': 'Yüksek nem ve ılıman sıcaklıklar hastalığı teşvik eder.',
      'Early blight can also affect stems and fruit.': 'Erken yanıklık sapları ve meyveleri de etkileyebilir.',
      'Late blight can spread very rapidly under cool, wet conditions.': 'Geç yanıklık serin ve ıslak koşullarda çok hızlı yayılabilir.',
      'This pathogen is infamous for causing the Irish Potato Famine.': 'Bu patojen, İrlanda Patates Kıtlığına neden olmasıyla ünlüdür.',
      'The fungus thrives in humid greenhouse conditions.': 'Mantar nemli sera koşullarında gelişir.',
      'Improving air circulation significantly reduces disease severity.': 'Hava sirkülasyonunu iyileştirmek hastalık şiddetini önemli ölçüde azaltır.',
      'Regular scouting helps detect early signs of disease.': 'Düzenli gözlem hastalığın erken belirtilerini tespit etmeye yardımcı olur.',
    };
    return m[s] ?? s;
  }

  static const Map<String, String> _enDiseaseNames = {
    'Tomato_Bacterial_spot': 'Bacterial Spot',
    'Tomato_Early_blight': 'Early Blight',
    'Tomato_Late_blight': 'Late Blight',
    'Tomato_Leaf_Mold': 'Leaf Mold',
    'Tomato_Septoria_leaf_spot': 'Septoria Leaf Spot',
    'Tomato__Target_Spot': 'Target Spot',
    'Tomato_healthy': 'Healthy',
  };

  static const Map<String, String> _trDiseaseNames = {
    'Tomato_Bacterial_spot': 'Bakteriyel Leke',
    'Tomato_Early_blight': 'Erken Yanıklık',
    'Tomato_Late_blight': 'Geç Yanıklık',
    'Tomato_Leaf_Mold': 'Yaprak Küfü',
    'Tomato_Septoria_leaf_spot': 'Septoria Yaprak Lekesi',
    'Tomato__Target_Spot': 'Hedef Lekesi',
    'Tomato_healthy': 'Sağlıklı',
  };

  static const Map<String, String> _enStaticText = {
    'Tomato_Bacterial_spot': 'This disease is typically associated with small dark lesions and yellowing on the leaf.',
    'Tomato_Early_blight': 'This disease usually appears as brown lesions with concentric ring-like patterns.',
    'Tomato_Late_blight': 'This disease is often associated with dark, irregular, water-soaked damaged regions.',
    'Tomato_Leaf_Mold': 'This disease is commonly linked to yellowing and mold-related damaged leaf areas.',
    'Tomato_Septoria_leaf_spot': 'This disease usually causes many small circular spots across the leaf surface.',
    'Tomato__Target_Spot': 'This disease is often associated with circular to irregular spots that may expand under humid conditions.',
    'Tomato_healthy': 'A healthy leaf usually shows a uniform green appearance without clear disease lesions.',
  };

  static const Map<String, String> _trStaticText = {
    'Tomato_Bacterial_spot': 'Bu hastalık genellikle yaprakta küçük koyu lekeler ve sararma ile ilişkilidir.',
    'Tomato_Early_blight': 'Bu hastalık genellikle halka şeklinde desenlerle kahverengi lezyonlar olarak görünür.',
    'Tomato_Late_blight': 'Bu hastalık genellikle koyu, düzensiz, su emmiş hasarlı bölgelerle ilişkilidir.',
    'Tomato_Leaf_Mold': 'Bu hastalık genellikle sararma ve küf kaynaklı hasarlı yaprak alanlarıyla bağlantılıdır.',
    'Tomato_Septoria_leaf_spot': 'Bu hastalık genellikle yaprak yüzeyinde çok sayıda küçük dairesel lekeye neden olur.',
    'Tomato__Target_Spot': 'Bu hastalık genellikle nemli koşullarda genişleyebilen dairesel ila düzensiz lekelerle ilişkilidir.',
    'Tomato_healthy': 'Sağlıklı bir yaprak genellikle belirgin hastalık lezyonları olmaksızın düzgün yeşil bir görünüm sergiler.',
  };
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();
  @override
  bool isSupported(Locale locale) => ['en', 'tr'].contains(locale.languageCode);
  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);
  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
