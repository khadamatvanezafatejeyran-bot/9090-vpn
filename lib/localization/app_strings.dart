import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStrings {
  AppStrings._(this.code);

  static const String _storageKey = 'app_language';
  static final ValueNotifier<String> languageNotifier = ValueNotifier<String>('en');

  static Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    languageNotifier.value = normalizeCode(prefs.getString(_storageKey));
    if (prefs.getString(_storageKey) == null) {
      await prefs.setString(_storageKey, 'en');
    }
  }

  static Future<void> setLanguage(String? rawCode) async {
    final normalized = normalizeCode(rawCode);
    languageNotifier.value = normalized;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, normalized);
  }

  final String code;

  static const List<String> supportedCodes = <String>[
    'fa',
    'en',
    'ar',
    'tr',
    'az',
    'ur',
    'hi',
    'bn',
    'zh',
    'ja',
    'ko',
    'id',
    'ms',
    'th',
    'vi',
    'tl',
    'ru',
    'uk',
    'de',
    'fr',
    'es',
    'pt',
    'it',
    'nl',
    'pl',
    'sv',
    'no',
    'da',
    'fi',
    'el',
    'he',
    'fa-AF',
    'sw',
    'ro',
    'cs',
    'hu',
    'sr',
  ];

  static String normalizeCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'en';
    final trimmed = raw.trim();
    if (supportedCodes.contains(trimmed)) return trimmed;
    final lower = trimmed.toLowerCase();
    if (lower == 'fa-af' || lower == 'fa_af' || lower == 'prs') return 'fa-AF';
    final base = lower.split(RegExp('[-_]')).first;
    if (base == 'iw') return 'he';
    if (base == 'in') return 'id';
    if (base == 'fil') return 'tl';
    if (base == 'nb' || base == 'nn') return 'no';
    for (final item in supportedCodes) {
      if (item.toLowerCase() == base) return item;
    }
    return 'en';
  }

  factory AppStrings.of(String? code) => AppStrings._(normalizeCode(code));

  bool get isRtl => const <String>{'fa', 'fa-AF', 'ar', 'ur', 'he'}.contains(code);

  bool get usesPersianScript => code == 'fa' || code == 'fa-AF';

  TextDirection get textDirection => isRtl ? TextDirection.rtl : TextDirection.ltr;

  String get _langBucket {
    switch (code) {
      case 'fa':
      case 'fa-AF':
        return 'fa';
      case 'ar':
        return 'ar';
      case 'ur':
        return 'ur';
      case 'he':
        return 'he';
      case 'tr':
      case 'az':
        return 'tr';
      case 'ru':
      case 'uk':
      case 'sr':
        return 'ru';
      case 'es':
        return 'es';
      case 'fr':
        return 'fr';
      case 'de':
        return 'de';
      case 'pt':
        return 'pt';
      case 'it':
        return 'it';
      case 'zh':
        return 'zh';
      case 'ja':
        return 'ja';
      case 'ko':
        return 'ko';
      case 'hi':
        return 'hi';
      case 'bn':
        return 'bn';
      case 'id':
      case 'ms':
        return 'id';
      case 'th':
        return 'th';
      case 'vi':
        return 'vi';
      default:
        return 'en';
    }
  }

  String _pick({
    required String en,
    String? fa,
    String? ar,
    String? ur,
    String? he,
    String? tr,
    String? ru,
    String? es,
    String? fr,
    String? de,
    String? pt,
    String? it,
    String? zh,
    String? ja,
    String? ko,
    String? hi,
    String? bn,
    String? id,
    String? th,
    String? vi,
  }) {
    if (code == 'fa-AF') {
      return fa ?? en;
    }
    switch (_langBucket) {
      case 'fa':
        return fa ?? en;
      case 'ar':
        return ar ?? en;
      case 'ur':
        return ur ?? en;
      case 'he':
        return he ?? en;
      case 'tr':
        return tr ?? en;
      case 'ru':
        return ru ?? en;
      case 'es':
        return es ?? en;
      case 'fr':
        return fr ?? en;
      case 'de':
        return de ?? en;
      case 'pt':
        return pt ?? en;
      case 'it':
        return it ?? en;
      case 'zh':
        return zh ?? en;
      case 'ja':
        return ja ?? en;
      case 'ko':
        return ko ?? en;
      case 'hi':
        return hi ?? en;
      case 'bn':
        return bn ?? en;
      case 'id':
        return id ?? en;
      case 'th':
        return th ?? en;
      case 'vi':
        return vi ?? en;
      default:
        return en;
    }
  }

  String get language => _pick(
        en: 'Language',
        fa: 'زبان',
        ar: 'اللغة',
        ur: 'زبان',
        he: 'שפה',
        tr: 'Dil',
        ru: 'Язык',
        es: 'Idioma',
        fr: 'Langue',
        de: 'Sprache',
        pt: 'Idioma',
        it: 'Lingua',
        zh: '语言',
        ja: '言語',
        ko: '언어',
        hi: 'भाषा',
        bn: 'ভাষা',
        id: 'Bahasa',
        th: 'ภาษา',
        vi: 'Ngôn ngữ',
      );

  String get appName => '9090 VPN';

  String get tagline => _pick(
        en: 'PRIVATE  •  FAST  •  SECURE',
        fa: 'خصوصی  •  سریع  •  امن',
        ar: 'خاص  •  سريع  •  آمن',
        ur: 'نجی  •  تیز  •  محفوظ',
        he: 'פרטי  •  מהיר  •  מאובטח',
        tr: 'ÖZEL  •  HIZLI  •  GÜVENLİ',
        ru: 'ПРИВАТНО  •  БЫСТРО  •  БЕЗОПАСНО',
        es: 'PRIVADO  •  RÁPIDO  •  SEGURO',
        fr: 'PRIVÉ  •  RAPIDE  •  SÉCURISÉ',
        de: 'PRIVAT  •  SCHNELL  •  SICHER',
        pt: 'PRIVADO  •  RÁPIDO  •  SEGURO',
        it: 'PRIVATO  •  VELOCE  •  SICURO',
        zh: '私密  •  快速  •  安全',
        ja: 'プライベート  •  高速  •  安全',
        ko: '비공개  •  빠름  •  안전',
        hi: 'निजी  •  तेज़  •  सुरक्षित',
        bn: 'ব্যক্তিগত  •  দ্রুত  •  নিরাপদ',
        id: 'PRIVAT  •  CEPAT  •  AMAN',
        th: 'ส่วนตัว  •  เร็ว  •  ปลอดภัย',
        vi: 'RIÊNG TƯ  •  NHANH  •  AN TOÀN',
      );

  String get splashSubtitle => _pick(
        en: 'Smart, fast, and secure connection',
        fa: 'اتصال هوشمند، سریع و امن',
        ar: 'اتصال ذكي وسريع وآمن',
        ur: 'ذہین، تیز اور محفوظ کنکشن',
        he: 'חיבור חכם, מהיר ומאובטח',
        tr: 'Akıllı, hızlı ve güvenli bağlantı',
        ru: 'Умное, быстрое и безопасное подключение',
        es: 'Conexión inteligente, rápida y segura',
        fr: 'Connexion intelligente, rapide et sécurisée',
        de: 'Intelligente, schnelle und sichere Verbindung',
        pt: 'Conexão inteligente, rápida e segura',
        it: 'Connessione intelligente, veloce e sicura',
        zh: '智能、快速、安全的连接',
        ja: 'スマートで高速かつ安全な接続',
        ko: '스마트하고 빠르며 안전한 연결',
        hi: 'स्मार्ट, तेज़ और सुरक्षित कनेक्शन',
        bn: 'স্মার্ট, দ্রুত ও নিরাপদ সংযোগ',
        id: 'Koneksi cerdas, cepat, dan aman',
        th: 'การเชื่อมต่อที่ชาญฉลาด รวดเร็ว และปลอดภัย',
        vi: 'Kết nối thông minh, nhanh chóng và an toàn',
      );

  String get disconnected => _pick(
        en: 'Disconnected',
        fa: 'قطع',
        ar: 'غير متصل',
        ur: 'منقطع',
        he: 'מנותק',
        tr: 'Bağlı değil',
        ru: 'Отключено',
        es: 'Desconectado',
        fr: 'Déconnecté',
        de: 'Getrennt',
        pt: 'Desconectado',
        it: 'Disconnesso',
        zh: '已断开',
        ja: '未接続',
        ko: '연결 안 됨',
        hi: 'डिस्कनेक्टेड',
        bn: 'সংযোগ বিচ্ছিন্ন',
        id: 'Terputus',
        th: 'ไม่ได้เชื่อมต่อ',
        vi: 'Đã ngắt kết nối',
      );

  String get connecting => _pick(
        en: 'Connecting',
        fa: 'در حال اتصال',
        ar: 'جارٍ الاتصال',
        ur: 'منسلک ہو رہا ہے',
        he: 'מתחבר',
        tr: 'Bağlanıyor',
        ru: 'Подключение',
        es: 'Conectando',
        fr: 'Connexion',
        de: 'Verbinde',
        pt: 'Conectando',
        it: 'Connessione',
        zh: '正在连接',
        ja: '接続中',
        ko: '연결 중',
        hi: 'कनेक्ट हो रहा है',
        bn: 'সংযুক্ত হচ্ছে',
        id: 'Menghubungkan',
        th: 'กำลังเชื่อมต่อ',
        vi: 'Đang kết nối',
      );

  String get connected => _pick(
        en: 'Connected',
        fa: 'متصل',
        ar: 'متصل',
        ur: 'منسلک',
        he: 'מחובר',
        tr: 'Bağlandı',
        ru: 'Подключено',
        es: 'Conectado',
        fr: 'Connecté',
        de: 'Verbunden',
        pt: 'Conectado',
        it: 'Connesso',
        zh: '已连接',
        ja: '接続済み',
        ko: '연결됨',
        hi: 'कनेक्टेड',
        bn: 'সংযুক্ত',
        id: 'Terhubung',
        th: 'เชื่อมต่อแล้ว',
        vi: 'Đã kết nối',
      );

  String get disconnecting => _pick(
        en: 'Disconnecting',
        fa: 'در حال قطع',
        ar: 'جارٍ قطع الاتصال',
        ur: 'منقطع ہو رہا ہے',
        he: 'מתנתק',
        tr: 'Bağlantı kesiliyor',
        ru: 'Отключение',
        es: 'Desconectando',
        fr: 'Déconnexion',
        de: 'Trenne',
        pt: 'Desconectando',
        it: 'Disconnessione',
        zh: '正在断开',
        ja: '切断中',
        ko: '연결 해제 중',
        hi: 'डिस्कनेक्ट हो रहा है',
        bn: 'সংযোগ বিচ্ছিন্ন হচ্ছে',
        id: 'Memutuskan',
        th: 'กำลังตัดการเชื่อมต่อ',
        vi: 'Đang ngắt kết nối',
      );

  String get error => _pick(
        en: 'Error',
        fa: 'خطا',
        ar: 'خطأ',
        ur: 'خرابی',
        he: 'שגיאה',
        tr: 'Hata',
        ru: 'Ошибка',
        es: 'Error',
        fr: 'Erreur',
        de: 'Fehler',
        pt: 'Erro',
        it: 'Errore',
        zh: '错误',
        ja: 'エラー',
        ko: '오류',
        hi: 'त्रुटि',
        bn: 'ত্রুটি',
        id: 'Kesalahan',
        th: 'ข้อผิดพลาด',
        vi: 'Lỗi',
      );

  String get autoLocation => _pick(
        en: 'Auto Location',
        fa: 'موقعیت خودکار',
        ar: 'موقع تلقائي',
        ur: 'خودکار مقام',
        he: 'מיקום אוטומטי',
        tr: 'Otomatik Konum',
        ru: 'Автовыбор локации',
        es: 'Ubicación automática',
        fr: 'Position auto',
        de: 'Automatischer Standort',
        pt: 'Localização automática',
        it: 'Posizione automatica',
        zh: '自动位置',
        ja: '自動ロケーション',
        ko: '자동 위치',
        hi: 'ऑटो लोकेशन',
        bn: 'স্বয়ংক্রিয় অবস্থান',
        id: 'Lokasi Otomatis',
        th: 'ตำแหน่งอัตโนมัติ',
        vi: 'Vị trí tự động',
      );

  String get selectServer => _pick(
        en: 'Select server',
        fa: 'انتخاب سرور',
        ar: 'اختر الخادم',
        ur: 'سرور منتخب کریں',
        he: 'בחר שרת',
        tr: 'Sunucu seç',
        ru: 'Выбрать сервер',
        es: 'Seleccionar servidor',
        fr: 'Choisir un serveur',
        de: 'Server wählen',
        pt: 'Selecionar servidor',
        it: 'Seleziona server',
        zh: '选择服务器',
        ja: 'サーバーを選択',
        ko: '서버 선택',
        hi: 'सर्वर चुनें',
        bn: 'সার্ভার নির্বাচন করুন',
        id: 'Pilih server',
        th: 'เลือกเซิร์ฟเวอร์',
        vi: 'Chọn máy chủ',
      );

  String get favorite => _pick(
        en: 'Favorite',
        fa: 'علاقه‌مندی',
        ar: 'المفضلة',
        ur: 'پسندیدہ',
        he: 'מועדף',
        tr: 'Favori',
        ru: 'Избранное',
        es: 'Favorito',
        fr: 'Favori',
        de: 'Favorit',
        pt: 'Favorito',
        it: 'Preferito',
        zh: '收藏',
        ja: 'お気に入り',
        ko: '즐겨찾기',
        hi: 'पसंदीदा',
        bn: 'পছন্দের',
        id: 'Favorit',
        th: 'รายการโปรด',
        vi: 'Yêu thích',
      );

  String get adPlacement => _pick(
        en: '9090 ad placement',
        fa: 'جایگاه تبلیغات 9090',
        ar: 'مساحة إعلانات 9090',
        ur: '9090 اشتہاری جگہ',
        he: 'מקום פרסומת 9090',
        tr: '9090 reklam alanı',
        ru: 'Рекламный блок 9090',
        es: 'Espacio publicitario 9090',
        fr: 'Emplacement pub 9090',
        de: '9090 Werbeplatz',
        pt: 'Espaço de anúncio 9090',
        it: 'Spazio annunci 9090',
        zh: '9090 广告位',
        ja: '9090 広告枠',
        ko: '9090 광고 영역',
        hi: '9090 विज्ञापन स्थान',
        bn: '9090 বিজ্ঞাপনের স্থান',
        id: 'Slot iklan 9090',
        th: 'พื้นที่โฆษณา 9090',
        vi: 'Vị trí quảng cáo 9090',
      );

  String get download => _pick(
        en: 'Download',
        fa: 'دریافت',
        ar: 'تنزيل',
        ur: 'ڈاؤن لوڈ',
        he: 'הורדה',
        tr: 'İndirme',
        ru: 'Загрузка',
        es: 'Descarga',
        fr: 'Téléchargement',
        de: 'Download',
        pt: 'Download',
        it: 'Download',
        zh: '下载',
        ja: 'ダウンロード',
        ko: '다운로드',
        hi: 'डाउनलोड',
        bn: 'ডাউনলোড',
        id: 'Unduh',
        th: 'ดาวน์โหลด',
        vi: 'Tải xuống',
      );

  String get upload => _pick(
        en: 'Upload',
        fa: 'ارسال',
        ar: 'رفع',
        ur: 'اپ لوڈ',
        he: 'העלאה',
        tr: 'Yükleme',
        ru: 'Отдача',
        es: 'Subida',
        fr: 'Envoi',
        de: 'Upload',
        pt: 'Upload',
        it: 'Upload',
        zh: '上传',
        ja: 'アップロード',
        ko: '업로드',
        hi: 'अपलोड',
        bn: 'আপলোড',
        id: 'Unggah',
        th: 'อัปโหลด',
        vi: 'Tải lên',
      );

  String get ping => _pick(
        en: 'Ping',
        fa: 'پینگ',
        ar: 'البينغ',
        ur: 'پنگ',
        he: 'פינג',
        tr: 'Ping',
        ru: 'Пинг',
        es: 'Ping',
        fr: 'Ping',
        de: 'Ping',
        pt: 'Ping',
        it: 'Ping',
        zh: '延迟',
        ja: 'Ping',
        ko: '핑',
        hi: 'पिंग',
        bn: 'পিং',
        id: 'Ping',
        th: 'ปิง',
        vi: 'Ping',
      );

  String totalTransfer(String downloaded, String uploaded) => _pick(
        en: 'Downloaded: $downloaded  ·  Uploaded: $uploaded',
        fa: 'دریافت کل: $downloaded  ·  ارسال کل: $uploaded',
        ar: 'الإجمالي المُنزّل: $downloaded  ·  المرفوع: $uploaded',
        ur: 'ڈاؤن لوڈ: $downloaded  ·  اپ لوڈ: $uploaded',
        he: 'הורד: $downloaded  ·  הועלה: $uploaded',
        tr: 'İndirilen: $downloaded  ·  Yüklenen: $uploaded',
        ru: 'Скачано: $downloaded  ·  Отдано: $uploaded',
        es: 'Descargado: $downloaded  ·  Subido: $uploaded',
        fr: 'Téléchargé : $downloaded  ·  Envoyé : $uploaded',
        de: 'Heruntergeladen: $downloaded  ·  Hochgeladen: $uploaded',
        pt: 'Baixado: $downloaded  ·  Enviado: $uploaded',
        it: 'Scaricato: $downloaded  ·  Inviato: $uploaded',
        zh: '已下载：$downloaded  ·  已上传：$uploaded',
        ja: 'ダウンロード：$downloaded  ·  アップロード：$uploaded',
        ko: '다운로드: $downloaded  ·  업로드: $uploaded',
        hi: 'डाउनलोड: $downloaded  ·  अपलोड: $uploaded',
        bn: 'ডাউনলোড: $downloaded  ·  আপলোড: $uploaded',
        id: 'Diunduh: $downloaded  ·  Diunggah: $uploaded',
        th: 'ดาวน์โหลดแล้ว: $downloaded  ·  อัปโหลดแล้ว: $uploaded',
        vi: 'Đã tải: $downloaded  ·  Đã gửi: $uploaded',
      );

  String get settings => _pick(
        en: 'Settings',
        fa: 'تنظیمات',
        ar: 'الإعدادات',
        ur: 'ترتیبات',
        he: 'הגדרות',
        tr: 'Ayarlar',
        ru: 'Настройки',
        es: 'Ajustes',
        fr: 'Paramètres',
        de: 'Einstellungen',
        pt: 'Configurações',
        it: 'Impostazioni',
        zh: '设置',
        ja: '設定',
        ko: '설정',
        hi: 'सेटिंग्स',
        bn: 'সেটিংস',
        id: 'Pengaturan',
        th: 'การตั้งค่า',
        vi: 'Cài đặt',
      );

  String get refresh => ui('refresh');

  // Shared labels for screens that were previously hard-coded.
  // The 20 translation buckets match the existing _pick() catalog.
  String ui(String key) {
    const translations = <String, Map<String, String>>{
      'emergencyConnection': {'en':'Emergency connection','fa':'اتصال اضطراری','ar':'اتصال الطوارئ','ur':'ہنگامی کنکشن','he':'חיבור חירום','tr':'Acil bağlantı','ru':'Экстренное подключение','es':'Conexión de emergencia','fr':'Connexion d’urgence','de':'Notfallverbindung','pt':'Conexão de emergência','it':'Connessione di emergenza','zh':'紧急连接','ja':'緊急接続','ko':'긴급 연결','hi':'आपातकालीन कनेक्शन','bn':'জরুরি সংযোগ','id':'Koneksi darurat','th':'การเชื่อมต่อฉุกเฉิน','vi':'Kết nối khẩn cấp'},
      'emergencySubtitle': {'en':'Prepared for severe network disruptions','fa':'برای شرایط اختلال شدید شبکه','ar':'مُعدّ لظروف اضطراب الشبكة الشديد','ur':'شدید نیٹ ورک خلل کے لیے تیار','he':'מוכן למצבי שיבוש חמורים ברשת','tr':'Ciddi ağ kesintileri için hazırlandı','ru':'Подготовлено для серьёзных сбоев сети','es':'Preparado para interrupciones graves de red','fr':'Préparé pour les fortes perturbations du réseau','de':'Für schwere Netzwerkstörungen vorbereitet','pt':'Preparado para interrupções graves de rede','it':'Preparato per gravi interruzioni di rete','zh':'为严重网络中断预留','ja':'深刻なネットワーク障害に備えた項目','ko':'심각한 네트워크 장애에 대비한 항목','hi':'गंभीर नेटवर्क व्यवधानों के लिए तैयार','bn':'গুরুতর নেটওয়ার্ক বিঘ্নের জন্য প্রস্তুত','id':'Disiapkan untuk gangguan jaringan berat','th':'เตรียมไว้สำหรับปัญหาเครือข่ายรุนแรง','vi':'Chuẩn bị cho sự cố mạng nghiêm trọng'},
      'resilientProfiles': {'en':'Resilient connection profiles','fa':'پروفایل‌های اتصال تاب‌آور','ar':'ملفات تعريف الاتصال المرن','ur':'لچکدار کنکشن پروفائلز','he':'פרופילי חיבור עמידים','tr':'Dayanıklı bağlantı profilleri','ru':'Устойчивые профили подключения','es':'Perfiles de conexión resilientes','fr':'Profils de connexion résilients','de':'Robuste Verbindungsprofile','pt':'Perfis de conexão resilientes','it':'Profili di connessione resilienti','zh':'弹性连接配置','ja':'耐障害接続プロファイル','ko':'복원력 있는 연결 프로필','hi':'लचीले कनेक्शन प्रोफ़ाइल','bn':'স্থিতিস্থাপক সংযোগ প্রোফাইল','id':'Profil koneksi tangguh','th':'โปรไฟล์การเชื่อมต่อที่ยืดหยุ่น','vi':'Hồ sơ kết nối có khả năng chống gián đoạn'},
      'emergencyAuto': {'en':'Automatic route selection','fa':'انتخاب خودکار مسیر','ar':'اختيار المسار تلقائياً','ur':'خودکار راستے کا انتخاب','he':'בחירת נתיב אוטומטית','tr':'Otomatik rota seçimi','ru':'Автоматический выбор маршрута','es':'Selección automática de ruta','fr':'Sélection automatique de route','de':'Automatische Routenauswahl','pt':'Seleção automática de rota','it':'Selezione automatica del percorso','zh':'自动选择线路','ja':'経路の自動選択','ko':'자동 경로 선택','hi':'स्वचालित मार्ग चयन','bn':'স্বয়ংক্রিয় রুট নির্বাচন','id':'Pemilihan rute otomatis','th':'เลือกเส้นทางอัตโนมัติ','vi':'Tự động chọn tuyến'},
      'emergencyCountries': {'en':'Countries and available profiles','fa':'کشورها و پروفایل‌های موجود','ar':'الدول والملفات المتاحة','ur':'ممالک اور دستیاب پروفائلز','he':'מדינות ופרופילים זמינים','tr':'Ülkeler ve mevcut profiller','ru':'Страны и доступные профили','es':'Países y perfiles disponibles','fr':'Pays et profils disponibles','de':'Länder und verfügbare Profile','pt':'Países e perfis disponíveis','it':'Paesi e profili disponibili','zh':'国家与可用配置','ja':'国と利用可能なプロファイル','ko':'국가 및 사용 가능한 프로필','hi':'देश और उपलब्ध प्रोफ़ाइल','bn':'দেশ ও উপলভ্য প্রোফাইল','id':'Negara dan profil tersedia','th':'ประเทศและโปรไฟล์ที่มี','vi':'Quốc gia và hồ sơ khả dụng'},
      'emergencyChannels': {'en':'Alternative connection channels','fa':'کانال‌های ارتباطی جایگزین','ar':'قنوات اتصال بديلة','ur':'متبادل رابطے کے ذرائع','he':'ערוצי חיבור חלופיים','tr':'Alternatif bağlantı kanalları','ru':'Альтернативные каналы связи','es':'Canales de conexión alternativos','fr':'Canaux de connexion alternatifs','de':'Alternative Verbindungskanäle','pt':'Canais de conexão alternativos','it':'Canali di connessione alternativi','zh':'备用连接通道','ja':'代替接続チャネル','ko':'대체 연결 채널','hi':'वैकल्पिक कनेक्शन चैनल','bn':'বিকল্প সংযোগ চ্যানেল','id':'Saluran koneksi alternatif','th':'ช่องทางการเชื่อมต่อทางเลือก','vi':'Kênh kết nối thay thế'},
      'emergencyEmpty': {'en':'No profiles have been configured yet. This area is ready for the next implementation stage.','fa':'هنوز هیچ پروفایلی تعریف نشده است. این بخش برای مرحله بعدی توسعه آماده شده است.','ar':'لم تتم تهيئة أي ملفات تعريف بعد. هذه المساحة جاهزة لمرحلة التطوير التالية.','ur':'ابھی کوئی پروفائل ترتیب نہیں دیا گیا۔ یہ حصہ اگلے مرحلے کے لیے تیار ہے۔','he':'עדיין לא הוגדרו פרופילים. האזור מוכן לשלב הפיתוח הבא.','tr':'Henüz profil yapılandırılmadı. Bu alan sonraki geliştirme aşaması için hazır.','ru':'Профили пока не настроены. Раздел подготовлен к следующему этапу разработки.','es':'Aún no hay perfiles configurados. Esta sección está preparada para la siguiente etapa.','fr':'Aucun profil configuré pour le moment. Cette section est prête pour la prochaine étape.','de':'Es wurden noch keine Profile eingerichtet. Dieser Bereich ist für den nächsten Entwicklungsschritt vorbereitet.','pt':'Ainda não há perfis configurados. Esta área está pronta para a próxima etapa.','it':'Nessun profilo è ancora configurato. Questa sezione è pronta per la fase successiva.','zh':'尚未配置任何配置文件。此区域已为下一阶段做好准备。','ja':'プロファイルはまだ設定されていません。この領域は次の開発段階に向けて準備されています。','ko':'아직 구성된 프로필이 없습니다. 이 영역은 다음 개발 단계를 위해 준비되었습니다.','hi':'अभी तक कोई प्रोफ़ाइल कॉन्फ़िगर नहीं की गई है। यह भाग अगले विकास चरण के लिए तैयार है।','bn':'এখনও কোনো প্রোফাইল কনফিগার করা হয়নি। এই অংশটি পরবর্তী উন্নয়ন ধাপের জন্য প্রস্তুত।','id':'Belum ada profil yang dikonfigurasi. Bagian ini siap untuk tahap pengembangan berikutnya.','th':'ยังไม่มีการกำหนดค่าโปรไฟล์ ส่วนนี้เตรียมไว้สำหรับขั้นตอนการพัฒนาถัดไป','vi':'Chưa có hồ sơ nào được cấu hình. Khu vực này đã sẵn sàng cho giai đoạn phát triển tiếp theo.'},
      'refresh': {'en':'Refresh','fa':'بروزرسانی','ar':'تحديث','ur':'ریفریش','he':'רענון','tr':'Yenile','ru':'Обновить','es':'Actualizar','fr':'Actualiser','de':'Aktualisieren','pt':'Atualizar','it':'Aggiorna','zh':'刷新','ja':'更新','ko':'새로고침','hi':'रीफ़्रेश','bn':'রিফ্রেশ','id':'Segarkan','th':'รีเฟรช','vi':'Làm mới'},
      'account': {'en':'Account','fa':'حساب کاربری','ar':'الحساب','ur':'اکاؤنٹ','he':'חשבון','tr':'Hesap','ru':'Аккаунт','es':'Cuenta','fr':'Compte','de':'Konto','pt':'Conta','it':'Account','zh':'账户','ja':'アカウント','ko':'계정','hi':'खाता','bn':'অ্যাকাউন্ট','id':'Akun','th':'บัญชี','vi':'Tài khoản'},
      'subscription': {'en':'Subscription','fa':'اشتراک','ar':'الاشتراك','ur':'سبسکرپشن','he':'מנוי','tr':'Abonelik','ru':'Подписка','es':'Suscripción','fr':'Abonnement','de':'Abonnement','pt':'Assinatura','it':'Abbonamento','zh':'订阅','ja':'サブスクリプション','ko':'구독','hi':'सदस्यता','bn':'সাবস্ক্রিপশন','id':'Langganan','th':'การสมัครสมาชิก','vi':'Đăng ký'},
      'freeStatus': {'en':'Current plan: Free','fa':'وضعیت فعلی: رایگان','ar':'الخطة الحالية: مجانية','ur':'موجودہ پلان: مفت','he':'התוכנית הנוכחית: חינם','tr':'Mevcut plan: Ücretsiz','ru':'Текущий план: Бесплатный','es':'Plan actual: Gratis','fr':'Offre actuelle : Gratuite','de':'Aktueller Tarif: Kostenlos','pt':'Plano atual: Grátis','it':'Piano attuale: Gratuito','zh':'当前套餐：免费','ja':'現在のプラン：無料','ko':'현재 요금제: 무료','hi':'वर्तमान योजना: निःशुल्क','bn':'বর্তমান প্ল্যান: বিনামূল্যে','id':'Paket saat ini: Gratis','th':'แพ็กเกจปัจจุบัน: ฟรี','vi':'Gói hiện tại: Miễn phí'},
      'noPaidPlan': {'en':'Purchases and paid subscriptions are not available in this version.','fa':'در این نسخه خرید یا اشتراک پولی فعال نیست.','ar':'الشراء والاشتراكات المدفوعة غير متاحة في هذا الإصدار.','ur':'اس ورژن میں خریداری اور بامعاوضہ سبسکرپشن دستیاب نہیں۔','he':'רכישות ומינויים בתשלום אינם זמינים בגרסה זו.','tr':'Bu sürümde satın alma ve ücretli abonelikler kullanılamaz.','ru':'Покупки и платные подписки в этой версии недоступны.','es':'Las compras y suscripciones de pago no están disponibles en esta versión.','fr':'Les achats et abonnements payants ne sont pas disponibles dans cette version.','de':'Käufe und kostenpflichtige Abonnements sind in dieser Version nicht verfügbar.','pt':'Compras e assinaturas pagas não estão disponíveis nesta versão.','it':'Gli acquisti e gli abbonamenti a pagamento non sono disponibili in questa versione.','zh':'此版本暂不支持购买和付费订阅。','ja':'このバージョンでは購入と有料サブスクリプションは利用できません。','ko':'이 버전에서는 구매 및 유료 구독을 사용할 수 없습니다.','hi':'इस संस्करण में खरीदारी और सशुल्क सदस्यता उपलब्ध नहीं हैं।','bn':'এই সংস্করণে কেনাকাটা ও পেইড সাবস্ক্রিপশন উপলব্ধ নয়।','id':'Pembelian dan langganan berbayar tidak tersedia pada versi ini.','th':'เวอร์ชันนี้ยังไม่รองรับการซื้อและการสมัครสมาชิกแบบชำระเงิน','vi':'Phiên bản này chưa hỗ trợ mua hàng và đăng ký trả phí.'},
      'connectionPerformance': {'en':'Connection & performance','fa':'اتصال و عملکرد','ar':'الاتصال والأداء','ur':'کنکشن اور کارکردگی','he':'חיבור וביצועים','tr':'Bağlantı ve performans','ru':'Подключение и производительность','es':'Conexión y rendimiento','fr':'Connexion et performances','de':'Verbindung und Leistung','pt':'Conexão e desempenho','it':'Connessione e prestazioni','zh':'连接与性能','ja':'接続とパフォーマンス','ko':'연결 및 성능','hi':'कनेक्शन और प्रदर्शन','bn':'সংযোগ ও কর্মক্ষমতা','id':'Koneksi & kinerja','th':'การเชื่อมต่อและประสิทธิภาพ','vi':'Kết nối và hiệu suất'},
      'speedTest': {'en':'Speed test','fa':'تست سرعت','ar':'اختبار السرعة','ur':'اسپیڈ ٹیسٹ','he':'בדיקת מהירות','tr':'Hız testi','ru':'Тест скорости','es':'Prueba de velocidad','fr':'Test de vitesse','de':'Geschwindigkeitstest','pt':'Teste de velocidade','it':'Test di velocità','zh':'速度测试','ja':'速度テスト','ko':'속도 테스트','hi':'स्पीड टेस्ट','bn':'গতি পরীক্ষা','id':'Tes kecepatan','th':'ทดสอบความเร็ว','vi':'Kiểm tra tốc độ'},
      'latencySpeed': {'en':'Measure internet latency and speed','fa':'اندازه‌گیری تأخیر و سرعت اینترنت','ar':'قياس زمن الاستجابة وسرعة الإنترنت','ur':'انٹرنیٹ کی تاخیر اور رفتار ناپیں','he':'מדידת השהיה ומהירות אינטרנט','tr':'İnternet gecikmesini ve hızını ölçün','ru':'Измерение задержки и скорости интернета','es':'Mide la latencia y velocidad de Internet','fr':'Mesurer la latence et le débit Internet','de':'Internet-Latenz und Geschwindigkeit messen','pt':'Medir latência e velocidade da Internet','it':'Misura latenza e velocità Internet','zh':'测量网络延迟和速度','ja':'インターネットの遅延と速度を測定','ko':'인터넷 지연 시간 및 속도 측정','hi':'इंटरनेट विलंबता और गति मापें','bn':'ইন্টারনেট লেটেন্সি ও গতি মাপুন','id':'Ukur latensi dan kecepatan internet','th':'วัดค่าหน่วงและความเร็วอินเทอร์เน็ต','vi':'Đo độ trễ và tốc độ Internet'},
      'appTunneling': {'en':'App tunneling','fa':'تونل‌کردن برنامه‌ها','ar':'توجيه التطبيقات عبر النفق','ur':'ایپ ٹنلنگ','he':'ניתוב אפליקציות','tr':'Uygulama tünelleme','ru':'Туннелирование приложений','es':'Túnel de aplicaciones','fr':'Tunnel des applications','de':'App-Tunneling','pt':'Tunelamento de aplicativos','it':'Tunneling delle app','zh':'应用分流','ja':'アプリのトンネリング','ko':'앱 터널링','hi':'ऐप टनलिंग','bn':'অ্যাপ টানেলিং','id':'Tunneling aplikasi','th':'การทำอุโมงค์แอป','vi':'Định tuyến ứng dụng'},
      'appTunnelingSubtitle': {'en':'Choose which apps use the VPN','fa':'انتخاب برنامه‌هایی که از VPN استفاده می‌کنند','ar':'اختر التطبيقات التي تستخدم VPN','ur':'منتخب کریں کون سی ایپس VPN استعمال کریں','he':'בחר אילו אפליקציות ישתמשו ב‑VPN','tr':'VPN kullanacak uygulamaları seçin','ru':'Выберите приложения для использования VPN','es':'Elige qué aplicaciones usan la VPN','fr':'Choisissez les applications utilisant le VPN','de':'Wählen Sie Apps aus, die das VPN nutzen','pt':'Escolha quais apps usam a VPN','it':'Scegli quali app usano la VPN','zh':'选择使用 VPN 的应用','ja':'VPNを使用するアプリを選択','ko':'VPN을 사용할 앱 선택','hi':'VPN उपयोग करने वाले ऐप चुनें','bn':'VPN ব্যবহার করবে এমন অ্যাপ বাছুন','id':'Pilih aplikasi yang menggunakan VPN','th':'เลือกแอปที่ใช้ VPN','vi':'Chọn ứng dụng sử dụng VPN'},
      'customization': {'en':'Personalization','fa':'شخصی‌سازی','ar':'التخصيص','ur':'ذاتی نوعیت','he':'התאמה אישית','tr':'Kişiselleştirme','ru':'Персонализация','es':'Personalización','fr':'Personnalisation','de':'Personalisierung','pt':'Personalização','it':'Personalizzazione','zh':'个性化','ja':'カスタマイズ','ko':'개인 설정','hi':'वैयक्तिकरण','bn':'ব্যক্তিগতকরণ','id':'Personalisasi','th':'การปรับแต่ง','vi':'Cá nhân hóa'},
      'darkTheme': {'en':'Dark theme','fa':'تم تاریک','ar':'المظهر الداكن','ur':'ڈارک تھیم','he':'ערכת נושא כהה','tr':'Koyu tema','ru':'Тёмная тема','es':'Tema oscuro','fr':'Thème sombre','de':'Dunkles Design','pt':'Tema escuro','it':'Tema scuro','zh':'深色主题','ja':'ダークテーマ','ko':'다크 테마','hi':'डार्क थीम','bn':'ডার্ক থিম','id':'Tema gelap','th':'ธีมมืด','vi':'Giao diện tối'},
      'darkEnabled': {'en':'Dark mode is enabled','fa':'حالت تاریک فعال است','ar':'الوضع الداكن مفعّل','ur':'ڈارک موڈ فعال ہے','he':'מצב כהה מופעל','tr':'Koyu mod etkin','ru':'Тёмный режим включён','es':'El modo oscuro está activado','fr':'Le mode sombre est activé','de':'Dunkelmodus ist aktiviert','pt':'O modo escuro está ativado','it':'La modalità scura è attiva','zh':'深色模式已启用','ja':'ダークモードが有効です','ko':'다크 모드가 활성화됨','hi':'डार्क मोड चालू है','bn':'ডার্ক মোড চালু আছে','id':'Mode gelap aktif','th':'เปิดโหมดมืดแล้ว','vi':'Đã bật chế độ tối'},
      'lightEnabled': {'en':'Light mode is enabled','fa':'حالت روشن فعال است','ar':'الوضع الفاتح مفعّل','ur':'لائٹ موڈ فعال ہے','he':'מצב בהיר מופעל','tr':'Açık mod etkin','ru':'Светлый режим включён','es':'El modo claro está activado','fr':'Le mode clair est activé','de':'Hellmodus ist aktiviert','pt':'O modo claro está ativado','it':'La modalità chiara è attiva','zh':'浅色模式已启用','ja':'ライトモードが有効です','ko':'라이트 모드가 활성화됨','hi':'लाइट मोड चालू है','bn':'লাইট মোড চালু আছে','id':'Mode terang aktif','th':'เปิดโหมดสว่างแล้ว','vi':'Đã bật chế độ sáng'},
      'helpInfo': {'en':'Help & information','fa':'راهنما و اطلاعات','ar':'المساعدة والمعلومات','ur':'مدد اور معلومات','he':'עזרה ומידע','tr':'Yardım ve bilgi','ru':'Помощь и информация','es':'Ayuda e información','fr':'Aide et informations','de':'Hilfe und Informationen','pt':'Ajuda e informações','it':'Aiuto e informazioni','zh':'帮助与信息','ja':'ヘルプと情報','ko':'도움말 및 정보','hi':'सहायता और जानकारी','bn':'সহায়তা ও তথ্য','id':'Bantuan & informasi','th':'ความช่วยเหลือและข้อมูล','vi':'Trợ giúp và thông tin'},
      'contact': {'en':'Contact us','fa':'تماس با ما','ar':'اتصل بنا','ur':'ہم سے رابطہ کریں','he':'יצירת קשר','tr':'Bize ulaşın','ru':'Связаться с нами','es':'Contáctanos','fr':'Nous contacter','de':'Kontakt','pt':'Fale conosco','it':'Contattaci','zh':'联系我们','ja':'お問い合わせ','ko':'문의하기','hi':'संपर्क करें','bn':'যোগাযোগ করুন','id':'Hubungi kami','th':'ติดต่อเรา','vi':'Liên hệ'},
      'privacy': {'en':'Privacy policy','fa':'سیاست حریم خصوصی','ar':'سياسة الخصوصية','ur':'رازداری کی پالیسی','he':'מדיניות פרטיות','tr':'Gizlilik politikası','ru':'Политика конфиденциальности','es':'Política de privacidad','fr':'Politique de confidentialité','de':'Datenschutzerklärung','pt':'Política de privacidade','it':'Informativa sulla privacy','zh':'隐私政策','ja':'プライバシーポリシー','ko':'개인정보 처리방침','hi':'गोपनीयता नीति','bn':'গোপনীয়তা নীতি','id':'Kebijakan privasi','th':'นโยบายความเป็นส่วนตัว','vi':'Chính sách quyền riêng tư'},
      'privacySubtitle': {'en':'Information about app data and usage','fa':'اطلاعات و نحوه استفاده برنامه','ar':'معلومات حول بيانات التطبيق واستخدامه','ur':'ایپ کے ڈیٹا اور استعمال کی معلومات','he':'מידע על נתוני האפליקציה והשימוש','tr':'Uygulama verileri ve kullanımı hakkında bilgi','ru':'Информация о данных и использовании приложения','es':'Información sobre los datos y el uso de la app','fr':'Informations sur les données et l’utilisation de l’app','de':'Informationen zu App-Daten und Nutzung','pt':'Informações sobre dados e uso do app','it':'Informazioni sui dati e sull’uso dell’app','zh':'应用数据和使用信息','ja':'アプリのデータと使用方法に関する情報','ko':'앱 데이터 및 사용 정보','hi':'ऐप डेटा और उपयोग की जानकारी','bn':'অ্যাপের ডেটা ও ব্যবহার সম্পর্কিত তথ্য','id':'Informasi data dan penggunaan aplikasi','th':'ข้อมูลเกี่ยวกับข้อมูลและการใช้งานแอป','vi':'Thông tin về dữ liệu và cách sử dụng ứng dụng'},
      'about': {'en':'About us','fa':'درباره ما','ar':'معلومات عنا','ur':'ہمارے بارے میں','he':'אודות','tr':'Hakkımızda','ru':'О нас','es':'Acerca de','fr':'À propos','de':'Über uns','pt':'Sobre nós','it':'Chi siamo','zh':'关于我们','ja':'アプリについて','ko':'정보','hi':'हमारे बारे में','bn':'আমাদের সম্পর্কে','id':'Tentang kami','th':'เกี่ยวกับเรา','vi':'Giới thiệu'},
      'aboutSubtitle': {'en':'About the 9090 VPN app','fa':'درباره برنامه 9090 VPN','ar':'حول تطبيق 9090 VPN','ur':'9090 VPN ایپ کے بارے میں','he':'על אפליקציית 9090 VPN','tr':'9090 VPN uygulaması hakkında','ru':'О приложении 9090 VPN','es':'Acerca de 9090 VPN','fr':'À propos de 9090 VPN','de':'Über die 9090 VPN-App','pt':'Sobre o app 9090 VPN','it':'Informazioni su 9090 VPN','zh':'关于 9090 VPN 应用','ja':'9090 VPNアプリについて','ko':'9090 VPN 앱 정보','hi':'9090 VPN ऐप के बारे में','bn':'9090 VPN অ্যাপ সম্পর্কে','id':'Tentang aplikasi 9090 VPN','th':'เกี่ยวกับแอป 9090 VPN','vi':'Giới thiệu ứng dụng 9090 VPN'},
      'version': {'en':'Version','fa':'نسخه','ar':'الإصدار','ur':'ورژن','he':'גרסה','tr':'Sürüm','ru':'Версия','es':'Versión','fr':'Version','de':'Version','pt':'Versão','it':'Versione','zh':'版本','ja':'バージョン','ko':'버전','hi':'संस्करण','bn':'সংস্করণ','id':'Versi','th':'เวอร์ชัน','vi':'Phiên bản'},
      'close': {'en':'Close','fa':'بستن','ar':'إغلاق','ur':'بند کریں','he':'סגור','tr':'Kapat','ru':'Закрыть','es':'Cerrar','fr':'Fermer','de':'Schließen','pt':'Fechar','it':'Chiudi','zh':'关闭','ja':'閉じる','ko':'닫기','hi':'बंद करें','bn':'বন্ধ করুন','id':'Tutup','th':'ปิด','vi':'Đóng'},
      'copyEmail': {'en':'Copy email','fa':'کپی ایمیل','ar':'نسخ البريد الإلكتروني','ur':'ای میل کاپی کریں','he':'העתק דוא״ל','tr':'E-postayı kopyala','ru':'Скопировать email','es':'Copiar correo','fr':'Copier l’e-mail','de':'E-Mail kopieren','pt':'Copiar e-mail','it':'Copia email','zh':'复制邮箱','ja':'メールをコピー','ko':'이메일 복사','hi':'ईमेल कॉपी करें','bn':'ইমেইল কপি করুন','id':'Salin email','th':'คัดลอกอีเมล','vi':'Sao chép email'},
      'appsLoadError': {'en':'Could not load apps: ','fa':'بارگذاری برنامه‌ها انجام نشد: ','ar':'تعذر تحميل التطبيقات: ','ur':'ایپس لوڈ نہیں ہو سکیں: ','he':'לא ניתן לטעון אפליקציות: ','tr':'Uygulamalar yüklenemedi: ','ru':'Не удалось загрузить приложения: ','es':'No se pudieron cargar las apps: ','fr':'Impossible de charger les applications : ','de':'Apps konnten nicht geladen werden: ','pt':'Não foi possível carregar os apps: ','it':'Impossibile caricare le app: ','zh':'无法加载应用：','ja':'アプリを読み込めませんでした：','ko':'앱을 불러올 수 없습니다: ','hi':'ऐप लोड नहीं हो सके: ','bn':'অ্যাপ লোড করা যায়নি: ','id':'Tidak dapat memuat aplikasi: ','th':'โหลดแอปไม่ได้: ','vi':'Không thể tải ứng dụng: '},
      'tapDisconnect': {'en':'Tap to disconnect','fa':'برای قطع اتصال لمس کنید','ar':'اضغط لقطع الاتصال','ur':'منقطع کرنے کے لیے ٹیپ کریں','he':'הקש לניתוק','tr':'Bağlantıyı kesmek için dokunun','ru':'Нажмите, чтобы отключить','es':'Toca para desconectar','fr':'Touchez pour déconnecter','de':'Zum Trennen tippen','pt':'Toque para desconectar','it':'Tocca per disconnettere','zh':'点击断开连接','ja':'タップして切断','ko':'탭하여 연결 해제','hi':'डिस्कनेक्ट करने के लिए टैप करें','bn':'বিচ্ছিন্ন করতে ট্যাপ করুন','id':'Ketuk untuk memutuskan','th':'แตะเพื่อยกเลิกการเชื่อมต่อ','vi':'Nhấn để ngắt kết nối'},
      'tapConnect': {'en':'Tap to connect','fa':'برای اتصال لمس کنید','ar':'اضغط للاتصال','ur':'منسلک ہونے کے لیے ٹیپ کریں','he':'הקש לחיבור','tr':'Bağlanmak için dokunun','ru':'Нажмите для подключения','es':'Toca para conectar','fr':'Touchez pour connecter','de':'Zum Verbinden tippen','pt':'Toque para conectar','it':'Tocca per connettere','zh':'点击连接','ja':'タップして接続','ko':'탭하여 연결','hi':'कनेक्ट करने के लिए टैप करें','bn':'সংযোগ করতে ট্যাপ করুন','id':'Ketuk untuk terhubung','th':'แตะเพื่อเชื่อมต่อ','vi':'Nhấn để kết nối'},
      'engineActive': {'en':'ENGINE ACTIVE','fa':'موتور فعال است','ar':'المحرك نشط','ur':'انجن فعال ہے','he':'המנוע פעיל','tr':'MOTOR ETKİN','ru':'ДВИЖОК АКТИВЕН','es':'MOTOR ACTIVO','fr':'MOTEUR ACTIF','de':'MOTOR AKTIV','pt':'MOTOR ATIVO','it':'MOTORE ATTIVO','zh':'引擎已启用','ja':'エンジン稼働中','ko':'엔진 활성화','hi':'इंजन सक्रिय','bn':'ইঞ্জিন সক্রিয়','id':'MESIN AKTIF','th':'เครื่องยนต์ทำงาน','vi':'ĐỘNG CƠ ĐANG HOẠT ĐỘNG'},
      'emptyServers': {'en':'The server list is empty.','fa':'فهرست سرورها خالی است.','ar':'قائمة الخوادم فارغة.','ur':'سروروں کی فہرست خالی ہے۔','he':'רשימת השרתים ריקה.','tr':'Sunucu listesi boş.','ru':'Список серверов пуст.','es':'La lista de servidores está vacía.','fr':'La liste des serveurs est vide.','de':'Die Serverliste ist leer.','pt':'A lista de servidores está vazia.','it':'L’elenco dei server è vuoto.','zh':'服务器列表为空。','ja':'サーバーリストは空です。','ko':'서버 목록이 비어 있습니다.','hi':'सर्वर सूची खाली है।','bn':'সার্ভার তালিকা খালি।','id':'Daftar server kosong.','th':'รายการเซิร์ฟเวอร์ว่างเปล่า','vi':'Danh sách máy chủ trống.'},
      'retry': {'en':'Try again','fa':'تلاش دوباره','ar':'حاول مرة أخرى','ur':'دوبارہ کوشش کریں','he':'נסה שוב','tr':'Tekrar dene','ru':'Повторить','es':'Intentar de nuevo','fr':'Réessayer','de':'Erneut versuchen','pt':'Tentar novamente','it':'Riprova','zh':'重试','ja':'再試行','ko':'다시 시도','hi':'पुनः प्रयास करें','bn':'আবার চেষ্টা করুন','id':'Coba lagi','th':'ลองอีกครั้ง','vi':'Thử lại'},
      'selectServerFirst': {'en':'Please select a server first.','fa':'ابتدا یک سرور انتخاب کنید.','ar':'يرجى اختيار خادم أولاً.','ur':'پہلے سرور منتخب کریں۔','he':'בחר שרת תחילה.','tr':'Önce bir sunucu seçin.','ru':'Сначала выберите сервер.','es':'Selecciona primero un servidor.','fr':'Veuillez d’abord choisir un serveur.','de':'Bitte wählen Sie zuerst einen Server.','pt':'Selecione um servidor primeiro.','it':'Seleziona prima un server.','zh':'请先选择服务器。','ja':'先にサーバーを選択してください。','ko':'먼저 서버를 선택하세요.','hi':'कृपया पहले सर्वर चुनें।','bn':'প্রথমে একটি সার্ভার নির্বাচন করুন।','id':'Pilih server terlebih dahulu.','th':'โปรดเลือกเซิร์ฟเวอร์ก่อน','vi':'Vui lòng chọn máy chủ trước.'},
      'vpnEngineActive': {'en':'VPN engine activated.','fa':'موتور VPN فعال شد.','ar':'تم تفعيل محرك VPN.','ur':'VPN انجن فعال ہو گیا۔','he':'מנוע ה‑VPN הופעל.','tr':'VPN motoru etkinleştirildi.','ru':'Движок VPN активирован.','es':'Motor VPN activado.','fr':'Moteur VPN activé.','de':'VPN-Engine aktiviert.','pt':'Motor VPN ativado.','it':'Motore VPN attivato.','zh':'VPN 引擎已启动。','ja':'VPNエンジンが有効になりました。','ko':'VPN 엔진이 활성화되었습니다.','hi':'VPN इंजन सक्रिय किया गया।','bn':'VPN ইঞ্জিন সক্রিয় হয়েছে।','id':'Mesin VPN diaktifkan.','th':'เปิดใช้งาน VPN engine แล้ว','vi':'Đã kích hoạt động cơ VPN.'},
      'noServerInPanel': {'en':'No server is currently enabled in the admin panel.','fa':'فعلاً سروری در پنل فعال نشده است.','ar':'لا يوجد خادم مفعّل حالياً في لوحة الإدارة.','ur':'ایڈمن پینل میں فی الحال کوئی سرور فعال نہیں۔','he':'אין כרגע שרת פעיל בלוח הניהול.','tr':'Yönetim panelinde şu anda etkin sunucu yok.','ru':'В панели администратора сейчас нет активных серверов.','es':'No hay servidores activos en el panel de administración.','fr':'Aucun serveur n’est actuellement activé dans le panneau admin.','de':'Im Admin-Panel ist derzeit kein Server aktiviert.','pt':'Nenhum servidor está ativo no painel administrativo.','it':'Nessun server è attivo nel pannello admin.','zh':'管理面板中目前没有启用的服务器。','ja':'管理パネルで有効なサーバーがありません。','ko':'관리 패널에 활성화된 서버가 없습니다.','hi':'एडमिन पैनल में अभी कोई सर्वर सक्रिय नहीं है।','bn':'অ্যাডমিন প্যানেলে বর্তমানে কোনো সার্ভার সক্রিয় নেই।','id':'Belum ada server aktif di panel admin.','th':'ยังไม่มีเซิร์ฟเวอร์ที่เปิดใช้งานในแผงผู้ดูแล','vi':'Hiện chưa có máy chủ nào được bật trong bảng quản trị.'},
      'configFetched': {'en':'Server configuration is fetched from the panel when connecting and is not stored in the app. Connection continues if an ad is unavailable.','fa':'کانفیگ سرور هنگام اتصال از پنل دریافت می‌شود و در اپ ذخیره نمی‌شود. در صورت آماده‌نبودن تبلیغ، اتصال ادامه می‌یابد.','ar':'يتم جلب إعداد الخادم من اللوحة عند الاتصال ولا يُحفظ في التطبيق. يستمر الاتصال إذا لم يتوفر إعلان.','ur':'کنکشن کے وقت سرور کنفیگ پینل سے لی جاتی ہے اور ایپ میں محفوظ نہیں ہوتی۔ اشتہار دستیاب نہ ہو تو کنکشن جاری رہتا ہے۔','he':'תצורת השרת מתקבלת מהלוח בעת החיבור ואינה נשמרת באפליקציה. החיבור ימשיך גם אם מודעה אינה זמינה.','tr':'Sunucu yapılandırması bağlanırken panelden alınır ve uygulamada saklanmaz. Reklam yoksa bağlantı devam eder.','ru':'Конфигурация сервера загружается из панели при подключении и не хранится в приложении. Подключение продолжится, даже если реклама недоступна.','es':'La configuración del servidor se obtiene del panel al conectar y no se guarda en la app. La conexión continúa si no hay anuncios.','fr':'La configuration du serveur est récupérée depuis le panneau à la connexion et n’est pas stockée dans l’application. La connexion continue si aucune publicité n’est disponible.','de':'Die Serverkonfiguration wird beim Verbinden aus dem Panel geladen und nicht in der App gespeichert. Die Verbindung wird auch ohne Anzeige fortgesetzt.','pt':'A configuração do servidor é obtida no painel ao conectar e não fica armazenada no app. A conexão continua se um anúncio não estiver disponível.','it':'La configurazione del server viene recuperata dal pannello al momento della connessione e non viene salvata nell’app. La connessione continua se un annuncio non è disponibile.','zh':'连接时会从面板获取服务器配置，不会保存在应用中。即使广告不可用，连接也会继续。','ja':'サーバー設定は接続時にパネルから取得され、アプリには保存されません。広告が利用できなくても接続は続行されます。','ko':'서버 구성은 연결 시 패널에서 가져오며 앱에 저장되지 않습니다. 광고를 사용할 수 없어도 연결은 계속됩니다.','hi':'कनेक्ट करते समय सर्वर कॉन्फ़िगरेशन पैनल से प्राप्त होता है और ऐप में सहेजा नहीं जाता। विज्ञापन उपलब्ध न होने पर भी कनेक्शन जारी रहता है।','bn':'সংযোগের সময় সার্ভার কনফিগারেশন প্যানেল থেকে নেওয়া হয় এবং অ্যাপে সংরক্ষণ করা হয় না। বিজ্ঞাপন না থাকলেও সংযোগ চলবে।','id':'Konfigurasi server diambil dari panel saat tersambung dan tidak disimpan di aplikasi. Koneksi tetap berjalan jika iklan tidak tersedia.','th':'ระบบจะรับค่ากำหนดเซิร์ฟเวอร์จากแผงควบคุมเมื่อเชื่อมต่อและไม่บันทึกไว้ในแอป การเชื่อมต่อจะดำเนินต่อแม้ไม่มีโฆษณา','vi':'Cấu hình máy chủ được lấy từ bảng điều khiển khi kết nối và không lưu trong ứng dụng. Kết nối vẫn tiếp tục nếu quảng cáo không khả dụng.'},
      'speedLatency': {'en':'Latency: ','fa':'تأخیر: ','ar':'زمن الاستجابة: ','ur':'تاخیر: ','he':'השהיה: ','tr':'Gecikme: ','ru':'Задержка: ','es':'Latencia: ','fr':'Latence : ','de':'Latenz: ','pt':'Latência: ','it':'Latenza: ','zh':'延迟：','ja':'遅延：','ko':'지연 시간: ','hi':'विलंबता: ','bn':'লেটেন্সি: ','id':'Latensi: ','th':'ค่าหน่วง: ','vi':'Độ trễ: '},
      'speedRunning': {'en':'Measuring','fa':'در حال اندازه‌گیری','ar':'جارٍ القياس','ur':'پیمائش جاری ہے','he':'מודד','tr':'Ölçülüyor','ru':'Измерение','es':'Midiendo','fr':'Mesure en cours','de':'Messung läuft','pt':'Medindo','it':'Misurazione','zh':'正在测量','ja':'測定中','ko':'측정 중','hi':'माप रहा है','bn':'পরিমাপ চলছে','id':'Mengukur','th':'กำลังวัด','vi':'Đang đo'},
      'speedStart': {'en':'Start speed test','fa':'شروع تست سرعت','ar':'بدء اختبار السرعة','ur':'اسپیڈ ٹیسٹ شروع کریں','he':'התחל בדיקת מהירות','tr':'Hız testini başlat','ru':'Начать тест скорости','es':'Iniciar prueba de velocidad','fr':'Lancer le test de vitesse','de':'Geschwindigkeitstest starten','pt':'Iniciar teste de velocidade','it':'Avvia test di velocità','zh':'开始测速','ja':'速度テストを開始','ko':'속도 테스트 시작','hi':'स्पीड टेस्ट शुरू करें','bn':'গতি পরীক্ষা শুরু করুন','id':'Mulai tes kecepatan','th':'เริ่มทดสอบความเร็ว','vi':'Bắt đầu kiểm tra tốc độ'},
      'speedInfo': {'en':'The test uses a public Cloudflare server; results depend on network routing and VPN status.','fa':'اندازه‌گیری با سرور عمومی Cloudflare انجام می‌شود؛ نتیجه به مسیر شبکه و وضعیت VPN وابسته است.','ar':'يستخدم الاختبار خادماً عاماً من Cloudflare؛ وتعتمد النتائج على مسار الشبكة وحالة VPN.','ur':'یہ ٹیسٹ Cloudflare کے عوامی سرور سے ہوتا ہے؛ نتیجہ نیٹ ورک روٹنگ اور VPN کی حالت پر منحصر ہے۔','he':'הבדיקה משתמשת בשרת ציבורי של Cloudflare; התוצאות תלויות בניתוב הרשת ובמצב ה‑VPN.','tr':'Test, Cloudflare genel sunucusunu kullanır; sonuçlar ağ yönlendirmesine ve VPN durumuna bağlıdır.','ru':'Тест использует публичный сервер Cloudflare; результат зависит от маршрутизации сети и состояния VPN.','es':'La prueba usa un servidor público de Cloudflare; los resultados dependen de la ruta de red y del estado de la VPN.','fr':'Le test utilise un serveur public Cloudflare ; les résultats dépendent du routage réseau et de l’état du VPN.','de':'Der Test verwendet einen öffentlichen Cloudflare-Server; die Ergebnisse hängen von der Netzwerkroutenführung und dem VPN-Status ab.','pt':'O teste usa um servidor público da Cloudflare; os resultados dependem da rota de rede e do estado da VPN.','it':'Il test usa un server pubblico Cloudflare; i risultati dipendono dal routing di rete e dallo stato della VPN.','zh':'测试使用 Cloudflare 公共服务器；结果取决于网络路由和 VPN 状态。','ja':'このテストはCloudflareの公開サーバーを使用します。結果はネットワーク経路とVPNの状態によって異なります。','ko':'이 테스트는 Cloudflare 공개 서버를 사용하며 결과는 네트워크 경로와 VPN 상태에 따라 달라집니다.','hi':'यह परीक्षण Cloudflare सार्वजनिक सर्वर का उपयोग करता है; परिणाम नेटवर्क रूटिंग और VPN स्थिति पर निर्भर करते हैं।','bn':'এই পরীক্ষা Cloudflare-এর পাবলিক সার্ভার ব্যবহার করে; ফলাফল নেটওয়ার্ক রাউটিং ও VPN অবস্থার ওপর নির্ভর করে।','id':'Tes menggunakan server publik Cloudflare; hasil bergantung pada rute jaringan dan status VPN.','th':'การทดสอบใช้เซิร์ฟเวอร์สาธารณะของ Cloudflare ผลลัพธ์ขึ้นอยู่กับเส้นทางเครือข่ายและสถานะ VPN','vi':'Bài kiểm tra sử dụng máy chủ công khai Cloudflare; kết quả phụ thuộc vào định tuyến mạng và trạng thái VPN.'},
      'speedTimeout': {'en':'The speed-test server responded too slowly. Please try again.','fa':'پاسخ سرور سنجش سرعت دیر رسید؛ دوباره تلاش کنید.','ar':'استجاب خادم اختبار السرعة ببطء شديد. حاول مرة أخرى.','ur':'اسپیڈ ٹیسٹ سرور نے بہت دیر سے جواب دیا۔ دوبارہ کوشش کریں۔','he':'שרת בדיקת המהירות הגיב באיטיות. נסה שוב.','tr':'Hız testi sunucusu çok yavaş yanıt verdi. Tekrar deneyin.','ru':'Сервер теста скорости ответил слишком медленно. Повторите попытку.','es':'El servidor de prueba respondió demasiado lento. Inténtalo de nuevo.','fr':'Le serveur de test a répondu trop lentement. Réessayez.','de':'Der Geschwindigkeitstest-Server antwortete zu langsam. Bitte erneut versuchen.','pt':'O servidor de teste respondeu muito lentamente. Tente novamente.','it':'Il server del test ha risposto troppo lentamente. Riprova.','zh':'测速服务器响应过慢，请重试。','ja':'速度テストサーバーの応答が遅すぎます。もう一度お試しください。','ko':'속도 테스트 서버 응답이 너무 느립니다. 다시 시도하세요.','hi':'स्पीड टेस्ट सर्वर ने बहुत धीमा जवाब दिया। फिर प्रयास करें।','bn':'স্পিড টেস্ট সার্ভার খুব ধীরে সাড়া দিয়েছে। আবার চেষ্টা করুন।','id':'Server tes kecepatan merespons terlalu lambat. Coba lagi.','th':'เซิร์ฟเวอร์ทดสอบความเร็วตอบสนองช้าเกินไป โปรดลองอีกครั้ง','vi':'Máy chủ kiểm tra tốc độ phản hồi quá chậm. Vui lòng thử lại.'},
      'speedPingError': {'en':'The speed-test server returned an invalid response.','fa':'پاسخ سرور سنجش سرعت معتبر نبود.','ar':'أعاد خادم اختبار السرعة استجابة غير صالحة.','ur':'اسپیڈ ٹیسٹ سرور کا جواب درست نہیں تھا۔','he':'שרת בדיקת המהירות החזיר תגובה לא תקינה.','tr':'Hız testi sunucusu geçersiz yanıt verdi.','ru':'Сервер теста скорости вернул неверный ответ.','es':'El servidor de prueba devolvió una respuesta no válida.','fr':'Le serveur de test a renvoyé une réponse invalide.','de':'Der Testserver lieferte eine ungültige Antwort.','pt':'O servidor de teste retornou uma resposta inválida.','it':'Il server di test ha restituito una risposta non valida.','zh':'测速服务器返回了无效响应。','ja':'速度テストサーバーから無効な応答が返されました。','ko':'속도 테스트 서버가 잘못된 응답을 반환했습니다.','hi':'स्पीड टेस्ट सर्वर ने अमान्य उत्तर दिया।','bn':'স্পিড টেস্ট সার্ভার অবৈধ উত্তর দিয়েছে।','id':'Server tes kecepatan mengirim respons tidak valid.','th':'เซิร์ฟเวอร์ทดสอบความเร็วส่งการตอบกลับที่ไม่ถูกต้อง','vi':'Máy chủ kiểm tra tốc độ trả về phản hồi không hợp lệ.'},
      'speedDownloadError': {'en':'The speed-test download did not complete.','fa':'دریافت داده برای سنجش سرعت کامل نشد.','ar':'لم يكتمل تنزيل البيانات لاختبار السرعة.','ur':'اسپیڈ ٹیسٹ کے لیے ڈیٹا ڈاؤن لوڈ مکمل نہیں ہوا۔','he':'הורדת הנתונים לבדיקת המהירות לא הושלמה.','tr':'Hız testi indirmesi tamamlanmadı.','ru':'Загрузка данных для теста скорости не завершилась.','es':'La descarga para la prueba de velocidad no se completó.','fr':'Le téléchargement du test de vitesse n’a pas abouti.','de':'Der Download für den Geschwindigkeitstest wurde nicht abgeschlossen.','pt':'O download do teste de velocidade não foi concluído.','it':'Il download del test di velocità non è stato completato.','zh':'测速数据下载未完成。','ja':'速度テストのダウンロードが完了しませんでした。','ko':'속도 테스트 다운로드가 완료되지 않았습니다.','hi':'स्पीड टेस्ट डाउनलोड पूरा नहीं हुआ।','bn':'স্পিড টেস্ট ডাউনলোড সম্পন্ন হয়নি।','id':'Unduhan tes kecepatan tidak selesai.','th':'การดาวน์โหลดเพื่อทดสอบความเร็วไม่เสร็จสมบูรณ์','vi':'Tải dữ liệu kiểm tra tốc độ chưa hoàn tất.'},
      'privacyContent': {'en':'The app contacts its API to retrieve the server list and selected configuration. Theme, language, and app-selection settings are stored on the device. Ads use Google Mobile Ads.','fa':'برنامه برای دریافت فهرست سرورها و کانفیگ انتخاب‌شده با API ارتباط برقرار می‌کند. تنظیمات تم، زبان و انتخاب برنامه‌ها روی دستگاه ذخیره می‌شوند. تبلیغات از Google Mobile Ads استفاده می‌کند.','ar':'يتصل التطبيق بواجهة API للحصول على قائمة الخوادم والإعداد المحدد. تُحفظ إعدادات المظهر واللغة واختيار التطبيقات على الجهاز. تستخدم الإعلانات Google Mobile Ads.','ur':'ایپ سروروں کی فہرست اور منتخب کنفیگ حاصل کرنے کے لیے اپنے API سے رابطہ کرتی ہے۔ تھیم، زبان اور ایپ کے انتخاب کی ترتیبات ڈیوائس پر محفوظ ہوتی ہیں۔ اشتہارات کے لیے Google Mobile Ads استعمال ہوتا ہے۔','he':'האפליקציה מתחברת ל‑API שלה כדי לקבל את רשימת השרתים והתצורה שנבחרה. הגדרות ערכת הנושא, השפה ובחירת האפליקציות נשמרות במכשיר. הפרסומות משתמשות ב‑Google Mobile Ads.','tr':'Uygulama, sunucu listesini ve seçilen yapılandırmayı almak için API ile iletişim kurar. Tema, dil ve uygulama seçimi ayarları cihazda saklanır. Reklamlar Google Mobile Ads kullanır.','ru':'Приложение обращается к своему API для получения списка серверов и выбранной конфигурации. Настройки темы, языка и выбора приложений хранятся на устройстве. Для рекламы используется Google Mobile Ads.','es':'La aplicación se comunica con su API para obtener la lista de servidores y la configuración seleccionada. Los ajustes de tema, idioma y selección de aplicaciones se guardan en el dispositivo. Los anuncios utilizan Google Mobile Ads.','fr':'L’application contacte son API pour récupérer la liste des serveurs et la configuration choisie. Les paramètres de thème, de langue et de sélection des applications sont stockés sur l’appareil. Les publicités utilisent Google Mobile Ads.','de':'Die App kontaktiert ihre API, um die Serverliste und die ausgewählte Konfiguration abzurufen. Einstellungen für Design, Sprache und App-Auswahl werden auf dem Gerät gespeichert. Anzeigen verwenden Google Mobile Ads.','pt':'O aplicativo contata sua API para obter a lista de servidores e a configuração selecionada. As configurações de tema, idioma e seleção de apps são armazenadas no dispositivo. Os anúncios usam o Google Mobile Ads.','it':'L’app contatta la propria API per ottenere l’elenco dei server e la configurazione selezionata. Le impostazioni di tema, lingua e selezione delle app sono salvate sul dispositivo. Gli annunci utilizzano Google Mobile Ads.','zh':'应用会联系其 API 以获取服务器列表和所选配置。主题、语言和应用选择设置保存在设备上。广告使用 Google Mobile Ads。','ja':'アプリはAPIに接続してサーバー一覧と選択した設定を取得します。テーマ、言語、アプリ選択の設定は端末に保存されます。広告にはGoogle Mobile Adsを使用します。','ko':'앱은 서버 목록과 선택한 구성을 가져오기 위해 API에 연결합니다. 테마, 언어 및 앱 선택 설정은 기기에 저장됩니다. 광고에는 Google Mobile Ads를 사용합니다.','hi':'ऐप सर्वर सूची और चुना गया कॉन्फ़िगरेशन प्राप्त करने के लिए अपने API से संपर्क करता है। थीम, भाषा और ऐप चयन सेटिंग डिवाइस पर संग्रहीत होती हैं। विज्ञापनों के लिए Google Mobile Ads का उपयोग होता है।','bn':'সার্ভার তালিকা ও নির্বাচিত কনফিগারেশন পেতে অ্যাপটি তার API-তে যোগাযোগ করে। থিম, ভাষা ও অ্যাপ নির্বাচনের সেটিং ডিভাইসে সংরক্ষিত থাকে। বিজ্ঞাপনে Google Mobile Ads ব্যবহৃত হয়।','id':'Aplikasi menghubungi API untuk mengambil daftar server dan konfigurasi yang dipilih. Pengaturan tema, bahasa, dan pilihan aplikasi disimpan di perangkat. Iklan menggunakan Google Mobile Ads.','th':'แอปจะติดต่อ API เพื่อรับรายการเซิร์ฟเวอร์และการกำหนดค่าที่เลือก การตั้งค่าธีม ภาษา และการเลือกแอปจะถูกเก็บไว้ในอุปกรณ์ โฆษณาใช้ Google Mobile Ads','vi':'Ứng dụng liên hệ API để lấy danh sách máy chủ và cấu hình đã chọn. Cài đặt giao diện, ngôn ngữ và lựa chọn ứng dụng được lưu trên thiết bị. Quảng cáo sử dụng Google Mobile Ads.'},
      'aboutContent': {'en':'9090 VPN is an Android VPN app supporting Xray and WireGuard engines. App tunneling currently applies to Xray connections only.','fa':'۹۰۹۰ VPN یک برنامه اندرویدی VPN با پشتیبانی از موتورهای Xray و WireGuard است. تونل برنامه‌ها در حال حاضر فقط برای اتصال‌های Xray اعمال می‌شود.','ar':'9090 VPN هو تطبيق VPN لنظام Android يدعم محركي Xray وWireGuard. يعمل توجيه التطبيقات حالياً مع اتصالات Xray فقط.','ur':'9090 VPN ایک اینڈرائیڈ VPN ایپ ہے جو Xray اور WireGuard انجنز کو سپورٹ کرتی ہے۔ ایپ ٹنلنگ فی الحال صرف Xray کنکشنز پر لاگو ہوتی ہے۔','he':'9090 VPN היא אפליקציית VPN לאנדרואיד התומכת במנועי Xray ו‑WireGuard. ניתוב אפליקציות חל כרגע על חיבורי Xray בלבד.','tr':'9090 VPN, Xray ve WireGuard motorlarını destekleyen bir Android VPN uygulamasıdır. Uygulama tünelleme şu anda yalnızca Xray bağlantılarında geçerlidir.','ru':'9090 VPN — приложение VPN для Android с поддержкой движков Xray и WireGuard. Туннелирование приложений сейчас применяется только к подключениям Xray.','es':'9090 VPN es una aplicación VPN para Android compatible con los motores Xray y WireGuard. El túnel de aplicaciones actualmente solo se aplica a conexiones Xray.','fr':'9090 VPN est une application VPN Android compatible avec les moteurs Xray et WireGuard. Le tunnel des applications s’applique actuellement uniquement aux connexions Xray.','de':'9090 VPN ist eine Android-VPN-App mit Unterstützung für Xray und WireGuard. App-Tunneling gilt derzeit nur für Xray-Verbindungen.','pt':'9090 VPN é um aplicativo VPN para Android compatível com os mecanismos Xray e WireGuard. O tunelamento de apps atualmente se aplica apenas a conexões Xray.','it':'9090 VPN è un’app VPN per Android che supporta i motori Xray e WireGuard. Il tunneling delle app attualmente si applica solo alle connessioni Xray.','zh':'9090 VPN 是一款支持 Xray 和 WireGuard 引擎的 Android VPN 应用。目前应用分流仅适用于 Xray 连接。','ja':'9090 VPNはXrayとWireGuardエンジンに対応したAndroid VPNアプリです。アプリのトンネリングは現在Xray接続のみに適用されます。','ko':'9090 VPN은 Xray 및 WireGuard 엔진을 지원하는 Android VPN 앱입니다. 앱 터널링은 현재 Xray 연결에만 적용됩니다.','hi':'9090 VPN एक Android VPN ऐप है जो Xray और WireGuard इंजन का समर्थन करता है। ऐप टनलिंग अभी केवल Xray कनेक्शन पर लागू होती है।','bn':'9090 VPN হলো একটি Android VPN অ্যাপ, যা Xray ও WireGuard ইঞ্জিন সমর্থন করে। অ্যাপ টানেলিং বর্তমানে শুধু Xray সংযোগে প্রযোজ্য।','id':'9090 VPN adalah aplikasi VPN Android yang mendukung mesin Xray dan WireGuard. Tunneling aplikasi saat ini hanya berlaku untuk koneksi Xray.','th':'9090 VPN เป็นแอป VPN สำหรับ Android ที่รองรับเอนจิน Xray และ WireGuard ขณะนี้การทำอุโมงค์แอปใช้ได้กับการเชื่อมต่อ Xray เท่านั้น','vi':'9090 VPN là ứng dụng VPN Android hỗ trợ các engine Xray và WireGuard. Định tuyến ứng dụng hiện chỉ áp dụng cho kết nối Xray.'},
      'vpnPermissionError': {'en':'VPN permission was not granted.','fa':'مجوز اتصال VPN داده نشد.','ar':'لم يتم منح إذن VPN.','ur':'VPN کی اجازت نہیں دی گئی۔','he':'לא ניתנה הרשאת VPN.','tr':'VPN izni verilmedi.','ru':'Разрешение VPN не предоставлено.','es':'No se concedió el permiso de VPN.','fr':'L’autorisation VPN n’a pas été accordée.','de':'Die VPN-Berechtigung wurde nicht erteilt.','pt':'A permissão de VPN não foi concedida.','it':'L’autorizzazione VPN non è stata concessa.','zh':'未授予 VPN 权限。','ja':'VPNの権限が許可されませんでした。','ko':'VPN 권한이 부여되지 않았습니다.','hi':'VPN अनुमति नहीं दी गई।','bn':'VPN অনুমতি দেওয়া হয়নি।','id':'Izin VPN tidak diberikan.','th':'ไม่ได้รับอนุญาตให้ใช้ VPN','vi':'Chưa được cấp quyền VPN.'},
      'connectionTimeout': {'en':'The connection could not be established in time.','fa':'اتصال در زمان مجاز برقرار نشد.','ar':'تعذر إنشاء الاتصال في الوقت المحدد.','ur':'مقررہ وقت میں کنکشن قائم نہیں ہو سکا۔','he':'לא ניתן היה ליצור את החיבור בזמן.','tr':'Bağlantı zamanında kurulamadı.','ru':'Не удалось установить соединение вовремя.','es':'No se pudo establecer la conexión a tiempo.','fr':'La connexion n’a pas pu être établie à temps.','de':'Die Verbindung konnte nicht rechtzeitig hergestellt werden.','pt':'Não foi possível estabelecer a conexão a tempo.','it':'La connessione non è stata stabilita in tempo.','zh':'未能及时建立连接。','ja':'時間内に接続を確立できませんでした。','ko':'제시간에 연결을 설정하지 못했습니다.','hi':'समय पर कनेक्शन स्थापित नहीं हो सका।','bn':'সময়ের মধ্যে সংযোগ স্থাপন করা যায়নি।','id':'Koneksi tidak berhasil dibuat tepat waktu.','th':'ไม่สามารถสร้างการเชื่อมต่อได้ทันเวลา','vi':'Không thể thiết lập kết nối đúng hạn.'},
      'invalidConfig': {'en':'The server configuration format is invalid.','fa':'قالب کانفیگ سرور معتبر نیست.','ar':'تنسيق إعداد الخادم غير صالح.','ur':'سرور کنفیگ کا فارمیٹ درست نہیں۔','he':'מבנה תצורת השרת אינו תקין.','tr':'Sunucu yapılandırma biçimi geçersiz.','ru':'Неверный формат конфигурации сервера.','es':'El formato de configuración del servidor no es válido.','fr':'Le format de configuration du serveur est invalide.','de':'Das Format der Serverkonfiguration ist ungültig.','pt':'O formato da configuração do servidor é inválido.','it':'Il formato della configurazione del server non è valido.','zh':'服务器配置格式无效。','ja':'サーバー設定の形式が無効です。','ko':'서버 구성 형식이 잘못되었습니다.','hi':'सर्वर कॉन्फ़िगरेशन प्रारूप अमान्य है।','bn':'সার্ভার কনফিগারেশনের ফরম্যাট অবৈধ।','id':'Format konfigurasi server tidak valid.','th':'รูปแบบการกำหนดค่าเซิร์ฟเวอร์ไม่ถูกต้อง','vi':'Định dạng cấu hình máy chủ không hợp lệ.'},
      'connectionBusy': {'en':'A connection operation is already in progress.','fa':'یک عملیات اتصال در حال انجام است.','ar':'توجد عملية اتصال قيد التنفيذ بالفعل.','ur':'کنکشن کا ایک عمل پہلے سے جاری ہے۔','he':'פעולת חיבור כבר מתבצעת.','tr':'Bir bağlantı işlemi zaten devam ediyor.','ru':'Операция подключения уже выполняется.','es':'Ya hay una operación de conexión en curso.','fr':'Une opération de connexion est déjà en cours.','de':'Ein Verbindungsvorgang läuft bereits.','pt':'Já existe uma operação de conexão em andamento.','it':'È già in corso un’operazione di connessione.','zh':'连接操作已在进行中。','ja':'接続処理はすでに進行中です。','ko':'연결 작업이 이미 진행 중입니다.','hi':'कनेक्शन प्रक्रिया पहले से जारी है।','bn':'একটি সংযোগ প্রক্রিয়া ইতিমধ্যেই চলছে।','id':'Operasi koneksi sedang berlangsung.','th':'กำลังดำเนินการเชื่อมต่ออยู่แล้ว','vi':'Một thao tác kết nối đang diễn ra.'},
      'connectionFailed': {'en':'Connection failed. Check the server status and try again.','fa':'اتصال انجام نشد. وضعیت سرور را بررسی و دوباره تلاش کنید.','ar':'فشل الاتصال. تحقق من حالة الخادم وحاول مرة أخرى.','ur':'کنکشن ناکام ہو گیا۔ سرور کی حالت دیکھ کر دوبارہ کوشش کریں۔','he':'החיבור נכשל. בדוק את מצב השרת ונסה שוב.','tr':'Bağlantı başarısız. Sunucu durumunu kontrol edip tekrar deneyin.','ru':'Не удалось подключиться. Проверьте состояние сервера и повторите попытку.','es':'La conexión falló. Comprueba el servidor e inténtalo de nuevo.','fr':'Échec de la connexion. Vérifiez le serveur et réessayez.','de':'Verbindung fehlgeschlagen. Prüfen Sie den Server und versuchen Sie es erneut.','pt':'Falha na conexão. Verifique o servidor e tente novamente.','it':'Connessione non riuscita. Controlla il server e riprova.','zh':'连接失败。请检查服务器状态并重试。','ja':'接続に失敗しました。サーバーの状態を確認して再試行してください。','ko':'연결에 실패했습니다. 서버 상태를 확인하고 다시 시도하세요.','hi':'कनेक्शन विफल हुआ। सर्वर की स्थिति जाँचें और फिर प्रयास करें।','bn':'সংযোগ ব্যর্থ হয়েছে। সার্ভারের অবস্থা দেখে আবার চেষ্টা করুন।','id':'Koneksi gagal. Periksa status server lalu coba lagi.','th':'เชื่อมต่อล้มเหลว โปรดตรวจสอบสถานะเซิร์ฟเวอร์แล้วลองอีกครั้ง','vi':'Kết nối thất bại. Hãy kiểm tra máy chủ và thử lại.'},
      'speedTimeError': {'en':'The measurement time is invalid.','fa':'زمان اندازه‌گیری معتبر نیست.','ar':'وقت القياس غير صالح.','ur':'پیمائش کا وقت درست نہیں۔','he':'זמן המדידה אינו תקין.','tr':'Ölçüm süresi geçersiz.','ru':'Недопустимое время измерения.','es':'El tiempo de medición no es válido.','fr':'La durée de mesure est invalide.','de':'Die Messzeit ist ungültig.','pt':'O tempo de medição é inválido.','it':'Il tempo di misurazione non è valido.','zh':'测量时间无效。','ja':'測定時間が無効です。','ko':'측정 시간이 유효하지 않습니다.','hi':'मापन समय अमान्य है।','bn':'পরিমাপের সময়টি অবৈধ।','id':'Waktu pengukuran tidak valid.','th':'เวลาในการวัดไม่ถูกต้อง','vi':'Thời gian đo không hợp lệ.'},
    };
    final bucket = _langBucket;
    return translations[key]?[bucket] ?? translations[key]?['en'] ?? key;
  }

}

