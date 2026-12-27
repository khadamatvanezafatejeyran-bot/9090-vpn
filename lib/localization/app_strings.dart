import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppStrings {
  AppStrings._(this.code);

  static const String _storageKey = 'app_language';
  static final ValueNotifier<String> languageNotifier = ValueNotifier<String>('fa');

  static Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    languageNotifier.value = normalizeCode(prefs.getString(_storageKey));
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
    if (raw == null || raw.trim().isEmpty) return 'fa';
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

  String get refresh => _pick(
        en: 'Quick refresh',
        fa: 'رفرش سریع',
        ar: 'تحديث سريع',
        ur: 'فوری ریفریش',
        he: 'רענון מהיר',
        tr: 'Hızlı yenile',
        ru: 'Быстрое обновление',
        es: 'Actualizar rápido',
        fr: 'Actualisation rapide',
        de: 'Schnellaktualisierung',
        pt: 'Atualização rápida',
        it: 'Aggiornamento rapido',
        zh: '快速刷新',
      );

  // UI labels not yet present in the original phrase catalog.
  // Persian is supplied directly; other existing language buckets fall back to English.
  String ui(String key) {
    const values = <String, Map<String, String>>{
      'account': {'fa': 'حساب کاربری', 'en': 'Account'},
      'subscription': {'fa': 'اشتراک', 'en': 'Subscription'},
      'freeStatus': {'fa': 'وضعیت فعلی: رایگان', 'en': 'Current status: Free'},
      'noPaidPlan': {'fa': 'در این نسخه خرید یا اشتراک پولی فعال نیست.', 'en': 'Purchases and paid subscriptions are not available in this version.'},
      'connectionPerformance': {'fa': 'اتصال و عملکرد', 'en': 'Connection & performance'},
      'speedTest': {'fa': 'تست سرعت', 'en': 'Speed test'},
      'latencySpeed': {'fa': 'اندازه‌گیری تأخیر و سرعت اینترنت', 'en': 'Measure internet latency and speed'},
      'appTunneling': {'fa': 'تونل‌کردن برنامه‌ها', 'en': 'App tunneling'},
      'appTunnelingSubtitle': {'fa': 'انتخاب برنامه‌هایی که از VPN استفاده می‌کنند', 'en': 'Choose which apps use the VPN'},
      'customization': {'fa': 'شخصی‌سازی', 'en': 'Personalization'},
      'darkTheme': {'fa': 'تم تاریک', 'en': 'Dark theme'},
      'darkEnabled': {'fa': 'حالت تاریک فعال است', 'en': 'Dark mode is enabled'},
      'lightEnabled': {'fa': 'حالت روشن فعال است', 'en': 'Light mode is enabled'},
      'helpInfo': {'fa': 'راهنما و اطلاعات', 'en': 'Help & information'},
      'contact': {'fa': 'تماس با ما', 'en': 'Contact us'},
      'privacy': {'fa': 'سیاست حریم خصوصی', 'en': 'Privacy policy'},
      'privacySubtitle': {'fa': 'اطلاعات و نحوه استفاده برنامه', 'en': 'Information about app data and usage'},
      'about': {'fa': 'درباره ما', 'en': 'About us'},
      'aboutSubtitle': {'fa': 'درباره برنامه 9090 VPN', 'en': 'About the 9090 VPN app'},
      'version': {'fa': 'نسخه', 'en': 'Version'},
      'close': {'fa': 'بستن', 'en': 'Close'},
      'copyEmail': {'fa': 'کپی ایمیل', 'en': 'Copy email'},
      'appsLoadError': {'fa': 'بارگذاری برنامه‌ها انجام نشد: ', 'en': 'Could not load apps: '},
      'appsTunnelHelp': {'fa': 'برنامه‌های انتخاب‌شده از VPN استفاده می‌کنند. اگر برنامه‌ای انتخاب نشود، VPN برای همه فعال است. این انتخاب برای Xray اعمال می‌شود؛ WireGuard فعلاً از انتخاب برنامه پشتیبانی نمی‌کند. پس از تغییر، اتصال VPN را دوباره برقرار کنید.', 'en': 'Selected apps use the VPN. If no app is selected, the VPN applies to all apps. App selection currently applies to Xray only; WireGuard does not support per-app selection. Reconnect the VPN after changing this setting.'},
      'tapDisconnect': {'fa': 'برای قطع اتصال لمس کنید', 'en': 'Tap to disconnect'},
      'tapConnect': {'fa': 'برای اتصال لمس کنید', 'en': 'Tap to connect'},
      'engineActive': {'fa': 'موتور فعال است', 'en': 'ENGINE ACTIVE'},
      'emptyServers': {'fa': 'فهرست سرورها خالی است.', 'en': 'The server list is empty.'},
      'retry': {'fa': 'تلاش دوباره', 'en': 'Try again'},
      'selectServerFirst': {'fa': 'ابتدا یک سرور انتخاب کنید.', 'en': 'Please select a server first.'},
      'vpnEngineActive': {'fa': 'موتور VPN فعال شد.', 'en': 'VPN engine activated.'},
      'noServerInPanel': {'fa': 'فعلاً سروری در پنل فعال نشده است.', 'en': 'No server is currently enabled in the admin panel.'},
      'configFetched': {'fa': 'کانفیگ سرور هنگام اتصال از پنل دریافت می‌شود و در اپ ذخیره نمی‌شود. در صورت آماده‌نبودن تبلیغ، اتصال ادامه می‌یابد.', 'en': 'The server configuration is fetched from the panel when connecting and is not stored in the app. Connection continues if an ad is unavailable.'},
      'speedLatency': {'fa': 'تأخیر: ', 'en': 'Latency: '},
      'speedRunning': {'fa': 'در حال اندازه‌گیری', 'en': 'Measuring'},
      'speedStart': {'fa': 'شروع تست سرعت', 'en': 'Start speed test'},
      'speedInfo': {'fa': 'اندازه‌گیری با سرور عمومی Cloudflare انجام می‌شود؛ نتیجه به مسیر شبکه و وضعیت VPN وابسته است.', 'en': 'The test uses a public Cloudflare server; results depend on network routing and VPN status.'},
      'speedTimeout': {'fa': 'پاسخ سرور سنجش سرعت دیر رسید؛ دوباره تلاش کنید.', 'en': 'The speed-test server responded too slowly. Please try again.'},
      'speedPingError': {'fa': 'پاسخ سرور سنجش سرعت معتبر نبود.', 'en': 'The speed-test server returned an invalid response.'},
      'speedDownloadError': {'fa': 'دریافت داده برای سنجش سرعت کامل نشد.', 'en': 'The speed-test download did not complete.'},
      'speedTimeError': {'fa': 'زمان اندازه‌گیری معتبر نیست.', 'en': 'The measurement time is invalid.'},
    };
    final language = _langBucket == 'fa' ? 'fa' : 'en';
    return values[key]?[language] ?? values[key]?['en'] ?? key;
  }

}

