import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_az.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('az'),
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appName.
  ///
  /// In az, this message translates to:
  /// **'Tender.az'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In az, this message translates to:
  /// **'TENDER, QİYMƏT, PLAN'**
  String get appTagline;

  /// No description provided for @liveIntegration.
  ///
  /// In az, this message translates to:
  /// **'Dövlət və özəl tenderlər'**
  String get liveIntegration;

  /// No description provided for @commonRetry.
  ///
  /// In az, this message translates to:
  /// **'Yenidən cəhd et'**
  String get commonRetry;

  /// No description provided for @commonError.
  ///
  /// In az, this message translates to:
  /// **'Xəta baş verdi. Bir az sonra yenidən cəhd edin.'**
  String get commonError;

  /// No description provided for @commonNetworkError.
  ///
  /// In az, this message translates to:
  /// **'Serverlə əlaqə qurulmadı. İnterneti yoxlayın.'**
  String get commonNetworkError;

  /// No description provided for @errSessionExpired.
  ///
  /// In az, this message translates to:
  /// **'Sessiyanın vaxtı bitib. Yenidən daxil olun.'**
  String get errSessionExpired;

  /// No description provided for @errSubscriptionRequired.
  ///
  /// In az, this message translates to:
  /// **'Bu bölmə paketlə açılır.'**
  String get errSubscriptionRequired;

  /// No description provided for @commonSave.
  ///
  /// In az, this message translates to:
  /// **'Yadda saxla'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In az, this message translates to:
  /// **'Ləğv et'**
  String get commonCancel;

  /// No description provided for @commonOk.
  ///
  /// In az, this message translates to:
  /// **'Aydındır'**
  String get commonOk;

  /// No description provided for @commonClose.
  ///
  /// In az, this message translates to:
  /// **'Bağla'**
  String get commonClose;

  /// No description provided for @commonClear.
  ///
  /// In az, this message translates to:
  /// **'Təmizlə'**
  String get commonClear;

  /// No description provided for @commonReset.
  ///
  /// In az, this message translates to:
  /// **'Sıfırla'**
  String get commonReset;

  /// No description provided for @commonAll.
  ///
  /// In az, this message translates to:
  /// **'Hamısı'**
  String get commonAll;

  /// No description provided for @commonEdit.
  ///
  /// In az, this message translates to:
  /// **'Redaktə et'**
  String get commonEdit;

  /// No description provided for @commonChange.
  ///
  /// In az, this message translates to:
  /// **'Dəyiş'**
  String get commonChange;

  /// No description provided for @commonSkip.
  ///
  /// In az, this message translates to:
  /// **'Keç'**
  String get commonSkip;

  /// No description provided for @commonNext.
  ///
  /// In az, this message translates to:
  /// **'Növbəti'**
  String get commonNext;

  /// No description provided for @commonComingSoon.
  ///
  /// In az, this message translates to:
  /// **'Bu funksiya tezliklə əlavə olunacaq'**
  String get commonComingSoon;

  /// No description provided for @commonLinkCopied.
  ///
  /// In az, this message translates to:
  /// **'Keçid kopyalandı'**
  String get commonLinkCopied;

  /// No description provided for @navHome.
  ///
  /// In az, this message translates to:
  /// **'Ana səhifə'**
  String get navHome;

  /// No description provided for @navTenders.
  ///
  /// In az, this message translates to:
  /// **'Tenderlər'**
  String get navTenders;

  /// No description provided for @navAnalytics.
  ///
  /// In az, this message translates to:
  /// **'Analitika'**
  String get navAnalytics;

  /// No description provided for @navNotifications.
  ///
  /// In az, this message translates to:
  /// **'Bildirişlər'**
  String get navNotifications;

  /// No description provided for @navSaved.
  ///
  /// In az, this message translates to:
  /// **'Seçilmişlər'**
  String get navSaved;

  /// No description provided for @navProfile.
  ///
  /// In az, this message translates to:
  /// **'Kabinet'**
  String get navProfile;

  /// No description provided for @onbEyebrow1.
  ///
  /// In az, this message translates to:
  /// **'Şirkətlər və fərdi sahibkarlar üçün'**
  String get onbEyebrow1;

  /// No description provided for @onbTitle1.
  ///
  /// In az, this message translates to:
  /// **'İlk qələbəniz gücünüz çatan'**
  String get onbTitle1;

  /// No description provided for @onbHighlight1.
  ///
  /// In az, this message translates to:
  /// **'tenderdən başlayır'**
  String get onbHighlight1;

  /// No description provided for @onbBody1.
  ///
  /// In az, this message translates to:
  /// **'Sahənizin tenderləri, oxşarını kimin neçəyə qazandığı və satınalma planları.'**
  String get onbBody1;

  /// No description provided for @onbEyebrow2.
  ///
  /// In az, this message translates to:
  /// **'Öz sahəniz'**
  String get onbEyebrow2;

  /// No description provided for @onbTitle2.
  ///
  /// In az, this message translates to:
  /// **'Sahənizi seçin,'**
  String get onbTitle2;

  /// No description provided for @onbHighlight2.
  ///
  /// In az, this message translates to:
  /// **'tenderlər e-poçta gəlsin'**
  String get onbHighlight2;

  /// No description provided for @onbBody2.
  ///
  /// In az, this message translates to:
  /// **'Bütün 10 sahə açıqdır. Seçdiyinizin yeni tenderləri həm də e-poçtunuza gəlir.'**
  String get onbBody2;

  /// No description provided for @onbEyebrow3.
  ///
  /// In az, this message translates to:
  /// **'Son tarix'**
  String get onbEyebrow3;

  /// No description provided for @onbTitle3.
  ///
  /// In az, this message translates to:
  /// **'Son müraciət tarixini'**
  String get onbTitle3;

  /// No description provided for @onbHighlight3.
  ///
  /// In az, this message translates to:
  /// **'qaçırmayın'**
  String get onbHighlight3;

  /// No description provided for @onbBody3.
  ///
  /// In az, this message translates to:
  /// **'Tenderi yadda saxlayın: son tarix yaxınlaşanda e-poçtunuza yazacağıq.'**
  String get onbBody3;

  /// No description provided for @onbStart.
  ///
  /// In az, this message translates to:
  /// **'7 gün pulsuz sınayın'**
  String get onbStart;

  /// No description provided for @onbHaveAccount.
  ///
  /// In az, this message translates to:
  /// **'Hesabım var ·'**
  String get onbHaveAccount;

  /// No description provided for @onbLogin.
  ///
  /// In az, this message translates to:
  /// **'Daxil ol'**
  String get onbLogin;

  /// No description provided for @artLiveTenders.
  ///
  /// In az, this message translates to:
  /// **'Yeni tenderlər'**
  String get artLiveTenders;

  /// No description provided for @artNotifTitle.
  ///
  /// In az, this message translates to:
  /// **'Tender.az məktubu'**
  String get artNotifTitle;

  /// No description provided for @artNotifMeta.
  ///
  /// In az, this message translates to:
  /// **'E-poçt • nümunə'**
  String get artNotifMeta;

  /// No description provided for @artNewTender.
  ///
  /// In az, this message translates to:
  /// **'YENİ TENDER'**
  String get artNewTender;

  /// No description provided for @artSampleTender.
  ///
  /// In az, this message translates to:
  /// **'Sumqayıt şəhərində əsaslı təmir işləri'**
  String get artSampleTender;

  /// No description provided for @artSampleOrg.
  ///
  /// In az, this message translates to:
  /// **'Sifarişçi: İcra Hakimiyyəti'**
  String get artSampleOrg;

  /// No description provided for @artUrgent.
  ///
  /// In az, this message translates to:
  /// **'2 gün qalıb'**
  String get artUrgent;

  /// No description provided for @authTabLogin.
  ///
  /// In az, this message translates to:
  /// **'Giriş Et'**
  String get authTabLogin;

  /// No description provided for @authTabRegister.
  ///
  /// In az, this message translates to:
  /// **'Yeni Qeydiyyat'**
  String get authTabRegister;

  /// No description provided for @loginTitle.
  ///
  /// In az, this message translates to:
  /// **'Hesaba daxil olun'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In az, this message translates to:
  /// **'Tenderlər, qiymətlər və planlar kabinetinizdədir'**
  String get loginSubtitle;

  /// No description provided for @fieldEmail.
  ///
  /// In az, this message translates to:
  /// **'E-poçt ünvanı'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In az, this message translates to:
  /// **'Şifrə'**
  String get fieldPassword;

  /// No description provided for @emailHint.
  ///
  /// In az, this message translates to:
  /// **'eli@sirket.az'**
  String get emailHint;

  /// No description provided for @passwordHint.
  ///
  /// In az, this message translates to:
  /// **'Ən azı 8 simvol'**
  String get passwordHint;

  /// No description provided for @loginPasswordHint.
  ///
  /// In az, this message translates to:
  /// **'Şifrəniz'**
  String get loginPasswordHint;

  /// No description provided for @rememberMe.
  ///
  /// In az, this message translates to:
  /// **'Məni xatırla'**
  String get rememberMe;

  /// No description provided for @forgotPassword.
  ///
  /// In az, this message translates to:
  /// **'Şifrəni unutmusunuz?'**
  String get forgotPassword;

  /// No description provided for @loginButton.
  ///
  /// In az, this message translates to:
  /// **'Daxil Ol'**
  String get loginButton;

  /// No description provided for @orDivider.
  ///
  /// In az, this message translates to:
  /// **'və ya'**
  String get orDivider;

  /// No description provided for @loginWithSms.
  ///
  /// In az, this message translates to:
  /// **'SMS kodu ilə daxil ol'**
  String get loginWithSms;

  /// No description provided for @noAccount.
  ///
  /// In az, this message translates to:
  /// **'Hesabınız yoxdur?'**
  String get noAccount;

  /// No description provided for @registerLink.
  ///
  /// In az, this message translates to:
  /// **'7 gün pulsuz sınayın'**
  String get registerLink;

  /// No description provided for @secureNote.
  ///
  /// In az, this message translates to:
  /// **'Məlumatlarınız SSL şifrələmə ilə qorunur'**
  String get secureNote;

  /// No description provided for @errRequired.
  ///
  /// In az, this message translates to:
  /// **'Bu sahə mütləqdir'**
  String get errRequired;

  /// No description provided for @errEmailInvalid.
  ///
  /// In az, this message translates to:
  /// **'Düzgün e-poçt ünvanı daxil edin'**
  String get errEmailInvalid;

  /// No description provided for @errPasswordShort.
  ///
  /// In az, this message translates to:
  /// **'Şifrə ən azı 8 simvol olmalıdır'**
  String get errPasswordShort;

  /// No description provided for @errVoenInvalid.
  ///
  /// In az, this message translates to:
  /// **'VÖEN 10 rəqəmdən ibarət olmalıdır'**
  String get errVoenInvalid;

  /// No description provided for @errVoenNotChecked.
  ///
  /// In az, this message translates to:
  /// **'Əvvəlcə VÖEN-i yoxlayın'**
  String get errVoenNotChecked;

  /// No description provided for @errVoenNotFound.
  ///
  /// In az, this message translates to:
  /// **'Bu VÖEN üzrə şirkət tapılmadı'**
  String get errVoenNotFound;

  /// No description provided for @errPhoneInvalid.
  ///
  /// In az, this message translates to:
  /// **'Düzgün mobil nömrə daxil edin'**
  String get errPhoneInvalid;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In az, this message translates to:
  /// **'E-poçt və ya şifrə yanlışdır'**
  String get errInvalidCredentials;

  /// No description provided for @registerTitle.
  ///
  /// In az, this message translates to:
  /// **'Qeydiyyat'**
  String get registerTitle;

  /// No description provided for @stepInfo.
  ///
  /// In az, this message translates to:
  /// **'Məlumatlar'**
  String get stepInfo;

  /// No description provided for @stepVerify.
  ///
  /// In az, this message translates to:
  /// **'Təsdiq'**
  String get stepVerify;

  /// No description provided for @fieldFullName.
  ///
  /// In az, this message translates to:
  /// **'Ad və Soyad'**
  String get fieldFullName;

  /// No description provided for @fullNameHint.
  ///
  /// In az, this message translates to:
  /// **'Əli Məmmədov'**
  String get fullNameHint;

  /// No description provided for @fieldVoen.
  ///
  /// In az, this message translates to:
  /// **'VÖEN (10 rəqəm)'**
  String get fieldVoen;

  /// No description provided for @voenHint.
  ///
  /// In az, this message translates to:
  /// **'1402715001'**
  String get voenHint;

  /// No description provided for @voenCheck.
  ///
  /// In az, this message translates to:
  /// **'Yoxla'**
  String get voenCheck;

  /// No description provided for @fieldCompany.
  ///
  /// In az, this message translates to:
  /// **'Şirkət / Təşkilat adı'**
  String get fieldCompany;

  /// No description provided for @fieldCompanyHint.
  ///
  /// In az, this message translates to:
  /// **'(VÖEN-dən avtomatik)'**
  String get fieldCompanyHint;

  /// No description provided for @companyPlaceholder.
  ///
  /// In az, this message translates to:
  /// **'VÖEN yoxlandıqda avtomatik gələcək'**
  String get companyPlaceholder;

  /// No description provided for @autoBadge.
  ///
  /// In az, this message translates to:
  /// **'Avto'**
  String get autoBadge;

  /// No description provided for @fieldPhone.
  ///
  /// In az, this message translates to:
  /// **'Mobil nömrə (SMS kodu)'**
  String get fieldPhone;

  /// No description provided for @phoneHint.
  ///
  /// In az, this message translates to:
  /// **'(50) 123-45-67'**
  String get phoneHint;

  /// No description provided for @pwWeak.
  ///
  /// In az, this message translates to:
  /// **'Zəif şifrə'**
  String get pwWeak;

  /// No description provided for @pwMedium.
  ///
  /// In az, this message translates to:
  /// **'Orta şifrə'**
  String get pwMedium;

  /// No description provided for @pwStrong.
  ///
  /// In az, this message translates to:
  /// **'Güclü şifrə'**
  String get pwStrong;

  /// No description provided for @registerNoteTitle.
  ///
  /// In az, this message translates to:
  /// **'VÖEN nə üçün lazımdır'**
  String get registerNoteTitle;

  /// No description provided for @registerNoteBody.
  ///
  /// In az, this message translates to:
  /// **'Profilinizi yoxlamaq üçün. Şirkətin adını özümüz tapırıq. Bu addımda ödəniş yoxdur.'**
  String get registerNoteBody;

  /// No description provided for @registerButton.
  ///
  /// In az, this message translates to:
  /// **'Qeydiyyatdan Keç'**
  String get registerButton;

  /// No description provided for @verifyTitle.
  ///
  /// In az, this message translates to:
  /// **'Hesab Təsdiqi'**
  String get verifyTitle;

  /// No description provided for @verifyStatus.
  ///
  /// In az, this message translates to:
  /// **'Təsdiq statusu'**
  String get verifyStatus;

  /// No description provided for @verifyProgress.
  ///
  /// In az, this message translates to:
  /// **'{done} / {total} tamamlandı'**
  String verifyProgress(int done, int total);

  /// No description provided for @smsCardTitle.
  ///
  /// In az, this message translates to:
  /// **'Mobil nömrə'**
  String get smsCardTitle;

  /// No description provided for @emailCardTitle.
  ///
  /// In az, this message translates to:
  /// **'E-poçt Ünvanı'**
  String get emailCardTitle;

  /// No description provided for @statusPending.
  ///
  /// In az, this message translates to:
  /// **'Gözlənilir'**
  String get statusPending;

  /// No description provided for @statusVerified.
  ///
  /// In az, this message translates to:
  /// **'Təsdiqləndi'**
  String get statusVerified;

  /// No description provided for @otpHint.
  ///
  /// In az, this message translates to:
  /// **'Nömrənizə göndərilən 6 rəqəmli kodu daxil edin'**
  String get otpHint;

  /// No description provided for @otpValidFor.
  ///
  /// In az, this message translates to:
  /// **'Kod {time} ərzində etibarlıdır'**
  String otpValidFor(String time);

  /// No description provided for @otpExpired.
  ///
  /// In az, this message translates to:
  /// **'Kodun vaxtı bitdi'**
  String get otpExpired;

  /// No description provided for @otpInvalid.
  ///
  /// In az, this message translates to:
  /// **'Kod yanlışdır, yenidən yoxlayın'**
  String get otpInvalid;

  /// No description provided for @otpAttempts.
  ///
  /// In az, this message translates to:
  /// **'Kod çox dəfə səhv yazılıb. Yeni kod göndərin.'**
  String get otpAttempts;

  /// No description provided for @resend.
  ///
  /// In az, this message translates to:
  /// **'Yenidən göndər'**
  String get resend;

  /// No description provided for @resendIn.
  ///
  /// In az, this message translates to:
  /// **'Yenidən göndər ({time})'**
  String resendIn(String time);

  /// No description provided for @confirmSms.
  ///
  /// In az, this message translates to:
  /// **'SMS Kodunu Təsdiqlə'**
  String get confirmSms;

  /// No description provided for @resendEmail.
  ///
  /// In az, this message translates to:
  /// **'Yenidən Göndər'**
  String get resendEmail;

  /// No description provided for @checkStatus.
  ///
  /// In az, this message translates to:
  /// **'Statusu Yoxla'**
  String get checkStatus;

  /// No description provided for @codeSent.
  ///
  /// In az, this message translates to:
  /// **'Yeni kod göndərildi'**
  String get codeSent;

  /// No description provided for @emailSent.
  ///
  /// In az, this message translates to:
  /// **'Təsdiq məktubu göndərildi'**
  String get emailSent;

  /// No description provided for @emailStillPending.
  ///
  /// In az, this message translates to:
  /// **'E-poçt hələ təsdiqlənməyib'**
  String get emailStillPending;

  /// No description provided for @verifyInfo.
  ///
  /// In az, this message translates to:
  /// **'Sonra profilinizi yoxlayırıq, adətən bir gün ərzində. Təsdiqdən sonra 7 gün pulsuzdur.'**
  String get verifyInfo;

  /// No description provided for @verifyContinue.
  ///
  /// In az, this message translates to:
  /// **'Davam et'**
  String get verifyContinue;

  /// No description provided for @approvalPendingTitle.
  ///
  /// In az, this message translates to:
  /// **'Profilinizi yoxlayırıq'**
  String get approvalPendingTitle;

  /// No description provided for @approvalPendingBody.
  ///
  /// In az, this message translates to:
  /// **'E-poçtunuz və nömrəniz təsdiqləndi. Cavab e-poçt və SMS ilə gələcək, adətən bir gün ərzində. Təsdiqdən sonra 7 gün pulsuz istifadə edirsiniz.'**
  String get approvalPendingBody;

  /// No description provided for @welcomeBack.
  ///
  /// In az, this message translates to:
  /// **'Xoş gəlmisiniz,'**
  String get welcomeBack;

  /// No description provided for @searchHint.
  ///
  /// In az, this message translates to:
  /// **'Tender adı, təşkilat, VÖEN və ya №...'**
  String get searchHint;

  /// No description provided for @statActive.
  ///
  /// In az, this message translates to:
  /// **'Aktiv tender'**
  String get statActive;

  /// No description provided for @statNewToday.
  ///
  /// In az, this message translates to:
  /// **'Bugün yeni'**
  String get statNewToday;

  /// No description provided for @statUrgent.
  ///
  /// In az, this message translates to:
  /// **'Təcili'**
  String get statUrgent;

  /// No description provided for @planPackage.
  ///
  /// In az, this message translates to:
  /// **'{plan} paketi'**
  String planPackage(String plan);

  /// No description provided for @daysLeft.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} gün qalıb}}'**
  String daysLeft(int count);

  /// No description provided for @myCategories.
  ///
  /// In az, this message translates to:
  /// **'Kateqoriyalarım'**
  String get myCategories;

  /// No description provided for @recommendedTenders.
  ///
  /// In az, this message translates to:
  /// **'Sizə uyğun son tenderlər'**
  String get recommendedTenders;

  /// No description provided for @noSubscription.
  ///
  /// In az, this message translates to:
  /// **'Paket seçilməyib'**
  String get noSubscription;

  /// No description provided for @noSubscriptionHint.
  ///
  /// In az, this message translates to:
  /// **'Tenderlər və qiymətlər paketlə açılır'**
  String get noSubscriptionHint;

  /// No description provided for @choosePlan.
  ///
  /// In az, this message translates to:
  /// **'Paket seç'**
  String get choosePlan;

  /// No description provided for @lockedTitle.
  ///
  /// In az, this message translates to:
  /// **'Bu bölmə paketlə açılır'**
  String get lockedTitle;

  /// No description provided for @lockedBody.
  ///
  /// In az, this message translates to:
  /// **'Hər üç paketdə açıqdır: tenderlər, qaliblərin qiymətləri, satınalma planları.'**
  String get lockedBody;

  /// No description provided for @noCategoriesYet.
  ///
  /// In az, this message translates to:
  /// **'Hələ kateqoriya seçməmisiniz'**
  String get noCategoriesYet;

  /// No description provided for @addCategories.
  ///
  /// In az, this message translates to:
  /// **'Kateqoriya əlavə et'**
  String get addCategories;

  /// No description provided for @estimatedBudget.
  ///
  /// In az, this message translates to:
  /// **'Ehtimal olunan qiymət'**
  String get estimatedBudget;

  /// No description provided for @deadline.
  ///
  /// In az, this message translates to:
  /// **'Son müraciət'**
  String get deadline;

  /// No description provided for @budgetUnknown.
  ///
  /// In az, this message translates to:
  /// **'Məlum deyil'**
  String get budgetUnknown;

  /// No description provided for @daysShort.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} gün}}'**
  String daysShort(int count);

  /// No description provided for @today.
  ///
  /// In az, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In az, this message translates to:
  /// **'Sabah'**
  String get tomorrow;

  /// No description provided for @liveTenders.
  ///
  /// In az, this message translates to:
  /// **'Açıq tenderlər'**
  String get liveTenders;

  /// No description provided for @syncedAgo.
  ///
  /// In az, this message translates to:
  /// **'etender.gov.az yoxlanıldı · {minutes} dəq əvvəl'**
  String syncedAgo(int minutes);

  /// No description provided for @tenderSearchHint.
  ///
  /// In az, this message translates to:
  /// **'Tender axtar...'**
  String get tenderSearchHint;

  /// No description provided for @foundLabel.
  ///
  /// In az, this message translates to:
  /// **'Tapıldı:'**
  String get foundLabel;

  /// No description provided for @tenderCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} tender}}'**
  String tenderCount(int count);

  /// No description provided for @quickActive.
  ///
  /// In az, this message translates to:
  /// **'Aktiv'**
  String get quickActive;

  /// No description provided for @quickLast3.
  ///
  /// In az, this message translates to:
  /// **'Son 3 gün'**
  String get quickLast3;

  /// No description provided for @quickToday.
  ///
  /// In az, this message translates to:
  /// **'Bugün'**
  String get quickToday;

  /// No description provided for @quickLast7.
  ///
  /// In az, this message translates to:
  /// **'Son 7 gün'**
  String get quickLast7;

  /// No description provided for @quickWithBudget.
  ///
  /// In az, this message translates to:
  /// **'Qiyməti olan'**
  String get quickWithBudget;

  /// No description provided for @sortTitle.
  ///
  /// In az, this message translates to:
  /// **'Sıralama'**
  String get sortTitle;

  /// No description provided for @sortNewest.
  ///
  /// In az, this message translates to:
  /// **'Ən yenilər'**
  String get sortNewest;

  /// No description provided for @sortEndingSoon.
  ///
  /// In az, this message translates to:
  /// **'Ən tez bitənlər'**
  String get sortEndingSoon;

  /// No description provided for @sortBudgetDesc.
  ///
  /// In az, this message translates to:
  /// **'Qiymət (yüksəkdən)'**
  String get sortBudgetDesc;

  /// No description provided for @sortBudgetAsc.
  ///
  /// In az, this message translates to:
  /// **'Qiymət (aşağıdan)'**
  String get sortBudgetAsc;

  /// No description provided for @sortOldest.
  ///
  /// In az, this message translates to:
  /// **'Ən köhnələr'**
  String get sortOldest;

  /// No description provided for @emptyTenders.
  ///
  /// In az, this message translates to:
  /// **'Tender tapılmadı'**
  String get emptyTenders;

  /// No description provided for @emptyTendersHint.
  ///
  /// In az, this message translates to:
  /// **'Filtrləri dəyişib yenidən yoxlayın'**
  String get emptyTendersHint;

  /// No description provided for @filtersTitle.
  ///
  /// In az, this message translates to:
  /// **'Filtrlər'**
  String get filtersTitle;

  /// No description provided for @filterCategory.
  ///
  /// In az, this message translates to:
  /// **'Kateqoriya'**
  String get filterCategory;

  /// No description provided for @filterSelected.
  ///
  /// In az, this message translates to:
  /// **'{count} seçildi'**
  String filterSelected(int count);

  /// No description provided for @filterPublished.
  ///
  /// In az, this message translates to:
  /// **'Dərc vaxtı'**
  String get filterPublished;

  /// No description provided for @periodToday.
  ///
  /// In az, this message translates to:
  /// **'Bugün'**
  String get periodToday;

  /// No description provided for @periodLast3.
  ///
  /// In az, this message translates to:
  /// **'Son 3 gün'**
  String get periodLast3;

  /// No description provided for @periodLast7.
  ///
  /// In az, this message translates to:
  /// **'Son 7 gün'**
  String get periodLast7;

  /// No description provided for @periodLast30.
  ///
  /// In az, this message translates to:
  /// **'Son 30 gün'**
  String get periodLast30;

  /// No description provided for @filterStatus.
  ///
  /// In az, this message translates to:
  /// **'Status'**
  String get filterStatus;

  /// No description provided for @statusActiveOnly.
  ///
  /// In az, this message translates to:
  /// **'Yalnız aktivlər'**
  String get statusActiveOnly;

  /// No description provided for @statusUrgent3.
  ///
  /// In az, this message translates to:
  /// **'Təcili (3 günə bitir)'**
  String get statusUrgent3;

  /// No description provided for @statusEnding7.
  ///
  /// In az, this message translates to:
  /// **'7 gün ərzində bitir'**
  String get statusEnding7;

  /// No description provided for @statusExpiredFilter.
  ///
  /// In az, this message translates to:
  /// **'Müddəti bitmişlər'**
  String get statusExpiredFilter;

  /// No description provided for @filterBudget.
  ///
  /// In az, this message translates to:
  /// **'Ehtimal olunan qiymət'**
  String get filterBudget;

  /// No description provided for @filterType.
  ///
  /// In az, this message translates to:
  /// **'Satınalma növü'**
  String get filterType;

  /// No description provided for @showResults.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} tenderi göstər}}'**
  String showResults(int count);

  /// No description provided for @typeOpen.
  ///
  /// In az, this message translates to:
  /// **'Açıq tender'**
  String get typeOpen;

  /// No description provided for @typeOpenTwoStage.
  ///
  /// In az, this message translates to:
  /// **'Açıq tender (iki mərhələli)'**
  String get typeOpenTwoStage;

  /// No description provided for @typeQuotation.
  ///
  /// In az, this message translates to:
  /// **'Kotirovka sorğusu'**
  String get typeQuotation;

  /// No description provided for @typeProposals.
  ///
  /// In az, this message translates to:
  /// **'Təkliflər sorğusu'**
  String get typeProposals;

  /// No description provided for @typePrivate.
  ///
  /// In az, this message translates to:
  /// **'Özəl satınalma'**
  String get typePrivate;

  /// No description provided for @catConstruction.
  ///
  /// In az, this message translates to:
  /// **'Tikinti və Təmir'**
  String get catConstruction;

  /// No description provided for @catIt.
  ///
  /// In az, this message translates to:
  /// **'İT və Proqram Təminatı'**
  String get catIt;

  /// No description provided for @catMedical.
  ///
  /// In az, this message translates to:
  /// **'Tibb və Əczaçılıq'**
  String get catMedical;

  /// No description provided for @catTransport.
  ///
  /// In az, this message translates to:
  /// **'Nəqliyyat və Ehtiyat Hissələri'**
  String get catTransport;

  /// No description provided for @catFood.
  ///
  /// In az, this message translates to:
  /// **'Qida və Kənd Təsərrüfatı'**
  String get catFood;

  /// No description provided for @catFurniture.
  ///
  /// In az, this message translates to:
  /// **'Mebel, Dəftərxana və Təsərrüfat'**
  String get catFurniture;

  /// No description provided for @catSecurity.
  ///
  /// In az, this message translates to:
  /// **'Mühafizə və Təhlükəsizlik'**
  String get catSecurity;

  /// No description provided for @catEnergy.
  ///
  /// In az, this message translates to:
  /// **'Energetika və Kommunal'**
  String get catEnergy;

  /// No description provided for @catServices.
  ///
  /// In az, this message translates to:
  /// **'Xidmətlər və Konsaltinq'**
  String get catServices;

  /// No description provided for @catOther.
  ///
  /// In az, this message translates to:
  /// **'Digər Mallar və Xidmətlər'**
  String get catOther;

  /// No description provided for @tenderNumber.
  ///
  /// In az, this message translates to:
  /// **'Tender #{id}'**
  String tenderNumber(String id);

  /// No description provided for @statusActive.
  ///
  /// In az, this message translates to:
  /// **'Aktiv'**
  String get statusActive;

  /// No description provided for @statusUrgent.
  ///
  /// In az, this message translates to:
  /// **'Təcili'**
  String get statusUrgent;

  /// No description provided for @statusExpired.
  ///
  /// In az, this message translates to:
  /// **'Bitib'**
  String get statusExpired;

  /// No description provided for @procuringEntity.
  ///
  /// In az, this message translates to:
  /// **'Satınalan təşkilat'**
  String get procuringEntity;

  /// No description provided for @timeLeftTitle.
  ///
  /// In az, this message translates to:
  /// **'Son müraciətə qalıb'**
  String get timeLeftTitle;

  /// No description provided for @unitDays.
  ///
  /// In az, this message translates to:
  /// **'gün'**
  String get unitDays;

  /// No description provided for @unitHours.
  ///
  /// In az, this message translates to:
  /// **'saat'**
  String get unitHours;

  /// No description provided for @unitMinutes.
  ///
  /// In az, this message translates to:
  /// **'dəq'**
  String get unitMinutes;

  /// No description provided for @deadlinePassed.
  ///
  /// In az, this message translates to:
  /// **'Müraciət müddəti bitib'**
  String get deadlinePassed;

  /// No description provided for @publishedAt.
  ///
  /// In az, this message translates to:
  /// **'Dərc tarixi'**
  String get publishedAt;

  /// No description provided for @openingAt.
  ///
  /// In az, this message translates to:
  /// **'Təkliflərin açılışı'**
  String get openingAt;

  /// No description provided for @procurementType.
  ///
  /// In az, this message translates to:
  /// **'Satınalma növü'**
  String get procurementType;

  /// No description provided for @documents.
  ///
  /// In az, this message translates to:
  /// **'Tender sənədləri'**
  String get documents;

  /// No description provided for @filesCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} fayl}}'**
  String filesCount(int count);

  /// No description provided for @openOnPortal.
  ///
  /// In az, this message translates to:
  /// **'Portalda aç'**
  String get openOnPortal;

  /// No description provided for @openSource.
  ///
  /// In az, this message translates to:
  /// **'Mənbədə aç'**
  String get openSource;

  /// No description provided for @tenderDescription.
  ///
  /// In az, this message translates to:
  /// **'Təsvir'**
  String get tenderDescription;

  /// No description provided for @showMore.
  ///
  /// In az, this message translates to:
  /// **'Hamısını göstər'**
  String get showMore;

  /// No description provided for @showLess.
  ///
  /// In az, this message translates to:
  /// **'Yığ'**
  String get showLess;

  /// No description provided for @sourceCredit.
  ///
  /// In az, this message translates to:
  /// **'Mənbə: {credit}'**
  String sourceCredit(String credit);

  /// No description provided for @documentNumber.
  ///
  /// In az, this message translates to:
  /// **'Sənəd №'**
  String get documentNumber;

  /// No description provided for @viewFee.
  ///
  /// In az, this message translates to:
  /// **'Baxış haqqı'**
  String get viewFee;

  /// No description provided for @participationFee.
  ///
  /// In az, this message translates to:
  /// **'İştirak haqqı'**
  String get participationFee;

  /// No description provided for @lotsTitle.
  ///
  /// In az, this message translates to:
  /// **'Lotlar'**
  String get lotsTitle;

  /// No description provided for @moreLots.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{Daha {count} lot portaldadır}}'**
  String moreLots(int count);

  /// No description provided for @contactsTitle.
  ///
  /// In az, this message translates to:
  /// **'Əlaqədar şəxslər'**
  String get contactsTitle;

  /// No description provided for @contactsPeople.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} nəfər satınalmaya cavabdehdir}}'**
  String contactsPeople(int count);

  /// No description provided for @contactsHint.
  ///
  /// In az, this message translates to:
  /// **'Ad, vəzifə, telefon və e-poçt bir düymə ilə açılır.'**
  String get contactsHint;

  /// No description provided for @contactsLeft.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{Bu gün daha {count} təşkilat aça bilərsiniz.}}'**
  String contactsLeft(int count);

  /// No description provided for @contactsOpenedToday.
  ///
  /// In az, this message translates to:
  /// **'Bu gün açmısınız, yenidən baxmaq limiti azaltmır.'**
  String get contactsOpenedToday;

  /// No description provided for @contactsOpen.
  ///
  /// In az, this message translates to:
  /// **'Əlaqələri aç'**
  String get contactsOpen;

  /// No description provided for @contactsView.
  ///
  /// In az, this message translates to:
  /// **'Əlaqələrə bax'**
  String get contactsView;

  /// No description provided for @phoneExtension.
  ///
  /// In az, this message translates to:
  /// **'daxili {number}'**
  String phoneExtension(String number);

  /// No description provided for @contactsSection.
  ///
  /// In az, this message translates to:
  /// **'Əlaqələr'**
  String get contactsSection;

  /// No description provided for @contactsTabOrganisations.
  ///
  /// In az, this message translates to:
  /// **'Təşkilatlar'**
  String get contactsTabOrganisations;

  /// No description provided for @contactsTabPeople.
  ///
  /// In az, this message translates to:
  /// **'Şəxslər'**
  String get contactsTabPeople;

  /// No description provided for @contactsTabBetween.
  ///
  /// In az, this message translates to:
  /// **'Vasitəçilər'**
  String get contactsTabBetween;

  /// No description provided for @contactsTabOpened.
  ///
  /// In az, this message translates to:
  /// **'Bu gün açdıqlarım'**
  String get contactsTabOpened;

  /// No description provided for @contactsBetween.
  ///
  /// In az, this message translates to:
  /// **'Vasitəçi'**
  String get contactsBetween;

  /// No description provided for @contactsBetweenHint.
  ///
  /// In az, this message translates to:
  /// **'Üç və daha çox təşkilatın tenderlərində göstərilən şəxslər.'**
  String get contactsBetweenHint;

  /// No description provided for @contactsWithOpen.
  ///
  /// In az, this message translates to:
  /// **'Açıq tenderi var'**
  String get contactsWithOpen;

  /// No description provided for @contactsNew.
  ///
  /// In az, this message translates to:
  /// **'Son 90 gündə yeni'**
  String get contactsNew;

  /// No description provided for @contactsActivity.
  ///
  /// In az, this message translates to:
  /// **'Aktivlik'**
  String get contactsActivity;

  /// No description provided for @contactsActiveQuarter.
  ///
  /// In az, this message translates to:
  /// **'Son 3 ayda tenderi olub'**
  String get contactsActiveQuarter;

  /// No description provided for @contactsActiveYear.
  ///
  /// In az, this message translates to:
  /// **'Son 12 ayda tenderi olub'**
  String get contactsActiveYear;

  /// No description provided for @contactsSortActive.
  ///
  /// In az, this message translates to:
  /// **'Ən aktivlər'**
  String get contactsSortActive;

  /// No description provided for @contactsSortOpen.
  ///
  /// In az, this message translates to:
  /// **'Açıq tenderi çox olan'**
  String get contactsSortOpen;

  /// No description provided for @contactsSortRecent.
  ///
  /// In az, this message translates to:
  /// **'Son tender'**
  String get contactsSortRecent;

  /// No description provided for @peopleCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} şəxs}}'**
  String peopleCount(int count);

  /// No description provided for @contactsBetweenCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} vasitəçi}}'**
  String contactsBetweenCount(int count);

  /// No description provided for @contactsOpenedCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} əlaqə bu gün açılıb}}'**
  String contactsOpenedCount(int count);

  /// No description provided for @contactsOpenTenders.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} açıq}}'**
  String contactsOpenTenders(int count);

  /// No description provided for @contactsLastTender.
  ///
  /// In az, this message translates to:
  /// **'Son tender: {date}'**
  String contactsLastTender(String date);

  /// No description provided for @contactsLastSeen.
  ///
  /// In az, this message translates to:
  /// **'sonuncu {date}'**
  String contactsLastSeen(String date);

  /// No description provided for @contactsUsed.
  ///
  /// In az, this message translates to:
  /// **'Bu gün açılıb: {count}'**
  String contactsUsed(String count);

  /// No description provided for @contactsNoPosition.
  ///
  /// In az, this message translates to:
  /// **'Vəzifə göstərilməyib'**
  String get contactsNoPosition;

  /// No description provided for @contactsOpenOne.
  ///
  /// In az, this message translates to:
  /// **'Əlaqəni aç'**
  String get contactsOpenOne;

  /// No description provided for @contactsOpenedBadge.
  ///
  /// In az, this message translates to:
  /// **'Açılıb'**
  String get contactsOpenedBadge;

  /// No description provided for @contactsOpenedEmpty.
  ///
  /// In az, this message translates to:
  /// **'Bu gün hələ heç bir əlaqə açmamısınız.'**
  String get contactsOpenedEmpty;

  /// No description provided for @contactsOrganisations.
  ///
  /// In az, this message translates to:
  /// **'Təşkilatlar: {names}'**
  String contactsOrganisations(String names);

  /// No description provided for @contactsBuyerProfile.
  ///
  /// In az, this message translates to:
  /// **'Təşkilatın profilinə bax'**
  String get contactsBuyerProfile;

  /// No description provided for @contactsSource.
  ///
  /// In az, this message translates to:
  /// **'Şəxsləri təşkilatlar etender.gov.az portalındakı tenderlərində özləri göstərir.'**
  String get contactsSource;

  /// No description provided for @helpButton.
  ///
  /// In az, this message translates to:
  /// **'Sənəd hazırlığında kömək'**
  String get helpButton;

  /// No description provided for @helpBody.
  ///
  /// In az, this message translates to:
  /// **'Nə lazım olduğunu yazın, cavabı bura göndərəcəyik: {contact}'**
  String helpBody(String contact);

  /// No description provided for @helpNote.
  ///
  /// In az, this message translates to:
  /// **'Qeyd (istəyə bağlı)'**
  String get helpNote;

  /// No description provided for @helpNoteHint.
  ///
  /// In az, this message translates to:
  /// **'Nə ilə bağlı kömək lazımdır?'**
  String get helpNoteHint;

  /// No description provided for @helpSend.
  ///
  /// In az, this message translates to:
  /// **'Sorğunu göndər'**
  String get helpSend;

  /// No description provided for @helpSent.
  ///
  /// In az, this message translates to:
  /// **'Sorğunuz göndərildi'**
  String get helpSent;

  /// No description provided for @followOn.
  ///
  /// In az, this message translates to:
  /// **'Bu tender üzrə xatırlatmalar aktivdir'**
  String get followOn;

  /// No description provided for @followOff.
  ///
  /// In az, this message translates to:
  /// **'Xatırlatmalar dayandırıldı'**
  String get followOff;

  /// No description provided for @savedAdded.
  ///
  /// In az, this message translates to:
  /// **'Seçilmişlərə əlavə edildi'**
  String get savedAdded;

  /// No description provided for @savedRemoved.
  ///
  /// In az, this message translates to:
  /// **'Seçilmişlərdən silindi'**
  String get savedRemoved;

  /// No description provided for @notificationsTitle.
  ///
  /// In az, this message translates to:
  /// **'Bildirişlər'**
  String get notificationsTitle;

  /// No description provided for @markAllRead.
  ///
  /// In az, this message translates to:
  /// **'Oxundu'**
  String get markAllRead;

  /// No description provided for @tabTenders.
  ///
  /// In az, this message translates to:
  /// **'Tenderlər'**
  String get tabTenders;

  /// No description provided for @tabSystem.
  ///
  /// In az, this message translates to:
  /// **'Sistem'**
  String get tabSystem;

  /// No description provided for @groupToday.
  ///
  /// In az, this message translates to:
  /// **'BU GÜN'**
  String get groupToday;

  /// No description provided for @groupYesterday.
  ///
  /// In az, this message translates to:
  /// **'DÜNƏN'**
  String get groupYesterday;

  /// No description provided for @groupEarlier.
  ///
  /// In az, this message translates to:
  /// **'ƏVVƏL'**
  String get groupEarlier;

  /// No description provided for @kickerNewTender.
  ///
  /// In az, this message translates to:
  /// **'YENİ TENDER ELANI!'**
  String get kickerNewTender;

  /// No description provided for @kickerUrgent.
  ///
  /// In az, this message translates to:
  /// **'TƏCİLİ'**
  String get kickerUrgent;

  /// No description provided for @kickerSubscription.
  ///
  /// In az, this message translates to:
  /// **'PAKET'**
  String get kickerSubscription;

  /// No description provided for @kickerProfile.
  ///
  /// In az, this message translates to:
  /// **'PROFİL'**
  String get kickerProfile;

  /// No description provided for @kickerChanged.
  ///
  /// In az, this message translates to:
  /// **'TARİX DƏYİŞİB'**
  String get kickerChanged;

  /// No description provided for @kickerPlanEnding.
  ///
  /// In az, this message translates to:
  /// **'PAKET BİTİR'**
  String get kickerPlanEnding;

  /// No description provided for @notifUrgentTitle.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} izlədiyiniz tenderin müddəti sabah bitir}}'**
  String notifUrgentTitle(int count);

  /// No description provided for @notifSubscriptionTitle.
  ///
  /// In az, this message translates to:
  /// **'{plan} paketiniz açıldı'**
  String notifSubscriptionTitle(String plan);

  /// No description provided for @planEndsOn.
  ///
  /// In az, this message translates to:
  /// **'Bitmə tarixi: {date}'**
  String planEndsOn(String date);

  /// No description provided for @notifProfileTitle.
  ///
  /// In az, this message translates to:
  /// **'Profiliniz təsdiqləndi'**
  String get notifProfileTitle;

  /// No description provided for @notifProfileBody.
  ///
  /// In az, this message translates to:
  /// **'Sahənizi seçin, tenderlər e-poçta gəlsin'**
  String get notifProfileBody;

  /// No description provided for @deadlineAt.
  ///
  /// In az, this message translates to:
  /// **'Son müraciət: {date}'**
  String deadlineAt(String date);

  /// No description provided for @channelEmail.
  ///
  /// In az, this message translates to:
  /// **'E-poçt'**
  String get channelEmail;

  /// No description provided for @minutesAgo.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} dəq}}'**
  String minutesAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} saat}}'**
  String hoursAgo(int count);

  /// No description provided for @emptyNotifications.
  ///
  /// In az, this message translates to:
  /// **'Hələ bildiriş yoxdur'**
  String get emptyNotifications;

  /// No description provided for @emptyNotificationsHint.
  ///
  /// In az, this message translates to:
  /// **'Yeni tenderlər dərc olunduqdan sonra burada görünəcək'**
  String get emptyNotificationsHint;

  /// No description provided for @savedTitle.
  ///
  /// In az, this message translates to:
  /// **'Seçilmişlər'**
  String get savedTitle;

  /// No description provided for @savedEmpty.
  ///
  /// In az, this message translates to:
  /// **'Seçilmiş tender yoxdur'**
  String get savedEmpty;

  /// No description provided for @savedEmptyHint.
  ///
  /// In az, this message translates to:
  /// **'Tender kartındakı əlfəcin ikonuna toxunaraq yadda saxlayın'**
  String get savedEmptyHint;

  /// No description provided for @watchedCategories.
  ///
  /// In az, this message translates to:
  /// **'İzlənən kateqoriyalar'**
  String get watchedCategories;

  /// No description provided for @planCategoryLimit.
  ///
  /// In az, this message translates to:
  /// **'{limit, plural, other{Məktublar üçün {limit} sahəyə qədər seçin}}'**
  String planCategoryLimit(int limit);

  /// No description provided for @unlimitedCategoriesHint.
  ///
  /// In az, this message translates to:
  /// **'Məktublar üçün bütün sahələri seçə bilərsiniz'**
  String get unlimitedCategoriesHint;

  /// No description provided for @categoriesTitle.
  ///
  /// In az, this message translates to:
  /// **'Kateqoriyalar'**
  String get categoriesTitle;

  /// No description provided for @unlimitedChoice.
  ///
  /// In az, this message translates to:
  /// **'Bütün sahələr →'**
  String get unlimitedChoice;

  /// No description provided for @saveCategories.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{Yadda saxla · {count} kateqoriya}}'**
  String saveCategories(int count);

  /// No description provided for @categoryLimitReached.
  ///
  /// In az, this message translates to:
  /// **'Paketinizdə məktub sahələri dolub. Pro paketində 3, Korporativ paketində bütün sahələr.'**
  String get categoryLimitReached;

  /// No description provided for @categoriesSaved.
  ///
  /// In az, this message translates to:
  /// **'Kateqoriyalar yadda saxlanıldı'**
  String get categoriesSaved;

  /// No description provided for @pricingTitle.
  ///
  /// In az, this message translates to:
  /// **'Paketlər'**
  String get pricingTitle;

  /// No description provided for @pricingEyebrow.
  ///
  /// In az, this message translates to:
  /// **'Avtomatik uzadılmır'**
  String get pricingEyebrow;

  /// No description provided for @pricingHeadline.
  ///
  /// In az, this message translates to:
  /// **'Qiymətləri bilərək təklif verin'**
  String get pricingHeadline;

  /// No description provided for @billingMonthly.
  ///
  /// In az, this message translates to:
  /// **'Aylıq Ödəniş'**
  String get billingMonthly;

  /// No description provided for @billingYearly.
  ///
  /// In az, this message translates to:
  /// **'İllik Ödəniş'**
  String get billingYearly;

  /// No description provided for @planStarter.
  ///
  /// In az, this message translates to:
  /// **'Starter'**
  String get planStarter;

  /// No description provided for @planPro.
  ///
  /// In az, this message translates to:
  /// **'Pro'**
  String get planPro;

  /// No description provided for @planEnterprise.
  ///
  /// In az, this message translates to:
  /// **'Korporativ'**
  String get planEnterprise;

  /// No description provided for @planStarterDesc.
  ///
  /// In az, this message translates to:
  /// **'İlk qələbəsinə hazırlaşan şirkət üçün'**
  String get planStarterDesc;

  /// No description provided for @planProDesc.
  ///
  /// In az, this message translates to:
  /// **'Hər ay təklif verən şirkət üçün'**
  String get planProDesc;

  /// No description provided for @planEnterpriseDesc.
  ///
  /// In az, this message translates to:
  /// **'Çox sahədə işləyən şirkət üçün'**
  String get planEnterpriseDesc;

  /// No description provided for @perMonth.
  ///
  /// In az, this message translates to:
  /// **'/ ay'**
  String get perMonth;

  /// No description provided for @perYear.
  ///
  /// In az, this message translates to:
  /// **'/ il'**
  String get perYear;

  /// No description provided for @yearlyMonthlyEquivalent.
  ///
  /// In az, this message translates to:
  /// **'İllik ödənişdə ayı {price} ₼-ə düşür'**
  String yearlyMonthlyEquivalent(String price);

  /// No description provided for @subscribeMonthly.
  ///
  /// In az, this message translates to:
  /// **'1 aylıq paketi seç'**
  String get subscribeMonthly;

  /// No description provided for @subscribeYearly.
  ///
  /// In az, this message translates to:
  /// **'1 illik paketi seç'**
  String get subscribeYearly;

  /// No description provided for @currentPlanBadge.
  ///
  /// In az, this message translates to:
  /// **'Cari paket'**
  String get currentPlanBadge;

  /// No description provided for @renewPlan.
  ///
  /// In az, this message translates to:
  /// **'Paketimi uzadım'**
  String get renewPlan;

  /// No description provided for @paymentTitle.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş'**
  String get paymentTitle;

  /// No description provided for @periodMonthly.
  ///
  /// In az, this message translates to:
  /// **'Aylıq'**
  String get periodMonthly;

  /// No description provided for @periodYearly.
  ///
  /// In az, this message translates to:
  /// **'İllik'**
  String get periodYearly;

  /// No description provided for @summaryCategories.
  ///
  /// In az, this message translates to:
  /// **'Məktub sahələri'**
  String get summaryCategories;

  /// No description provided for @summaryChannel.
  ///
  /// In az, this message translates to:
  /// **'Yeni tenderlər'**
  String get summaryChannel;

  /// No description provided for @channelEmailOnly.
  ///
  /// In az, this message translates to:
  /// **'E-poçt ilə'**
  String get channelEmailOnly;

  /// No description provided for @paymentMethod.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş üsulu'**
  String get paymentMethod;

  /// No description provided for @methodCard.
  ///
  /// In az, this message translates to:
  /// **'Bank kartı'**
  String get methodCard;

  /// No description provided for @methodCardHint.
  ///
  /// In az, this message translates to:
  /// **'Visa · Mastercard · 3D Secure'**
  String get methodCardHint;

  /// No description provided for @methodWallet.
  ///
  /// In az, this message translates to:
  /// **'Portmanat balansı'**
  String get methodWallet;

  /// No description provided for @methodWalletHint.
  ///
  /// In az, this message translates to:
  /// **'Portmanat hesabınızdan ödəniş'**
  String get methodWalletHint;

  /// No description provided for @methodCode.
  ///
  /// In az, this message translates to:
  /// **'Portmanat kodu'**
  String get methodCode;

  /// No description provided for @methodCodeHint.
  ///
  /// In az, this message translates to:
  /// **'Aldığınız ödəniş kodu ilə'**
  String get methodCodeHint;

  /// No description provided for @paymentPending.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş hələ təsdiqlənməyib. Təsdiqdən sonra paket açılacaq.'**
  String get paymentPending;

  /// No description provided for @paymentStatusCompleted.
  ///
  /// In az, this message translates to:
  /// **'Ödənilib'**
  String get paymentStatusCompleted;

  /// No description provided for @paymentStatusPending.
  ///
  /// In az, this message translates to:
  /// **'Gözlənilir'**
  String get paymentStatusPending;

  /// No description provided for @paymentStatusFailed.
  ///
  /// In az, this message translates to:
  /// **'Uğursuz'**
  String get paymentStatusFailed;

  /// No description provided for @priceRow.
  ///
  /// In az, this message translates to:
  /// **'Paket qiyməti'**
  String get priceRow;

  /// No description provided for @vatRow.
  ///
  /// In az, this message translates to:
  /// **'ƏDV'**
  String get vatRow;

  /// No description provided for @vatIncluded.
  ///
  /// In az, this message translates to:
  /// **'daxildir'**
  String get vatIncluded;

  /// No description provided for @totalRow.
  ///
  /// In az, this message translates to:
  /// **'Cəmi ödəniləcək'**
  String get totalRow;

  /// No description provided for @payButton.
  ///
  /// In az, this message translates to:
  /// **'{amount} ₼ Ödə'**
  String payButton(String amount);

  /// No description provided for @secure3d.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş bank tərəfindən 3D Secure ilə qorunur'**
  String get secure3d;

  /// No description provided for @paymentSuccess.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş qəbul edildi, paketiniz açıqdır.'**
  String get paymentSuccess;

  /// No description provided for @errPaymentDeclined.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş bank tərəfindən rədd edildi'**
  String get errPaymentDeclined;

  /// No description provided for @profileTitle.
  ///
  /// In az, this message translates to:
  /// **'Şəxsi Kabinet'**
  String get profileTitle;

  /// No description provided for @currentPackage.
  ///
  /// In az, this message translates to:
  /// **'CARİ PAKET'**
  String get currentPackage;

  /// No description provided for @packageActive.
  ///
  /// In az, this message translates to:
  /// **'Aktiv'**
  String get packageActive;

  /// No description provided for @planEndsShort.
  ///
  /// In az, this message translates to:
  /// **'{date} tarixinədək'**
  String planEndsShort(String date);

  /// No description provided for @daysUsed.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} gün istifadə edilib}}'**
  String daysUsed(int count);

  /// No description provided for @upgradePlan.
  ///
  /// In az, this message translates to:
  /// **'Paketi uzat və ya dəyiş'**
  String get upgradePlan;

  /// No description provided for @statNotifications.
  ///
  /// In az, this message translates to:
  /// **'Bildiriş'**
  String get statNotifications;

  /// No description provided for @statSaved.
  ///
  /// In az, this message translates to:
  /// **'Seçilmiş'**
  String get statSaved;

  /// No description provided for @statCategories.
  ///
  /// In az, this message translates to:
  /// **'Kateqoriya'**
  String get statCategories;

  /// No description provided for @menuCategories.
  ///
  /// In az, this message translates to:
  /// **'İzlənən kateqoriyalar'**
  String get menuCategories;

  /// No description provided for @menuChannels.
  ///
  /// In az, this message translates to:
  /// **'Bildiriş kanalları'**
  String get menuChannels;

  /// No description provided for @pushSettingsTitle.
  ///
  /// In az, this message translates to:
  /// **'Push bildirişləri'**
  String get pushSettingsTitle;

  /// No description provided for @pushSettingsHint.
  ///
  /// In az, this message translates to:
  /// **'Telefona hansı bildirişlərin gəlməsini seçin. Push-lar 09:00–21:00 arası gəlir: gecə yazılanlar səhər 09:00-da gəlir. Bağlanan növ bildirişlər siyahısında da görünmür.'**
  String get pushSettingsHint;

  /// No description provided for @pushSettingsUnavailable.
  ///
  /// In az, this message translates to:
  /// **'Push bildirişləri tezliklə açılacaq.'**
  String get pushSettingsUnavailable;

  /// No description provided for @pushPermissionHint.
  ///
  /// In az, this message translates to:
  /// **'Push-lar gəlmirsə, telefonun ayarlarında Tender.az üçün bildirişlərə icazə verin.'**
  String get pushPermissionHint;

  /// No description provided for @pushView.
  ///
  /// In az, this message translates to:
  /// **'Bax'**
  String get pushView;

  /// No description provided for @testEmailButton.
  ///
  /// In az, this message translates to:
  /// **'Yoxlama məktubu göndər'**
  String get testEmailButton;

  /// No description provided for @testEmailSent.
  ///
  /// In az, this message translates to:
  /// **'Yoxlama məktubu göndərildi'**
  String get testEmailSent;

  /// No description provided for @menuPayments.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş tarixçəsi'**
  String get menuPayments;

  /// No description provided for @paymentsEmpty.
  ///
  /// In az, this message translates to:
  /// **'Hələ ödəniş yoxdur'**
  String get paymentsEmpty;

  /// No description provided for @paymentsEmptyHint.
  ///
  /// In az, this message translates to:
  /// **'Paket alanda ödənişlər burada görünəcək'**
  String get paymentsEmptyHint;

  /// No description provided for @menuCompany.
  ///
  /// In az, this message translates to:
  /// **'Şirkət məlumatları'**
  String get menuCompany;

  /// No description provided for @profileSaved.
  ///
  /// In az, this message translates to:
  /// **'Məlumatlar yadda saxlanıldı'**
  String get profileSaved;

  /// No description provided for @phoneCodeTitle.
  ///
  /// In az, this message translates to:
  /// **'Nömrəni təsdiqləyin'**
  String get phoneCodeTitle;

  /// No description provided for @phoneCodeSent.
  ///
  /// In az, this message translates to:
  /// **'6 rəqəmli kodu SMS ilə bu nömrəyə göndərdik:'**
  String get phoneCodeSent;

  /// No description provided for @codeConfirm.
  ///
  /// In az, this message translates to:
  /// **'Təsdiqlə'**
  String get codeConfirm;

  /// No description provided for @emailCodeTitle.
  ///
  /// In az, this message translates to:
  /// **'E-poçtu təsdiqləyin'**
  String get emailCodeTitle;

  /// No description provided for @emailCodeSent.
  ///
  /// In az, this message translates to:
  /// **'6 rəqəmli kodu məktubla bu ünvana göndərdik:'**
  String get emailCodeSent;

  /// No description provided for @emailCodeSpam.
  ///
  /// In az, this message translates to:
  /// **'Məktub görünmürsə, Spam qovluğuna baxın.'**
  String get emailCodeSpam;

  /// No description provided for @menuLanguage.
  ///
  /// In az, this message translates to:
  /// **'Dil'**
  String get menuLanguage;

  /// No description provided for @menuTheme.
  ///
  /// In az, this message translates to:
  /// **'Tema'**
  String get menuTheme;

  /// No description provided for @menuFaq.
  ///
  /// In az, this message translates to:
  /// **'Sual-Cavab'**
  String get menuFaq;

  /// No description provided for @menuLogout.
  ///
  /// In az, this message translates to:
  /// **'Çıxış'**
  String get menuLogout;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In az, this message translates to:
  /// **'Hesabdan çıxmaq istəyirsiniz?'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirm.
  ///
  /// In az, this message translates to:
  /// **'Çıxış et'**
  String get logoutConfirm;

  /// No description provided for @deleteAccount.
  ///
  /// In az, this message translates to:
  /// **'Hesabı sil'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In az, this message translates to:
  /// **'Hesabı silmək istəyirsiniz?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountErased.
  ///
  /// In az, this message translates to:
  /// **'Silinəcək'**
  String get deleteAccountErased;

  /// No description provided for @deleteAccountKept.
  ///
  /// In az, this message translates to:
  /// **'Qalacaq'**
  String get deleteAccountKept;

  /// No description provided for @deletePasswordTitle.
  ///
  /// In az, this message translates to:
  /// **'Şifrənizi yazın'**
  String get deletePasswordTitle;

  /// No description provided for @deletePasswordHint.
  ///
  /// In az, this message translates to:
  /// **'Hesabı silmək üçün şifrənizi təsdiqləyin.'**
  String get deletePasswordHint;

  /// No description provided for @deletePasswordTries.
  ///
  /// In az, this message translates to:
  /// **'15 dəqiqədə 5 cəhd.'**
  String get deletePasswordTries;

  /// No description provided for @accountClosedTitle.
  ///
  /// In az, this message translates to:
  /// **'Hesabınız bağlandı'**
  String get accountClosedTitle;

  /// No description provided for @accountRestore.
  ///
  /// In az, this message translates to:
  /// **'Bərpa et'**
  String get accountRestore;

  /// No description provided for @goToTeam.
  ///
  /// In az, this message translates to:
  /// **'Komandaya keç'**
  String get goToTeam;

  /// No description provided for @writeToUs.
  ///
  /// In az, this message translates to:
  /// **'Bizə yaz'**
  String get writeToUs;

  /// No description provided for @voenLabel.
  ///
  /// In az, this message translates to:
  /// **'VÖEN {voen}'**
  String voenLabel(String voen);

  /// No description provided for @languageTitle.
  ///
  /// In az, this message translates to:
  /// **'Dili seçin'**
  String get languageTitle;

  /// No description provided for @themeTitle.
  ///
  /// In az, this message translates to:
  /// **'Temanı seçin'**
  String get themeTitle;

  /// No description provided for @themeSystem.
  ///
  /// In az, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In az, this message translates to:
  /// **'İşıqlı'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In az, this message translates to:
  /// **'Tünd'**
  String get themeDark;

  /// No description provided for @faqTitle.
  ///
  /// In az, this message translates to:
  /// **'Sual-Cavab'**
  String get faqTitle;

  /// No description provided for @faqSearchHint.
  ///
  /// In az, this message translates to:
  /// **'Sualınızı axtarın...'**
  String get faqSearchHint;

  /// No description provided for @faqHeadline.
  ///
  /// In az, this message translates to:
  /// **'Tez-tez verilən suallar'**
  String get faqHeadline;

  /// No description provided for @faqTopicNotifications.
  ///
  /// In az, this message translates to:
  /// **'Bildirişlər'**
  String get faqTopicNotifications;

  /// No description provided for @faqTopicPayment.
  ///
  /// In az, this message translates to:
  /// **'Ödəniş'**
  String get faqTopicPayment;

  /// No description provided for @faqTopicAccount.
  ///
  /// In az, this message translates to:
  /// **'Hesab'**
  String get faqTopicAccount;

  /// No description provided for @faqTopicData.
  ///
  /// In az, this message translates to:
  /// **'Məlumat'**
  String get faqTopicData;

  /// No description provided for @faqHelpTitle.
  ///
  /// In az, this message translates to:
  /// **'Cavab tapmadınız?'**
  String get faqHelpTitle;

  /// No description provided for @faqHelpBody.
  ///
  /// In az, this message translates to:
  /// **'info@tender.az ünvanına yazın, cavab e-poçtunuza gələcək'**
  String get faqHelpBody;

  /// No description provided for @faqEmail.
  ///
  /// In az, this message translates to:
  /// **'E-poçt yaz'**
  String get faqEmail;

  /// No description provided for @faqEmpty.
  ///
  /// In az, this message translates to:
  /// **'Heç nə tapılmadı'**
  String get faqEmpty;

  /// No description provided for @errFullName.
  ///
  /// In az, this message translates to:
  /// **'Ad və soyadınızı tam yazın'**
  String get errFullName;

  /// No description provided for @moreCategories.
  ///
  /// In az, this message translates to:
  /// **'+{count} kateqoriya'**
  String moreCategories(int count);

  /// No description provided for @tenderNotFound.
  ///
  /// In az, this message translates to:
  /// **'Tender tapılmadı'**
  String get tenderNotFound;

  /// No description provided for @paymentPeriodRange.
  ///
  /// In az, this message translates to:
  /// **'{from} – {to}'**
  String paymentPeriodRange(String from, String to);

  /// No description provided for @intelTitle.
  ///
  /// In az, this message translates to:
  /// **'Analitika'**
  String get intelTitle;

  /// No description provided for @pastTendersTitle.
  ///
  /// In az, this message translates to:
  /// **'Keçmiş tenderlər'**
  String get pastTendersTitle;

  /// No description provided for @competitorsTitle.
  ///
  /// In az, this message translates to:
  /// **'Rəqiblər'**
  String get competitorsTitle;

  /// No description provided for @buyersTitle.
  ///
  /// In az, this message translates to:
  /// **'Sifarişçilər'**
  String get buyersTitle;

  /// No description provided for @analyticsTitle.
  ///
  /// In az, this message translates to:
  /// **'Bazar analitikası'**
  String get analyticsTitle;

  /// No description provided for @intelFreeNote.
  ///
  /// In az, this message translates to:
  /// **'Paketsiz son {days} günün nəticələri görünür. Bütün tarixçə və şirkətləri izləmək hər üç paketdə var.'**
  String intelFreeNote(int days);

  /// No description provided for @intelSource.
  ///
  /// In az, this message translates to:
  /// **'Məlumatlar etender.gov.az portalının açıq nəticələrindən gündəlik toplanır.'**
  String get intelSource;

  /// No description provided for @intelArchiveLoading.
  ///
  /// In az, this message translates to:
  /// **'Nəticələr arxivi hələ doldurulur. Bir az sonra yenidən baxın.'**
  String get intelArchiveLoading;

  /// No description provided for @intelEmpty.
  ///
  /// In az, this message translates to:
  /// **'Heç nə tapılmadı'**
  String get intelEmpty;

  /// No description provided for @intelNoResults.
  ///
  /// In az, this message translates to:
  /// **'Seçilmiş dövrdə nəticə yoxdur'**
  String get intelNoResults;

  /// No description provided for @intelNoResultsFree.
  ///
  /// In az, this message translates to:
  /// **'Daha əvvəlki nəticələr paketlə açılır.'**
  String get intelNoResultsFree;

  /// No description provided for @periodAll.
  ///
  /// In az, this message translates to:
  /// **'Bütün dövr'**
  String get periodAll;

  /// No description provided for @periodYear.
  ///
  /// In az, this message translates to:
  /// **'Son 12 ay'**
  String get periodYear;

  /// No description provided for @periodQuarter.
  ///
  /// In az, this message translates to:
  /// **'Son 90 gün'**
  String get periodQuarter;

  /// No description provided for @periodFree.
  ///
  /// In az, this message translates to:
  /// **'Son {days} gün'**
  String periodFree(int days);

  /// No description provided for @pastCompleted.
  ///
  /// In az, this message translates to:
  /// **'Başa çatmış'**
  String get pastCompleted;

  /// No description provided for @pastCancelled.
  ///
  /// In az, this message translates to:
  /// **'Ləğv edilmiş'**
  String get pastCancelled;

  /// No description provided for @pastSearchHint.
  ///
  /// In az, this message translates to:
  /// **'Tender adı...'**
  String get pastSearchHint;

  /// No description provided for @competitorSearchHint.
  ///
  /// In az, this message translates to:
  /// **'Şirkət adı...'**
  String get competitorSearchHint;

  /// No description provided for @buyerSearchHint.
  ///
  /// In az, this message translates to:
  /// **'Təşkilat adı və ya VÖEN...'**
  String get buyerSearchHint;

  /// No description provided for @winnerLabel.
  ///
  /// In az, this message translates to:
  /// **'Qalib şirkət'**
  String get winnerLabel;

  /// No description provided for @buyerLabel.
  ///
  /// In az, this message translates to:
  /// **'Sifarişçi'**
  String get buyerLabel;

  /// No description provided for @priceFrom.
  ///
  /// In az, this message translates to:
  /// **'Min. məbləğ, ₼'**
  String get priceFrom;

  /// No description provided for @priceTo.
  ///
  /// In az, this message translates to:
  /// **'Maks. məbləğ, ₼'**
  String get priceTo;

  /// No description provided for @dateRange.
  ///
  /// In az, this message translates to:
  /// **'Tarix aralığı'**
  String get dateRange;

  /// No description provided for @dateRangeAny.
  ///
  /// In az, this message translates to:
  /// **'İstənilən tarix'**
  String get dateRangeAny;

  /// No description provided for @minWins.
  ///
  /// In az, this message translates to:
  /// **'Qələbə sayı, ən azı'**
  String get minWins;

  /// No description provided for @minPurchases.
  ///
  /// In az, this message translates to:
  /// **'Satınalma sayı, ən azı'**
  String get minPurchases;

  /// No description provided for @applyFilters.
  ///
  /// In az, this message translates to:
  /// **'Göstər'**
  String get applyFilters;

  /// No description provided for @sortPriceDesc.
  ///
  /// In az, this message translates to:
  /// **'Məbləğ: çoxdan aza'**
  String get sortPriceDesc;

  /// No description provided for @sortPriceAsc.
  ///
  /// In az, this message translates to:
  /// **'Məbləğ: azdan çoxa'**
  String get sortPriceAsc;

  /// No description provided for @sortSavings.
  ///
  /// In az, this message translates to:
  /// **'Ən böyük qənaət'**
  String get sortSavings;

  /// No description provided for @sortTotal.
  ///
  /// In az, this message translates to:
  /// **'Ümumi məbləğ'**
  String get sortTotal;

  /// No description provided for @sortWins.
  ///
  /// In az, this message translates to:
  /// **'Qələbə sayı'**
  String get sortWins;

  /// No description provided for @sortAverage.
  ///
  /// In az, this message translates to:
  /// **'Orta qiymət'**
  String get sortAverage;

  /// No description provided for @sortLastWin.
  ///
  /// In az, this message translates to:
  /// **'Son qələbə'**
  String get sortLastWin;

  /// No description provided for @sortName.
  ///
  /// In az, this message translates to:
  /// **'Ad (A–Z)'**
  String get sortName;

  /// No description provided for @sortCompleted.
  ///
  /// In az, this message translates to:
  /// **'Tamamlanan say'**
  String get sortCompleted;

  /// No description provided for @sortRate.
  ///
  /// In az, this message translates to:
  /// **'Tamamlanma faizi'**
  String get sortRate;

  /// No description provided for @sortLastResult.
  ///
  /// In az, this message translates to:
  /// **'Son nəticə'**
  String get sortLastResult;

  /// No description provided for @winsCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} qələbə}}'**
  String winsCount(int count);

  /// No description provided for @buyersCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} sifarişçi}}'**
  String buyersCount(int count);

  /// No description provided for @suppliersCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} təchizatçı}}'**
  String suppliersCount(int count);

  /// No description provided for @winnersCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} qalib şirkət}}'**
  String winnersCount(int count);

  /// No description provided for @companiesCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} şirkət}}'**
  String companiesCount(int count);

  /// No description provided for @organisationsCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} təşkilat}}'**
  String organisationsCount(int count);

  /// No description provided for @categoriesCount.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} kateqoriya}}'**
  String categoriesCount(int count);

  /// No description provided for @lastWinOn.
  ///
  /// In az, this message translates to:
  /// **'Son qələbə: {date}'**
  String lastWinOn(String date);

  /// No description provided for @lastResultOn.
  ///
  /// In az, this message translates to:
  /// **'Son nəticə: {date}'**
  String lastResultOn(String date);

  /// No description provided for @kpiWinnersTotal.
  ///
  /// In az, this message translates to:
  /// **'Qaliblərin ümumi məbləği'**
  String get kpiWinnersTotal;

  /// No description provided for @kpiWinnersAverage.
  ///
  /// In az, this message translates to:
  /// **'Orta qalib qiyməti'**
  String get kpiWinnersAverage;

  /// No description provided for @kpiEstimateTotal.
  ///
  /// In az, this message translates to:
  /// **'Ümumi smeta'**
  String get kpiEstimateTotal;

  /// No description provided for @kpiEstimateAverage.
  ///
  /// In az, this message translates to:
  /// **'Orta smeta'**
  String get kpiEstimateAverage;

  /// No description provided for @kpiVsEstimate.
  ///
  /// In az, this message translates to:
  /// **'Smetaya görə fərq'**
  String get kpiVsEstimate;

  /// No description provided for @kpiSaved.
  ///
  /// In az, this message translates to:
  /// **'Qənaət: {amount}'**
  String kpiSaved(String amount);

  /// No description provided for @kpiMedian.
  ///
  /// In az, this message translates to:
  /// **'Median: {amount}'**
  String kpiMedian(String amount);

  /// No description provided for @kpiAverage.
  ///
  /// In az, this message translates to:
  /// **'Orta: {amount}'**
  String kpiAverage(String amount);

  /// No description provided for @kpiWins.
  ///
  /// In az, this message translates to:
  /// **'Qələbə'**
  String get kpiWins;

  /// No description provided for @kpiPriceRange.
  ///
  /// In az, this message translates to:
  /// **'Qiymət aralığı'**
  String get kpiPriceRange;

  /// No description provided for @kpiFirstWin.
  ///
  /// In az, this message translates to:
  /// **'İlk qələbə'**
  String get kpiFirstWin;

  /// No description provided for @kpiCompleted.
  ///
  /// In az, this message translates to:
  /// **'Tamamlanan'**
  String get kpiCompleted;

  /// No description provided for @kpiCancelled.
  ///
  /// In az, this message translates to:
  /// **'Ləğv edilən'**
  String get kpiCancelled;

  /// No description provided for @kpiContracts.
  ///
  /// In az, this message translates to:
  /// **'Müqavilə məbləği'**
  String get kpiContracts;

  /// No description provided for @kpiAverageContract.
  ///
  /// In az, this message translates to:
  /// **'Orta müqavilə'**
  String get kpiAverageContract;

  /// No description provided for @kpiSuppliers.
  ///
  /// In az, this message translates to:
  /// **'Təchizatçı'**
  String get kpiSuppliers;

  /// No description provided for @kpiTopShare.
  ///
  /// In az, this message translates to:
  /// **'Ən böyüyünün payı {percent}'**
  String kpiTopShare(String percent);

  /// No description provided for @kpiCompletedTenders.
  ///
  /// In az, this message translates to:
  /// **'Başa çatmış tender'**
  String get kpiCompletedTenders;

  /// No description provided for @kpiCancelledTenders.
  ///
  /// In az, this message translates to:
  /// **'Ləğv edilmiş tender'**
  String get kpiCancelledTenders;

  /// No description provided for @kpiCancelShare.
  ///
  /// In az, this message translates to:
  /// **'Ləğv payı: {percent}'**
  String kpiCancelShare(String percent);

  /// No description provided for @diffOver.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} tender üzrə}}'**
  String diffOver(int count);

  /// No description provided for @estimateUnknown.
  ///
  /// In az, this message translates to:
  /// **'Smeta məlum deyil'**
  String get estimateUnknown;

  /// No description provided for @followButton.
  ///
  /// In az, this message translates to:
  /// **'İzlə'**
  String get followButton;

  /// No description provided for @followingButton.
  ///
  /// In az, this message translates to:
  /// **'İzlənilir'**
  String get followingButton;

  /// No description provided for @followedCompanies.
  ///
  /// In az, this message translates to:
  /// **'İzlədiyiniz şirkətlər'**
  String get followedCompanies;

  /// No description provided for @followedHint.
  ///
  /// In az, this message translates to:
  /// **'Bu şirkətlər yeni tender qazananda sizə e-poçt göndəririk.'**
  String get followedHint;

  /// No description provided for @followIntro.
  ///
  /// In az, this message translates to:
  /// **'Şirkəti izləyin: o yeni tender qazananda sizə e-poçtla xəbər verək.'**
  String get followIntro;

  /// No description provided for @followAdded.
  ///
  /// In az, this message translates to:
  /// **'Şirkət izlənilir'**
  String get followAdded;

  /// No description provided for @followRemoved.
  ///
  /// In az, this message translates to:
  /// **'İzləmə dayandırıldı'**
  String get followRemoved;

  /// No description provided for @aliasesNote.
  ///
  /// In az, this message translates to:
  /// **'Başqa yazılışları: {names}'**
  String aliasesNote(String names);

  /// No description provided for @voenUnknown.
  ///
  /// In az, this message translates to:
  /// **'VÖEN hələ məlum deyil'**
  String get voenUnknown;

  /// No description provided for @chartMonthlyWins.
  ///
  /// In az, this message translates to:
  /// **'Aylıq qələbələr'**
  String get chartMonthlyWins;

  /// No description provided for @chartMonthlyPurchases.
  ///
  /// In az, this message translates to:
  /// **'Aylıq satınalmalar'**
  String get chartMonthlyPurchases;

  /// No description provided for @chartByDay.
  ///
  /// In az, this message translates to:
  /// **'Başa çatmış tenderlər: günlər üzrə'**
  String get chartByDay;

  /// No description provided for @chartByWeek.
  ///
  /// In az, this message translates to:
  /// **'Başa çatmış tenderlər: həftələr üzrə'**
  String get chartByWeek;

  /// No description provided for @chartByMonth.
  ///
  /// In az, this message translates to:
  /// **'Başa çatmış tenderlər: aylar üzrə'**
  String get chartByMonth;

  /// No description provided for @chartPartial.
  ///
  /// In az, this message translates to:
  /// **'natamam dövr'**
  String get chartPartial;

  /// No description provided for @chartTable.
  ///
  /// In az, this message translates to:
  /// **'Cədvəl kimi göstər'**
  String get chartTable;

  /// No description provided for @seasonTitle.
  ///
  /// In az, this message translates to:
  /// **'Mövsümlük'**
  String get seasonTitle;

  /// No description provided for @seasonHint.
  ///
  /// In az, this message translates to:
  /// **'Hər ayın ildəki orta payı, {from}–{to}'**
  String seasonHint(int from, int to);

  /// No description provided for @seasonAverage.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{ildə orta hesabla {count} tender}}'**
  String seasonAverage(int count);

  /// No description provided for @sectionPriceBuckets.
  ///
  /// In az, this message translates to:
  /// **'Qiymət aralıqları'**
  String get sectionPriceBuckets;

  /// No description provided for @sectionTopBuyers.
  ///
  /// In az, this message translates to:
  /// **'Əsas sifarişçilər'**
  String get sectionTopBuyers;

  /// No description provided for @sectionSuppliers.
  ///
  /// In az, this message translates to:
  /// **'Əsas təchizatçılar'**
  String get sectionSuppliers;

  /// No description provided for @sectionCancelReasons.
  ///
  /// In az, this message translates to:
  /// **'Ləğv səbəbləri'**
  String get sectionCancelReasons;

  /// No description provided for @sectionRecentWins.
  ///
  /// In az, this message translates to:
  /// **'Son qələbələr'**
  String get sectionRecentWins;

  /// No description provided for @sectionRecentResults.
  ///
  /// In az, this message translates to:
  /// **'Son nəticələr'**
  String get sectionRecentResults;

  /// No description provided for @sectionOpenTenders.
  ///
  /// In az, this message translates to:
  /// **'Açıq tenderlər'**
  String get sectionOpenTenders;

  /// No description provided for @openTendersLocked.
  ///
  /// In az, this message translates to:
  /// **'Açıq tenderlərin siyahısı paketlə açılır.'**
  String get openTendersLocked;

  /// No description provided for @sectionFields.
  ///
  /// In az, this message translates to:
  /// **'Sahələr üzrə'**
  String get sectionFields;

  /// No description provided for @sectionWinnerPrices.
  ///
  /// In az, this message translates to:
  /// **'Qalib qiymət aralıqları'**
  String get sectionWinnerPrices;

  /// No description provided for @shareByCount.
  ///
  /// In az, this message translates to:
  /// **'Sayca'**
  String get shareByCount;

  /// No description provided for @shareByAmount.
  ///
  /// In az, this message translates to:
  /// **'Məbləğcə'**
  String get shareByAmount;

  /// No description provided for @unpricedNote.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} tenderin qalib qiyməti məlum deyil, aralıqlara daxil edilməyib.}}'**
  String unpricedNote(int count);

  /// No description provided for @sectionLargestBuyers.
  ///
  /// In az, this message translates to:
  /// **'Ən böyük sifarişçilər'**
  String get sectionLargestBuyers;

  /// No description provided for @sectionTopWinners.
  ///
  /// In az, this message translates to:
  /// **'Ən çox qazanan şirkətlər'**
  String get sectionTopWinners;

  /// No description provided for @allCategories.
  ///
  /// In az, this message translates to:
  /// **'Bütün sahələr'**
  String get allCategories;

  /// No description provided for @showAll.
  ///
  /// In az, this message translates to:
  /// **'Hamısı'**
  String get showAll;

  /// No description provided for @valueMillion.
  ///
  /// In az, this message translates to:
  /// **'{value} mln'**
  String valueMillion(String value);

  /// No description provided for @valueBillion.
  ///
  /// In az, this message translates to:
  /// **'{value} mlrd'**
  String valueBillion(String value);

  /// No description provided for @plansTitle.
  ///
  /// In az, this message translates to:
  /// **'Satınalma planları'**
  String get plansTitle;

  /// No description provided for @contractsTitle.
  ///
  /// In az, this message translates to:
  /// **'Müqavilələr'**
  String get contractsTitle;

  /// No description provided for @marketLoading.
  ///
  /// In az, this message translates to:
  /// **'Məlumatlar hələ yüklənir. Bir az sonra yenidən baxın.'**
  String get marketLoading;

  /// No description provided for @filterMine.
  ///
  /// In az, this message translates to:
  /// **'Mənim kateqoriyalarım'**
  String get filterMine;

  /// No description provided for @amountUnknown.
  ///
  /// In az, this message translates to:
  /// **'Məbləğ göstərilməyib'**
  String get amountUnknown;

  /// No description provided for @openTenderLink.
  ///
  /// In az, this message translates to:
  /// **'Tenderə bax'**
  String get openTenderLink;

  /// No description provided for @plansTabAll.
  ///
  /// In az, this message translates to:
  /// **'Planlar'**
  String get plansTabAll;

  /// No description provided for @plansTabFollowed.
  ///
  /// In az, this message translates to:
  /// **'İzlədiklərim'**
  String get plansTabFollowed;

  /// No description provided for @plansSearchHint.
  ///
  /// In az, this message translates to:
  /// **'Satınalma və ya təşkilat...'**
  String get plansSearchHint;

  /// No description provided for @plansPlanned.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{Planlaşdırılır: {value} satınalma}}'**
  String plansPlanned(int count, String value);

  /// No description provided for @plansInPlan.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{Planda var: {value} satınalma}}'**
  String plansInPlan(int count, String value);

  /// No description provided for @plansFollowing.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{İzlənilir: {value} satınalma}}'**
  String plansFollowing(int count, String value);

  /// No description provided for @plansByMonth.
  ///
  /// In az, this message translates to:
  /// **'Aylar üzrə'**
  String get plansByMonth;

  /// No description provided for @plansWholeYear.
  ///
  /// In az, this message translates to:
  /// **'Bütün il'**
  String get plansWholeYear;

  /// No description provided for @plansTileMine.
  ///
  /// In az, this message translates to:
  /// **'Kateqoriyalarım üzrə'**
  String get plansTileMine;

  /// No description provided for @plansTileOpen.
  ///
  /// In az, this message translates to:
  /// **'Hamıya açıq üsulla'**
  String get plansTileOpen;

  /// No description provided for @plansTileToday.
  ///
  /// In az, this message translates to:
  /// **'Bu gün əlavə olunub'**
  String get plansTileToday;

  /// No description provided for @plansTileWeek.
  ///
  /// In az, this message translates to:
  /// **'Son 7 gündə əlavə olunub'**
  String get plansTileWeek;

  /// No description provided for @plansFreeNote.
  ///
  /// In az, this message translates to:
  /// **'Paketsiz yalnız ilk satınalmalar görünür. Bütün planlar, axtarış və izləmə hər üç paketdə var.'**
  String get plansFreeNote;

  /// No description provided for @plansFollowedEmpty.
  ///
  /// In az, this message translates to:
  /// **'Hələ heç nə izləmirsiniz'**
  String get plansFollowedEmpty;

  /// No description provided for @plansFollowedHint.
  ///
  /// In az, this message translates to:
  /// **'Planda sizə lazım olan satınalmanın nişanına toxunun.'**
  String get plansFollowedHint;

  /// No description provided for @planMethodOpenToAll.
  ///
  /// In az, this message translates to:
  /// **'Hamıya açıq üsullar'**
  String get planMethodOpenToAll;

  /// No description provided for @methodOpenLarge.
  ///
  /// In az, this message translates to:
  /// **'Açıq tender (>3 milyon)'**
  String get methodOpenLarge;

  /// No description provided for @methodSingle.
  ///
  /// In az, this message translates to:
  /// **'Bir mənbədən satınalma'**
  String get methodSingle;

  /// No description provided for @methodDirect.
  ///
  /// In az, this message translates to:
  /// **'Birbaşa müqavilə'**
  String get methodDirect;

  /// No description provided for @methodOther.
  ///
  /// In az, this message translates to:
  /// **'Digər üsul'**
  String get methodOther;

  /// No description provided for @planAddedTitle.
  ///
  /// In az, this message translates to:
  /// **'Plana əlavə olunub'**
  String get planAddedTitle;

  /// No description provided for @planAddedAny.
  ///
  /// In az, this message translates to:
  /// **'İstənilən vaxt'**
  String get planAddedAny;

  /// No description provided for @planSortMonth.
  ///
  /// In az, this message translates to:
  /// **'Aya görə'**
  String get planSortMonth;

  /// No description provided for @planSortNewest.
  ///
  /// In az, this message translates to:
  /// **'Əvvəl yenilər'**
  String get planSortNewest;

  /// No description provided for @planSortBuyer.
  ///
  /// In az, this message translates to:
  /// **'Təşkilat üzrə'**
  String get planSortBuyer;

  /// No description provided for @planStatePlanned.
  ///
  /// In az, this message translates to:
  /// **'Planlaşdırılır'**
  String get planStatePlanned;

  /// No description provided for @planStateAdded.
  ///
  /// In az, this message translates to:
  /// **'Yeni'**
  String get planStateAdded;

  /// No description provided for @planStateLate.
  ///
  /// In az, this message translates to:
  /// **'Hələ elan olunmayıb'**
  String get planStateLate;

  /// No description provided for @planStateAnnounced.
  ///
  /// In az, this message translates to:
  /// **'Elan olunub'**
  String get planStateAnnounced;

  /// No description provided for @planStateGone.
  ///
  /// In az, this message translates to:
  /// **'Plandan çıxarılıb'**
  String get planStateGone;

  /// No description provided for @planMonthUnknown.
  ///
  /// In az, this message translates to:
  /// **'Ay göstərilməyib'**
  String get planMonthUnknown;

  /// No description provided for @planAddedOn.
  ///
  /// In az, this message translates to:
  /// **'Əlavə olunub: {date}'**
  String planAddedOn(String date);

  /// No description provided for @planFollowed.
  ///
  /// In az, this message translates to:
  /// **'İzləmə siyahısına əlavə olundu'**
  String get planFollowed;

  /// No description provided for @planFollowedAlert.
  ///
  /// In az, this message translates to:
  /// **'İzlənilir. Tender elan olunanda sizə xəbər verəcəyik.'**
  String get planFollowedAlert;

  /// No description provided for @historyTitle.
  ///
  /// In az, this message translates to:
  /// **'Əvvəl necə alınıb'**
  String get historyTitle;

  /// No description provided for @historyBought.
  ///
  /// In az, this message translates to:
  /// **'Əvvəl alınıb'**
  String get historyBought;

  /// No description provided for @historySimilar.
  ///
  /// In az, this message translates to:
  /// **'Oxşar satınalmalar'**
  String get historySimilar;

  /// No description provided for @historyTimes.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{count} dəfə}}'**
  String historyTimes(int count);

  /// No description provided for @historyFirst.
  ///
  /// In az, this message translates to:
  /// **'İlk dəfə'**
  String get historyFirst;

  /// No description provided for @historyPrices.
  ///
  /// In az, this message translates to:
  /// **'Qalib qiymət'**
  String get historyPrices;

  /// No description provided for @historyLeader.
  ///
  /// In az, this message translates to:
  /// **'Ən çox qazanan'**
  String get historyLeader;

  /// No description provided for @historyNotSame.
  ///
  /// In az, this message translates to:
  /// **'Eyni satınalma tapılmadı. Aşağıdakılar yalnız oxşardır.'**
  String get historyNotSame;

  /// No description provided for @historyNotSameFree.
  ///
  /// In az, this message translates to:
  /// **'Eyni satınalma tapılmadı, yalnız oxşarlar var.'**
  String get historyNotSameFree;

  /// No description provided for @historyNone.
  ///
  /// In az, this message translates to:
  /// **'Bu sifarişçinin nə eyni, nə də oxşar satınalması tapılmadı.'**
  String get historyNone;

  /// No description provided for @historyLocked.
  ///
  /// In az, this message translates to:
  /// **'Kimin neçəyə qazandığı paketlə açılır.'**
  String get historyLocked;

  /// No description provided for @historyAllTenders.
  ///
  /// In az, this message translates to:
  /// **'Bu sifarişçinin bütün tenderləri ({count})'**
  String historyAllTenders(int count);

  /// No description provided for @historyContract.
  ///
  /// In az, this message translates to:
  /// **'Müqavilə'**
  String get historyContract;

  /// No description provided for @contractsTabAll.
  ///
  /// In az, this message translates to:
  /// **'Bütün müqavilələr'**
  String get contractsTabAll;

  /// No description provided for @contractsTabEnding.
  ///
  /// In az, this message translates to:
  /// **'Tezliklə bitənlər'**
  String get contractsTabEnding;

  /// No description provided for @contractsSearchHint.
  ///
  /// In az, this message translates to:
  /// **'Müqavilənin adı...'**
  String get contractsSearchHint;

  /// No description provided for @contractsFreeNote.
  ///
  /// In az, this message translates to:
  /// **'Paketsiz son {days} günün müqavilələri görünür. Hamısı hər üç paketdə açıqdır.'**
  String contractsFreeNote(int days);

  /// No description provided for @contractsEndingFreeNote.
  ///
  /// In az, this message translates to:
  /// **'Paketsiz yalnız ilk müqavilələr görünür. Bütün siyahı, axtarış və filtrlər hər üç paketdə var.'**
  String get contractsEndingFreeNote;

  /// No description provided for @contractsTotal.
  ///
  /// In az, this message translates to:
  /// **'Müqavilə sayı'**
  String get contractsTotal;

  /// No description provided for @contractsSumNote.
  ///
  /// In az, this message translates to:
  /// **'yalnız manatla olanlar'**
  String get contractsSumNote;

  /// No description provided for @contractsEndingFound.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, other{{value} müqavilə üzrə yeni tender ola bilər}}'**
  String contractsEndingFound(int count, String value);

  /// No description provided for @contractsEndingHint.
  ///
  /// In az, this message translates to:
  /// **'Yaxın {days} gündə bitir, hər biri ən azı {amount}'**
  String contractsEndingHint(int days, String amount);

  /// No description provided for @contractsEndingHintAny.
  ///
  /// In az, this message translates to:
  /// **'Yaxın {days} gündə bitir, istənilən məbləğ'**
  String contractsEndingHintAny(int days);

  /// No description provided for @contractsMinTitle.
  ///
  /// In az, this message translates to:
  /// **'Ən az məbləğ'**
  String get contractsMinTitle;

  /// No description provided for @contractsMinLabel.
  ///
  /// In az, this message translates to:
  /// **'Məbləğ, ₼'**
  String get contractsMinLabel;

  /// No description provided for @contractsMinHint.
  ///
  /// In az, this message translates to:
  /// **'Bundan kiçik müqavilələr göstərilmir. Seçim hesabınızda qalır.'**
  String get contractsMinHint;

  /// No description provided for @contractsLetter.
  ///
  /// In az, this message translates to:
  /// **'Həftəlik məktub'**
  String get contractsLetter;

  /// No description provided for @contractsLetterHint.
  ///
  /// In az, this message translates to:
  /// **'Bitən müqavilələr hər bazar ertəsi e-poçtunuza gəlir.'**
  String get contractsLetterHint;

  /// No description provided for @contractsLetterOn.
  ///
  /// In az, this message translates to:
  /// **'Məktub hər bazar ertəsi gələcək'**
  String get contractsLetterOn;

  /// No description provided for @contractsLetterOff.
  ///
  /// In az, this message translates to:
  /// **'Məktub dayandırıldı'**
  String get contractsLetterOff;

  /// No description provided for @contractsCorrected.
  ///
  /// In az, this message translates to:
  /// **'“{text}” üzrə axtarıldı'**
  String contractsCorrected(String text);

  /// No description provided for @contractWithout.
  ///
  /// In az, this message translates to:
  /// **'Tendersiz'**
  String get contractWithout;

  /// No description provided for @contractNameless.
  ///
  /// In az, this message translates to:
  /// **'Adı göstərilməyib'**
  String get contractNameless;

  /// No description provided for @supplierLabel.
  ///
  /// In az, this message translates to:
  /// **'Təchizatçı'**
  String get supplierLabel;

  /// No description provided for @contractSigned.
  ///
  /// In az, this message translates to:
  /// **'İmzalanıb: {date}'**
  String contractSigned(String date);

  /// No description provided for @contractEnds.
  ///
  /// In az, this message translates to:
  /// **'Bitir: {date}'**
  String contractEnds(String date);

  /// No description provided for @contractEnded.
  ///
  /// In az, this message translates to:
  /// **'Bitib: {date}'**
  String contractEnded(String date);

  /// No description provided for @contractDaysLeft.
  ///
  /// In az, this message translates to:
  /// **'{count, plural, =0{Bu gün bitir} other{{count} gün qalıb}}'**
  String contractDaysLeft(int count);

  /// No description provided for @contractSortExpected.
  ///
  /// In az, this message translates to:
  /// **'Ən tez gözlənilənlər'**
  String get contractSortExpected;

  /// No description provided for @reasonAnnounced.
  ///
  /// In az, this message translates to:
  /// **'Artıq elan olunub'**
  String get reasonAnnounced;

  /// No description provided for @reasonPlanned.
  ///
  /// In az, this message translates to:
  /// **'Planda var'**
  String get reasonPlanned;

  /// No description provided for @reasonRepeats.
  ///
  /// In az, this message translates to:
  /// **'Təkrar alınır'**
  String get reasonRepeats;

  /// No description provided for @reasonContinuous.
  ///
  /// In az, this message translates to:
  /// **'Davamlı xidmət'**
  String get reasonContinuous;

  /// No description provided for @reasonOnce.
  ///
  /// In az, this message translates to:
  /// **'Birdəfəlik'**
  String get reasonOnce;

  /// No description provided for @reasonDeadline.
  ///
  /// In az, this message translates to:
  /// **'Təkliflər {date} tarixinədək'**
  String reasonDeadline(String date);

  /// No description provided for @reasonContinuousText.
  ///
  /// In az, this message translates to:
  /// **'Xidmət fasiləsizdir'**
  String get reasonContinuousText;

  /// No description provided for @reasonOnceText.
  ///
  /// In az, this message translates to:
  /// **'Təkrar alınacağına dair əlamət yoxdur'**
  String get reasonOnceText;

  /// No description provided for @reasonExpected.
  ///
  /// In az, this message translates to:
  /// **'Yeni tender: {month}'**
  String reasonExpected(String month);

  /// No description provided for @reasonPlanLink.
  ///
  /// In az, this message translates to:
  /// **'Plana bax'**
  String get reasonPlanLink;

  /// No description provided for @rhythmOften.
  ///
  /// In az, this message translates to:
  /// **'ildə bir neçə dəfə'**
  String get rhythmOften;

  /// No description provided for @rhythmYearly.
  ///
  /// In az, this message translates to:
  /// **'hər il'**
  String get rhythmYearly;

  /// No description provided for @rhythmTwoYears.
  ///
  /// In az, this message translates to:
  /// **'təxminən 2 ildən bir'**
  String get rhythmTwoYears;

  /// No description provided for @rhythmMonths.
  ///
  /// In az, this message translates to:
  /// **'təxminən {count} aydan bir'**
  String rhythmMonths(int count);

  /// No description provided for @trialTitle.
  ///
  /// In az, this message translates to:
  /// **'Pulsuz günlər'**
  String get trialTitle;

  /// No description provided for @trialUntil.
  ///
  /// In az, this message translates to:
  /// **'Korporativ açıqdır · {date} tarixinədək'**
  String trialUntil(String date);

  /// No description provided for @trialButton.
  ///
  /// In az, this message translates to:
  /// **'Paketimi seçim'**
  String get trialButton;

  /// No description provided for @trialKept.
  ///
  /// In az, this message translates to:
  /// **'İndi ödəsəniz, pulsuz günləriniz itmir: qalan günlər paketə əlavə olunur.'**
  String get trialKept;

  /// No description provided for @trialLimits.
  ///
  /// In az, this message translates to:
  /// **'Pulsuz günlərdə «Əlaqələr» və fayl yükləmək bağlıdır. Əlaqələr hər paketdə, fayllar Pro və Korporativ paketlərində açılır.'**
  String get trialLimits;

  /// No description provided for @daysKept.
  ///
  /// In az, this message translates to:
  /// **'Qalan günləriniz itmir: paket {date} tarixinə qədər açıq olacaq.'**
  String daysKept(String date);

  /// No description provided for @daysKeptMoney.
  ///
  /// In az, this message translates to:
  /// **'{from} paketindən {left} gün qalıb, bu, {plan} paketində {days} gündür. Paket {date} tarixinə qədər açıq olacaq.'**
  String daysKeptMoney(
    String from,
    int left,
    String plan,
    int days,
    String date,
  );

  /// No description provided for @payUntil.
  ///
  /// In az, this message translates to:
  /// **'Paket {date} tarixinə qədər açıq olacaq.'**
  String payUntil(String date);

  /// No description provided for @teamPlan.
  ///
  /// In az, this message translates to:
  /// **'Paketi komandanın rəhbəri idarə edir.'**
  String get teamPlan;

  /// No description provided for @statFreeValue.
  ///
  /// In az, this message translates to:
  /// **'7 gün'**
  String get statFreeValue;

  /// No description provided for @statFree.
  ///
  /// In az, this message translates to:
  /// **'Pulsuz'**
  String get statFree;

  /// No description provided for @statCardValue.
  ///
  /// In az, this message translates to:
  /// **'0 ₼'**
  String get statCardValue;

  /// No description provided for @statCard.
  ///
  /// In az, this message translates to:
  /// **'Kart lazım deyil'**
  String get statCard;

  /// No description provided for @statFieldsValue.
  ///
  /// In az, this message translates to:
  /// **'10 sahə'**
  String get statFieldsValue;

  /// No description provided for @statFields.
  ///
  /// In az, this message translates to:
  /// **'Hamısı açıqdır'**
  String get statFields;

  /// No description provided for @artPrices.
  ///
  /// In az, this message translates to:
  /// **'Qaliblərin qiymətləri'**
  String get artPrices;

  /// No description provided for @registerFree.
  ///
  /// In az, this message translates to:
  /// **'7 gün pulsuz, kart lazım deyil'**
  String get registerFree;

  /// No description provided for @stepReview.
  ///
  /// In az, this message translates to:
  /// **'Yoxlama'**
  String get stepReview;

  /// No description provided for @pricingNote.
  ///
  /// In az, this message translates to:
  /// **'Ən vacib məlumat hər üç paketdə açıqdır. Paketi neçə sahə üzrə məktub alacağınıza və fayl lazım olub-olmadığına görə seçin.'**
  String get pricingNote;

  /// No description provided for @planEvery.
  ///
  /// In az, this message translates to:
  /// **'Hər üç paketdə var'**
  String get planEvery;

  /// No description provided for @planEveryBody.
  ///
  /// In az, this message translates to:
  /// **'Bütün sahələrin tenderləri, qaliblərin qiymətləri, satınalma planları, müqavilələr, sifarişçilər və rəqiblər, əlaqələr.'**
  String get planEveryBody;

  /// No description provided for @planAdvice.
  ///
  /// In az, this message translates to:
  /// **'Tövsiyə edirik'**
  String get planAdvice;

  /// No description provided for @featLetters.
  ///
  /// In az, this message translates to:
  /// **'Yeni tender məktubları: {count} sahə'**
  String featLetters(int count);

  /// No description provided for @featLettersAll.
  ///
  /// In az, this message translates to:
  /// **'Yeni tender məktubları: bütün {count} sahə'**
  String featLettersAll(int count);

  /// No description provided for @featAllFields.
  ///
  /// In az, this message translates to:
  /// **'Tətbiqdə bütün sahələrin tenderləri'**
  String get featAllFields;

  /// No description provided for @featFiles.
  ///
  /// In az, this message translates to:
  /// **'Saytda Excel üçün fayllar: açıq tenderlər, analitika, keçmiş tenderlər qaliblərin qiymətləri ilə'**
  String get featFiles;

  /// No description provided for @featFilesFromPro.
  ///
  /// In az, this message translates to:
  /// **'Fayl yükləmək Pro paketindən başlayır'**
  String get featFilesFromPro;

  /// No description provided for @featTeam.
  ///
  /// In az, this message translates to:
  /// **'{count} nəfərə qədər ümumi panel'**
  String featTeam(int count);

  /// No description provided for @yearlySaving.
  ///
  /// In az, this message translates to:
  /// **'{amount} ₼ qənaət'**
  String yearlySaving(String amount);

  /// No description provided for @channelInfo.
  ///
  /// In az, this message translates to:
  /// **'Seçdiyiniz sahələrin yeni tenderləri e-poçtunuza gəlir, adətən saat 11:00 və 14:00-da.'**
  String get channelInfo;

  /// No description provided for @payOnce.
  ///
  /// In az, this message translates to:
  /// **'Paket avtomatik uzadılmır, kartdan təkrar pul tutulmur.'**
  String get payOnce;

  /// No description provided for @lockedTrialBody.
  ///
  /// In az, this message translates to:
  /// **'Pulsuz günlərdə bağlıdır, hər üç paketdə açıqdır.'**
  String get lockedTrialBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['az', 'en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'az':
      return AppLocalizationsAz();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
