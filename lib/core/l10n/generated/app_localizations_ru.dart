// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'Tender.az';

  @override
  String get appTagline => 'УМНЫЙ МОНИТОРИНГ ТЕНДЕРОВ';

  @override
  String get liveIntegration => 'Интеграция с etender.gov.az 24/7';

  @override
  String get commonRetry => 'Повторить';

  @override
  String get commonError => 'Произошла ошибка. Попробуйте ещё раз позже.';

  @override
  String get commonNetworkError => 'Нет связи с сервером. Проверьте интернет.';

  @override
  String get errSessionExpired => 'Сессия истекла. Войдите снова.';

  @override
  String get errSubscriptionRequired =>
      'Для этого раздела нужен активный тариф.';

  @override
  String get commonSave => 'Сохранить';

  @override
  String get commonCancel => 'Отмена';

  @override
  String get commonOk => 'Понятно';

  @override
  String get commonClear => 'Очистить';

  @override
  String get commonReset => 'Сбросить';

  @override
  String get commonAll => 'Все';

  @override
  String get commonEdit => 'Изменить';

  @override
  String get commonChange => 'Изменить';

  @override
  String get commonSkip => 'Пропустить';

  @override
  String get commonNext => 'Далее';

  @override
  String get commonComingSoon => 'Эта функция скоро появится';

  @override
  String get commonLinkCopied => 'Ссылка скопирована';

  @override
  String get navHome => 'Главная';

  @override
  String get navTenders => 'Тендеры';

  @override
  String get navAnalytics => 'Аналитика';

  @override
  String get navNotifications => 'Уведомл.';

  @override
  String get navSaved => 'Избранное';

  @override
  String get navProfile => 'Кабинет';

  @override
  String get onbEyebrow1 => 'Интеграция с etender.gov.az 24/7';

  @override
  String get onbTitle1 => 'Будьте Первыми';

  @override
  String get onbHighlight1 => 'в Госзакупках';

  @override
  String get onbBody1 =>
      'Получайте уведомления по Email и WhatsApp сразу после публикации подходящих тендеров.';

  @override
  String get onbEyebrow2 => 'Фильтр категорий';

  @override
  String get onbTitle2 => 'Следите Только за';

  @override
  String get onbHighlight2 => 'Нужными Тендерами';

  @override
  String get onbBody2 =>
      'Выберите категории вашей деятельности — остальное система отследит сама.';

  @override
  String get onbEyebrow3 => 'Мгновенные уведомления';

  @override
  String get onbTitle3 => 'Не Пропускайте';

  @override
  String get onbHighlight3 => 'Сроки Подачи';

  @override
  String get onbBody3 =>
      'Срочные тендеры, ссылки на официальные документы и обратный отсчёт — в одном приложении.';

  @override
  String get onbStart => 'Начать';

  @override
  String get onbHaveAccount => 'Есть аккаунт ·';

  @override
  String get onbLogin => 'Войти';

  @override
  String get statActiveTenders => 'Активных тендеров';

  @override
  String get statAlertSpeedValue => '< 15 мин';

  @override
  String get statAlertSpeed => 'Скорость оповещения';

  @override
  String get statOfficialData => 'Официальные данные';

  @override
  String get artLiveTenders => 'Тендеры онлайн';

  @override
  String get artNotifTitle => 'Уведомление Tender.az';

  @override
  String get artNotifMeta => 'Email • Сейчас';

  @override
  String get artNewTender => 'НОВЫЙ ТЕНДЕР!';

  @override
  String get artOfficialPortal => 'Официальный госпортал';

  @override
  String get artSampleTender => 'Капитальный ремонт в г. Сумгайыт';

  @override
  String get artSampleOrg => 'Заказчик: Исполнительная власть';

  @override
  String get artUrgent => 'Осталось 2 дня';

  @override
  String get authTabLogin => 'Вход';

  @override
  String get authTabRegister => 'Регистрация';

  @override
  String get loginTitle => 'Вход в Аккаунт';

  @override
  String get loginSubtitle => 'Войдите в кабинет мониторинга госзакупок';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Пароль';

  @override
  String get emailHint => 'ali@company.az';

  @override
  String get passwordHint => 'Минимум 8 символов';

  @override
  String get loginPasswordHint => 'Ваш пароль';

  @override
  String get rememberMe => 'Запомнить меня';

  @override
  String get forgotPassword => 'Забыли пароль?';

  @override
  String get loginButton => 'Войти';

  @override
  String get orDivider => 'или';

  @override
  String get loginWithSms => 'Войти по SMS-коду';

  @override
  String get noAccount => 'Нет аккаунта?';

  @override
  String get registerLink => 'Зарегистрироваться';

  @override
  String get secureNote => 'Ваши данные защищены SSL-шифрованием';

  @override
  String get errRequired => 'Обязательное поле';

  @override
  String get errEmailInvalid => 'Введите корректный email';

  @override
  String get errPasswordShort => 'Пароль должен содержать минимум 8 символов';

  @override
  String get errVoenInvalid => 'ИНН (VÖEN) должен содержать 10 цифр';

  @override
  String get errVoenNotChecked => 'Сначала проверьте ИНН';

  @override
  String get errVoenNotFound => 'Компания с таким ИНН не найдена';

  @override
  String get errPhoneInvalid => 'Введите корректный номер телефона';

  @override
  String get errInvalidCredentials => 'Неверный email или пароль';

  @override
  String get registerTitle => 'Регистрация';

  @override
  String get stepInfo => 'Данные';

  @override
  String get stepVerify => 'Проверка';

  @override
  String get stepPayment => 'Оплата';

  @override
  String get fieldFullName => 'Имя и фамилия';

  @override
  String get fullNameHint => 'Рашад Алиев';

  @override
  String get fieldVoen => 'ИНН (VÖEN, 10 цифр)';

  @override
  String get voenHint => '1402715001';

  @override
  String get voenCheck => 'Проверить';

  @override
  String get fieldCompany => 'Компания / Организация';

  @override
  String get fieldCompanyHint => '(автоматически по ИНН)';

  @override
  String get companyPlaceholder =>
      'Заполнится автоматически после проверки ИНН';

  @override
  String get autoBadge => 'Авто';

  @override
  String get fieldPhone => 'Мобильный номер (SMS OTP)';

  @override
  String get phoneHint => '(50) 123-45-67';

  @override
  String get pwWeak => 'Слабый пароль';

  @override
  String get pwMedium => 'Средний пароль';

  @override
  String get pwStrong => 'Надёжный пароль';

  @override
  String get registerNoteTitle => 'Официальный ИНН и 2-этапная проверка';

  @override
  String get registerNoteBody =>
      'ИНН проверяется по налоговой базе в реальном времени, затем подтверждение по SMS и email.';

  @override
  String get registerButton => 'Зарегистрироваться';

  @override
  String get verifyTitle => 'Подтверждение';

  @override
  String get verifyStatus => 'Статус проверки';

  @override
  String verifyProgress(int done, int total) {
    return '$done / $total выполнено';
  }

  @override
  String get smsCardTitle => 'Мобильный номер (SMS OTP)';

  @override
  String get emailCardTitle => 'Email';

  @override
  String get statusPending => 'Ожидается';

  @override
  String get statusVerified => 'Подтверждено';

  @override
  String get otpHint => 'Введите 6-значный код, отправленный на ваш номер';

  @override
  String otpValidFor(String time) {
    return 'Код действителен $time';
  }

  @override
  String get otpExpired => 'Срок действия кода истёк';

  @override
  String get otpInvalid => 'Неверный код, проверьте ещё раз';

  @override
  String get otpAttempts =>
      'Слишком много неверных попыток. Запросите новый код.';

  @override
  String get resend => 'Отправить снова';

  @override
  String resendIn(String time) {
    return 'Отправить снова ($time)';
  }

  @override
  String get confirmSms => 'Подтвердить SMS-код';

  @override
  String get resendEmail => 'Отправить снова';

  @override
  String get checkStatus => 'Проверить статус';

  @override
  String get codeSent => 'Новый код отправлен';

  @override
  String get emailSent => 'Письмо с подтверждением отправлено';

  @override
  String get emailStillPending => 'Email ещё не подтверждён';

  @override
  String get verifyInfo =>
      'После обоих подтверждений профиль проверяют наши сотрудники (обычно в течение 1 рабочего часа).';

  @override
  String get verifyContinue => 'Продолжить';

  @override
  String get approvalPendingTitle => 'Профиль на проверке';

  @override
  String get approvalPendingBody =>
      'E-mail и телефон подтверждены. Вы сможете войти, как только мы проверим профиль, — результат сообщим по e-mail.';

  @override
  String get welcomeBack => 'С возвращением,';

  @override
  String get searchHint => 'Название, заказчик, ИНН или №...';

  @override
  String get statActive => 'Активных';

  @override
  String get statNewToday => 'Сегодня';

  @override
  String get statUrgent => 'Срочных';

  @override
  String planPackage(String plan) {
    return 'Тариф $plan';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count дня',
      many: 'Осталось $count дней',
      few: 'Осталось $count дня',
      one: 'Остался $count день',
    );
    return '$_temp0';
  }

  @override
  String get myCategories => 'Мои категории';

  @override
  String get recommendedTenders => 'Подходящие Вам Тендеры';

  @override
  String get noSubscription => 'Нет активного тарифа';

  @override
  String get noSubscriptionHint => 'Выберите тариф, чтобы получать уведомления';

  @override
  String get choosePlan => 'Выбрать тариф';

  @override
  String get lockedTitle => 'Нужен активный тариф';

  @override
  String get lockedBody =>
      'Список и детали тендеров доступны с активным тарифом.';

  @override
  String get noCategoriesYet => 'Вы ещё не выбрали категории';

  @override
  String get addCategories => 'Добавить категории';

  @override
  String get estimatedBudget => 'Ожидаемый бюджет';

  @override
  String get deadline => 'Срок подачи';

  @override
  String get budgetUnknown => 'Не указан';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get today => 'Сегодня';

  @override
  String get tomorrow => 'Завтра';

  @override
  String get liveTenders => 'Тендеры Онлайн';

  @override
  String syncedAgo(int minutes) {
    return 'Синхронизация с etender.gov.az · $minutes мин назад';
  }

  @override
  String get tenderSearchHint => 'Поиск тендеров...';

  @override
  String get foundLabel => 'Найдено:';

  @override
  String tenderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тендера',
      many: '$count тендеров',
      few: '$count тендера',
      one: '$count тендер',
    );
    return '$_temp0';
  }

  @override
  String get quickActive => 'Активные';

  @override
  String get quickLast3 => 'За 3 дня';

  @override
  String get quickToday => 'Сегодня';

  @override
  String get quickLast7 => 'За 7 дней';

  @override
  String get quickWithBudget => 'С бюджетом';

  @override
  String get sortTitle => 'Сортировка';

  @override
  String get sortNewest => 'Сначала новые';

  @override
  String get sortEndingSoon => 'Скоро завершатся';

  @override
  String get sortBudgetDesc => 'Бюджет (по убыванию)';

  @override
  String get sortBudgetAsc => 'Бюджет (по возрастанию)';

  @override
  String get sortOldest => 'Сначала старые';

  @override
  String get emptyTenders => 'Тендеры не найдены';

  @override
  String get emptyTendersHint => 'Попробуйте изменить фильтры';

  @override
  String get filtersTitle => 'Фильтры';

  @override
  String get filterCategory => 'Категория';

  @override
  String filterSelected(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get filterPublished => 'Дата публикации';

  @override
  String get periodToday => 'Сегодня';

  @override
  String get periodLast3 => 'За 3 дня';

  @override
  String get periodLast7 => 'За 7 дней';

  @override
  String get periodLast30 => 'За 30 дней';

  @override
  String get filterStatus => 'Статус';

  @override
  String get statusActiveOnly => 'Только активные';

  @override
  String get statusUrgent3 => 'Срочные (до 3 дней)';

  @override
  String get statusEnding7 => 'Завершаются за 7 дней';

  @override
  String get statusExpiredFilter => 'Завершённые';

  @override
  String get filterBudget => 'Ожидаемый бюджет';

  @override
  String get filterType => 'Тип закупки';

  @override
  String showResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Показать $count тендера',
      many: 'Показать $count тендеров',
      few: 'Показать $count тендера',
      one: 'Показать $count тендер',
    );
    return '$_temp0';
  }

  @override
  String get typeOpen => 'Открытый тендер';

  @override
  String get typeOpenTwoStage => 'Открытый тендер (двухэтапный)';

  @override
  String get typeQuotation => 'Запрос котировок';

  @override
  String get typeProposals => 'Запрос предложений';

  @override
  String get typePrivate => 'Частная закупка';

  @override
  String get catConstruction => 'Строительство и ремонт';

  @override
  String get catIt => 'ИТ и ПО';

  @override
  String get catMedical => 'Медицина и фармацевтика';

  @override
  String get catTransport => 'Транспорт и запчасти';

  @override
  String get catFood => 'Продукты и сельское хозяйство';

  @override
  String get catFurniture => 'Мебель, канцтовары и хозтовары';

  @override
  String get catSecurity => 'Охрана и безопасность';

  @override
  String get catEnergy => 'Энергетика и коммунальные услуги';

  @override
  String get catServices => 'Услуги и консалтинг';

  @override
  String get catOther => 'Прочие товары и услуги';

  @override
  String tenderNumber(String id) {
    return 'Тендер #$id';
  }

  @override
  String get statusActive => 'Активен';

  @override
  String get statusUrgent => 'Срочно';

  @override
  String get statusExpired => 'Завершён';

  @override
  String get procuringEntity => 'Заказчик';

  @override
  String get timeLeftTitle => 'До окончания подачи';

  @override
  String get unitDays => 'дн';

  @override
  String get unitHours => 'ч';

  @override
  String get unitMinutes => 'мин';

  @override
  String get deadlinePassed => 'Срок подачи заявок истёк';

  @override
  String get publishedAt => 'Дата публикации';

  @override
  String get openingAt => 'Вскрытие предложений';

  @override
  String get procurementType => 'Тип закупки';

  @override
  String get documents => 'Тендерная документация';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла',
      many: '$count файлов',
      few: '$count файла',
      one: '$count файл',
    );
    return '$_temp0';
  }

  @override
  String get openOnPortal => 'Открыть на портале';

  @override
  String get openSource => 'Открыть источник';

  @override
  String get tenderDescription => 'Описание';

  @override
  String get showMore => 'Показать полностью';

  @override
  String get showLess => 'Свернуть';

  @override
  String sourceCredit(String credit) {
    return 'Источник: $credit';
  }

  @override
  String get documentNumber => '№ документа';

  @override
  String get viewFee => 'Плата за просмотр';

  @override
  String get participationFee => 'Плата за участие';

  @override
  String get lotsTitle => 'Лоты';

  @override
  String moreLots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count лота на официальном портале',
      many: 'Ещё $count лотов на официальном портале',
      few: 'Ещё $count лота на официальном портале',
      one: 'Ещё $count лот на официальном портале',
    );
    return '$_temp0';
  }

  @override
  String get contactsTitle => 'Контактные лица';

  @override
  String contactsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека отвечают за закупку',
      many: '$count человек отвечают за закупку',
      few: '$count человека отвечают за закупку',
      one: '$count человек отвечает за закупку',
    );
    return '$_temp0';
  }

  @override
  String get contactsHint =>
      'Имя, должность, телефон и эл. почта открываются одной кнопкой.';

  @override
  String contactsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сегодня можно открыть ещё $count организации.',
      many: 'Сегодня можно открыть ещё $count организаций.',
      few: 'Сегодня можно открыть ещё $count организации.',
      one: 'Сегодня можно открыть ещё $count организацию.',
    );
    return '$_temp0';
  }

  @override
  String get contactsOpenedToday =>
      'Вы уже открывали их сегодня, повторный просмотр не расходует лимит.';

  @override
  String get contactsOpen => 'Открыть контакты';

  @override
  String get contactsView => 'Посмотреть контакты';

  @override
  String phoneExtension(String number) {
    return 'доб. $number';
  }

  @override
  String get contactsSection => 'Контакты';

  @override
  String get contactsTabOrganisations => 'Организации';

  @override
  String get contactsTabPeople => 'Лица';

  @override
  String get contactsTabBetween => 'Посредники';

  @override
  String get contactsTabOpened => 'Открытые сегодня';

  @override
  String get contactsBetween => 'Посредник';

  @override
  String get contactsBetweenHint =>
      'Лица, указанные в тендерах трёх и более организаций.';

  @override
  String get contactsWithOpen => 'Есть открытый тендер';

  @override
  String get contactsNew => 'Новые за 90 дней';

  @override
  String get contactsActivity => 'Активность';

  @override
  String get contactsActiveQuarter => 'Был тендер за 3 месяца';

  @override
  String get contactsActiveYear => 'Был тендер за 12 месяцев';

  @override
  String get contactsSortActive => 'Самые активные';

  @override
  String get contactsSortOpen => 'Больше открытых тендеров';

  @override
  String get contactsSortRecent => 'Последний тендер';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лица',
      many: '$count лиц',
      few: '$count лица',
      one: '$count лицо',
    );
    return '$_temp0';
  }

  @override
  String contactsBetweenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count посредника',
      many: '$count посредников',
      few: '$count посредника',
      one: '$count посредник',
    );
    return '$_temp0';
  }

  @override
  String contactsOpenedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сегодня открыто $count',
      many: 'Сегодня открыто $count',
      few: 'Сегодня открыто $count',
      one: 'Сегодня открыт $count',
    );
    return '$_temp0';
  }

  @override
  String contactsOpenTenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count открытых',
      many: '$count открытых',
      few: '$count открытых',
      one: '$count открытый',
    );
    return '$_temp0';
  }

  @override
  String contactsLastTender(String date) {
    return 'Последний тендер: $date';
  }

  @override
  String contactsLastSeen(String date) {
    return 'последний $date';
  }

  @override
  String contactsUsed(String count) {
    return 'Открыто сегодня: $count';
  }

  @override
  String get contactsNoPosition => 'Должность не указана';

  @override
  String get contactsOpenOne => 'Открыть контакт';

  @override
  String get contactsOpenedBadge => 'Открыто';

  @override
  String get contactsOpenedEmpty => 'Сегодня вы ещё не открывали контакты.';

  @override
  String contactsOrganisations(String names) {
    return 'Организации: $names';
  }

  @override
  String get contactsBuyerProfile => 'Профиль организации';

  @override
  String get contactsSource =>
      'Этих лиц организации сами указывают в своих тендерах на etender.gov.az.';

  @override
  String get helpButton => 'Помощь с документами';

  @override
  String helpBody(String contact) {
    return 'Отправьте запрос — наш специалист свяжется с вами: $contact';
  }

  @override
  String get helpNote => 'Комментарий (необязательно)';

  @override
  String get helpNoteHint => 'С чем нужна помощь?';

  @override
  String get helpSend => 'Отправить запрос';

  @override
  String get helpSent => 'Запрос отправлен';

  @override
  String get followOn => 'Напоминания по тендеру включены';

  @override
  String get followOff => 'Напоминания отключены';

  @override
  String get savedAdded => 'Добавлено в избранное';

  @override
  String get savedRemoved => 'Удалено из избранного';

  @override
  String get notificationsTitle => 'Уведомления';

  @override
  String get markAllRead => 'Прочитано';

  @override
  String get tabTenders => 'Тендеры';

  @override
  String get tabSystem => 'Система';

  @override
  String get groupToday => 'СЕГОДНЯ';

  @override
  String get groupYesterday => 'ВЧЕРА';

  @override
  String get groupEarlier => 'РАНЕЕ';

  @override
  String get kickerNewTender => 'НОВЫЙ ТЕНДЕР!';

  @override
  String get kickerUrgent => 'СРОЧНО';

  @override
  String get kickerSubscription => 'ПОДПИСКА';

  @override
  String get kickerProfile => 'ПРОФИЛЬ';

  @override
  String get kickerChanged => 'СРОК ИЗМЕНЁН';

  @override
  String get kickerPlanEnding => 'ПАКЕТ ЗАКАНЧИВАЕТСЯ';

  @override
  String notifUrgentTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Завтра истекает срок $count отслеживаемых тендеров',
      many: 'Завтра истекает срок $count отслеживаемых тендеров',
      few: 'Завтра истекает срок $count отслеживаемых тендеров',
      one: 'Завтра истекает срок $count отслеживаемого тендера',
    );
    return '$_temp0';
  }

  @override
  String notifSubscriptionTitle(String plan) {
    return 'Тариф $plan активирован';
  }

  @override
  String planEndsOn(String date) {
    return 'Действует до $date';
  }

  @override
  String get notifProfileTitle => 'Ваш профиль одобрен нашими сотрудниками';

  @override
  String get notifProfileBody => 'Теперь вы можете выбрать категории';

  @override
  String deadlineAt(String date) {
    return 'Срок подачи: $date';
  }

  @override
  String get channelEmail => 'Email';

  @override
  String get channelWhatsapp => 'WhatsApp';

  @override
  String minutesAgo(int count) {
    return '$count мин';
  }

  @override
  String hoursAgo(int count) {
    return '$count ч';
  }

  @override
  String get emptyNotifications => 'Уведомлений пока нет';

  @override
  String get emptyNotificationsHint =>
      'Новые тендеры появятся здесь сразу после публикации';

  @override
  String get savedTitle => 'Избранное';

  @override
  String get savedEmpty => 'Нет избранных тендеров';

  @override
  String get savedEmptyHint =>
      'Нажмите на значок закладки в карточке тендера, чтобы сохранить его';

  @override
  String get watchedCategories => 'Отслеживаемые Категории';

  @override
  String planCategoryLimit(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'Можно выбрать до $limit категорий',
      many: 'Можно выбрать до $limit категорий',
      few: 'Можно выбрать до $limit категорий',
      one: 'Можно выбрать $limit категорию',
    );
    return '$_temp0';
  }

  @override
  String get unlimitedCategoriesHint =>
      'Можно выбрать неограниченное число категорий';

  @override
  String get categoriesTitle => 'Категории';

  @override
  String get unlimitedChoice => 'Без лимита →';

  @override
  String saveCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранить · $count категории',
      many: 'Сохранить · $count категорий',
      few: 'Сохранить · $count категории',
      one: 'Сохранить · $count категория',
    );
    return '$_temp0';
  }

  @override
  String get categoryLimitReached =>
      'Лимит вашего тарифа исчерпан. Для неограниченного выбора перейдите на тариф Корпоративный.';

  @override
  String get categoriesSaved => 'Категории сохранены';

  @override
  String get pricingTitle => 'Тарифы';

  @override
  String get pricingEyebrow => 'Прозрачные цены';

  @override
  String get pricingHeadline => 'Месячные и Годовые Тарифы';

  @override
  String get billingMonthly => 'Помесячно';

  @override
  String get billingYearly => 'За год';

  @override
  String get discountBadge => 'Скидка';

  @override
  String get mostPopular => 'САМЫЙ ПОПУЛЯРНЫЙ';

  @override
  String get planStarter => 'Стартовый';

  @override
  String get planPro => 'Профессиональный';

  @override
  String get planEnterprise => 'Корпоративный';

  @override
  String get planStarterDesc => 'ИП и небольшие компании';

  @override
  String get planProDesc => 'Средний бизнес и активные участники тендеров';

  @override
  String get planEnterpriseDesc => 'Крупные компании и тендерные отделы';

  @override
  String get perMonth => '/ мес';

  @override
  String get perYear => '/ год';

  @override
  String yearlyMonthlyEquivalent(String price) {
    return 'При оплате за год — $price ₼ в месяц';
  }

  @override
  String featEmailAddresses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count адреса для email-уведомлений',
      many: '$count адресов для email-уведомлений',
      few: '$count адреса для email-уведомлений',
      one: '$count адрес для email-уведомлений',
    );
    return '$_temp0';
  }

  @override
  String featTeamEmails(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count email-адреса для вашей команды',
      many: '$count email-адресов для вашей команды',
      few: '$count email-адреса для вашей команды',
      one: '$count email-адрес для вашей команды',
    );
    return '$_temp0';
  }

  @override
  String get featDailyCheck => 'Ежедневный непрерывный мониторинг';

  @override
  String featFastCheck(int minutes) {
    return 'Быстрая проверка каждые $minutes минут';
  }

  @override
  String get featUnlimitedEmails => 'Безлимитные email-уведомления';

  @override
  String featCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбор $count категорий',
      many: 'Выбор $count категорий',
      few: 'Выбор $count категорий',
      one: 'Выбор $count категории',
    );
    return '$_temp0';
  }

  @override
  String get featUnlimitedCategories => 'Безлимитный выбор категорий';

  @override
  String get featDirectLinks => 'Прямые ссылки на тендеры';

  @override
  String get featExport => 'Экспорт в Excel / CSV';

  @override
  String get featArchive => 'Архив тендеров (3000+ конкурсов)';

  @override
  String get featWhatsapp => 'Мгновенные уведомления WhatsApp + Email';

  @override
  String get featManager => 'Персональный менеджер и поддержка 24/7';

  @override
  String get subscribeMonthly => 'Подписаться на 1 месяц';

  @override
  String get subscribeYearly => 'Подписаться на 1 год';

  @override
  String get currentPlanBadge => 'Текущий тариф';

  @override
  String get paymentTitle => 'Оплата';

  @override
  String get periodMonthly => 'Помесячно';

  @override
  String get periodYearly => 'За год';

  @override
  String get summaryCategories => 'Категории';

  @override
  String get summaryChannel => 'Канал уведомлений';

  @override
  String get channelEmailUnlimited => 'Email · безлимит';

  @override
  String get channelEmailWhatsapp => 'Email + WhatsApp';

  @override
  String get channelEmailOnly => 'Email';

  @override
  String get paymentMethod => 'Способ оплаты';

  @override
  String get methodCard => 'Банковская карта';

  @override
  String get methodCardHint => 'Visa · Mastercard · 3D Secure';

  @override
  String get methodWallet => 'Баланс Portmanat';

  @override
  String get methodWalletHint => 'Оплата со счёта Portmanat';

  @override
  String get methodCode => 'Код Portmanat';

  @override
  String get methodCodeHint => 'Купленным платёжным кодом';

  @override
  String get paymentPending =>
      'Платёж ещё не подтверждён. Тариф включится сразу после подтверждения.';

  @override
  String get paymentStatusCompleted => 'Оплачено';

  @override
  String get paymentStatusPending => 'Ожидается';

  @override
  String get paymentStatusFailed => 'Не прошёл';

  @override
  String get priceRow => 'Стоимость тарифа';

  @override
  String get vatRow => 'НДС';

  @override
  String get vatIncluded => 'включён';

  @override
  String get totalRow => 'Итого к оплате';

  @override
  String payButton(String amount) {
    return 'Оплатить $amount ₼';
  }

  @override
  String get secure3d => 'Платёж защищён банком по технологии 3D Secure';

  @override
  String get paymentSuccess => 'Оплата прошла успешно. Ваш тариф активен!';

  @override
  String get errPaymentDeclined => 'Банк отклонил платёж';

  @override
  String get profileTitle => 'Личный Кабинет';

  @override
  String get currentPackage => 'ТЕКУЩИЙ ТАРИФ';

  @override
  String get packageActive => 'Активен';

  @override
  String planEndsShort(String date) {
    return 'до $date';
  }

  @override
  String daysUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Использовано $count дня',
      many: 'Использовано $count дней',
      few: 'Использовано $count дня',
      one: 'Использован $count день',
    );
    return '$_temp0';
  }

  @override
  String get upgradePlan => 'Повысить тариф';

  @override
  String get statNotifications => 'Уведомл.';

  @override
  String get statSaved => 'Избранное';

  @override
  String get statCategories => 'Категории';

  @override
  String get menuCategories => 'Отслеживаемые категории';

  @override
  String get menuChannels => 'Каналы уведомлений';

  @override
  String get pushSettingsTitle => 'Push-уведомления';

  @override
  String get pushSettingsHint =>
      'Выберите, какие уведомления приходят на телефон. Push приходят с 09:00 до 21:00: записанные ночью придут в 09:00. Отключённый вид не показывается и в списке уведомлений.';

  @override
  String get pushSettingsUnavailable => 'Push-уведомления скоро появятся.';

  @override
  String get pushPermissionHint =>
      'Если push не приходят, разрешите уведомления для Tender.az в настройках телефона.';

  @override
  String get pushView => 'Открыть';

  @override
  String get testEmailButton => 'Отправить проверочное письмо';

  @override
  String get testEmailSent => 'Проверочное письмо отправлено';

  @override
  String get menuPayments => 'История платежей';

  @override
  String get paymentsEmpty => 'Платежей пока нет';

  @override
  String get paymentsEmptyHint => 'Платежи появятся здесь после покупки тарифа';

  @override
  String get menuCompany => 'Данные компании';

  @override
  String get profileSaved => 'Данные сохранены';

  @override
  String get phoneCodeTitle => 'Подтвердите номер';

  @override
  String get phoneCodeSent => 'Отправили 6-значный код в SMS на номер:';

  @override
  String get codeConfirm => 'Подтвердить';

  @override
  String get emailCodeTitle => 'Подтвердите почту';

  @override
  String get emailCodeSent => 'Отправили 6-значный код письмом на адрес:';

  @override
  String get emailCodeSpam => 'Если письма нет, загляните в «Спам».';

  @override
  String get menuLanguage => 'Язык';

  @override
  String get menuTheme => 'Тема';

  @override
  String get menuFaq => 'Вопросы и ответы';

  @override
  String get menuLogout => 'Выйти';

  @override
  String get logoutConfirmTitle => 'Выйти из аккаунта?';

  @override
  String get logoutConfirm => 'Выйти';

  @override
  String voenLabel(String voen) {
    return 'ИНН $voen';
  }

  @override
  String get languageTitle => 'Выберите язык';

  @override
  String get themeTitle => 'Выберите тему';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get faqTitle => 'Вопросы и Ответы';

  @override
  String get faqSearchHint => 'Найдите свой вопрос...';

  @override
  String get faqHeadline => 'Часто Задаваемые Вопросы';

  @override
  String get faqTopicNotifications => 'Уведомления';

  @override
  String get faqTopicPayment => 'Оплата';

  @override
  String get faqTopicAccount => 'Аккаунт';

  @override
  String get faqTopicData => 'Данные';

  @override
  String get faqHelpTitle => 'Не нашли ответ?';

  @override
  String get faqHelpBody => 'Наша команда отвечает в течение 15 минут';

  @override
  String get faqWhatsapp => 'WhatsApp';

  @override
  String get faqEmail => 'Написать';

  @override
  String get faqEmpty => 'Ничего не найдено';

  @override
  String get errFullName => 'Укажите имя и фамилию';

  @override
  String moreCategories(int count) {
    return 'Ещё $count';
  }

  @override
  String get tenderNotFound => 'Тендер не найден';

  @override
  String paymentPeriodRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get intelTitle => 'Разведка рынка';

  @override
  String get pastTendersTitle => 'Прошедшие тендеры';

  @override
  String get competitorsTitle => 'Конкуренты';

  @override
  String get buyersTitle => 'Заказчики';

  @override
  String get analyticsTitle => 'Аналитика рынка';

  @override
  String intelFreeNote(int days) {
    return 'В бесплатном аккаунте видны результаты за последние $days дней. Вся история и отслеживание компаний — в платных тарифах.';
  }

  @override
  String get intelSource =>
      'Данные ежедневно собираются из открытых результатов портала etender.gov.az.';

  @override
  String get intelArchiveLoading =>
      'Архив результатов ещё заполняется. Загляните позже.';

  @override
  String get intelEmpty => 'Ничего не найдено';

  @override
  String get intelNoResults => 'За выбранный период результатов нет';

  @override
  String get intelNoResultsFree =>
      'Более ранние результаты доступны в платных тарифах.';

  @override
  String get periodAll => 'Весь период';

  @override
  String get periodYear => '12 месяцев';

  @override
  String get periodQuarter => '90 дней';

  @override
  String periodFree(int days) {
    return '$days дней';
  }

  @override
  String get pastCompleted => 'Завершённые';

  @override
  String get pastCancelled => 'Отменённые';

  @override
  String get pastSearchHint => 'Название тендера...';

  @override
  String get competitorSearchHint => 'Название компании...';

  @override
  String get buyerSearchHint => 'Организация или VÖEN...';

  @override
  String get winnerLabel => 'Победитель';

  @override
  String get buyerLabel => 'Заказчик';

  @override
  String get priceFrom => 'Мин. сумма, ₼';

  @override
  String get priceTo => 'Макс. сумма, ₼';

  @override
  String get dateRange => 'Период';

  @override
  String get dateRangeAny => 'Любая дата';

  @override
  String get minWins => 'Побед, не меньше';

  @override
  String get minPurchases => 'Закупок, не меньше';

  @override
  String get applyFilters => 'Показать';

  @override
  String get sortPriceDesc => 'Сумма: по убыванию';

  @override
  String get sortPriceAsc => 'Сумма: по возрастанию';

  @override
  String get sortSavings => 'Наибольшая экономия';

  @override
  String get sortTotal => 'Общая сумма';

  @override
  String get sortWins => 'Число побед';

  @override
  String get sortAverage => 'Средняя цена';

  @override
  String get sortLastWin => 'Последняя победа';

  @override
  String get sortName => 'Название (А–Я)';

  @override
  String get sortCompleted => 'Число завершённых';

  @override
  String get sortRate => 'Доля завершённых';

  @override
  String get sortLastResult => 'Последний результат';

  @override
  String winsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count победы',
      many: '$count побед',
      few: '$count победы',
      one: '$count победа',
    );
    return '$_temp0';
  }

  @override
  String buyersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count заказчика',
      many: '$count заказчиков',
      few: '$count заказчика',
      one: '$count заказчик',
    );
    return '$_temp0';
  }

  @override
  String suppliersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count поставщика',
      many: '$count поставщиков',
      few: '$count поставщика',
      one: '$count поставщик',
    );
    return '$_temp0';
  }

  @override
  String winnersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count победителя',
      many: '$count победителей',
      few: '$count победителя',
      one: '$count победитель',
    );
    return '$_temp0';
  }

  @override
  String companiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count компании',
      many: '$count компаний',
      few: '$count компании',
      one: '$count компания',
    );
    return '$_temp0';
  }

  @override
  String organisationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count организации',
      many: '$count организаций',
      few: '$count организации',
      one: '$count организация',
    );
    return '$_temp0';
  }

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count категории',
      many: '$count категорий',
      few: '$count категории',
      one: '$count категория',
    );
    return '$_temp0';
  }

  @override
  String lastWinOn(String date) {
    return 'Последняя победа: $date';
  }

  @override
  String lastResultOn(String date) {
    return 'Последний результат: $date';
  }

  @override
  String get kpiWinnersTotal => 'Сумма победителей';

  @override
  String get kpiWinnersAverage => 'Средняя цена победителя';

  @override
  String get kpiEstimateTotal => 'Общая смета';

  @override
  String get kpiEstimateAverage => 'Средняя смета';

  @override
  String get kpiVsEstimate => 'Разница со сметой';

  @override
  String kpiSaved(String amount) {
    return 'Экономия: $amount';
  }

  @override
  String kpiMedian(String amount) {
    return 'Медиана: $amount';
  }

  @override
  String kpiAverage(String amount) {
    return 'Среднее: $amount';
  }

  @override
  String get kpiWins => 'Победы';

  @override
  String get kpiPriceRange => 'Диапазон цен';

  @override
  String get kpiFirstWin => 'Первая победа';

  @override
  String get kpiCompleted => 'Завершено';

  @override
  String get kpiCancelled => 'Отменено';

  @override
  String get kpiContracts => 'Сумма договоров';

  @override
  String get kpiAverageContract => 'Средний договор';

  @override
  String get kpiSuppliers => 'Поставщики';

  @override
  String kpiTopShare(String percent) {
    return 'Доля крупнейшего $percent';
  }

  @override
  String get kpiCompletedTenders => 'Завершённые тендеры';

  @override
  String get kpiCancelledTenders => 'Отменённые тендеры';

  @override
  String kpiCancelShare(String percent) {
    return 'Доля отмен: $percent';
  }

  @override
  String diffOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'По $count тендерам',
      one: 'По $count тендеру',
    );
    return '$_temp0';
  }

  @override
  String get estimateUnknown => 'Смета неизвестна';

  @override
  String get followButton => 'Отслеживать';

  @override
  String get followingButton => 'Отслеживается';

  @override
  String get followedCompanies => 'Отслеживаемые компании';

  @override
  String get followedHint =>
      'Мы напишем вам, когда эти компании выиграют новый тендер.';

  @override
  String get followIntro =>
      'Отслеживайте компанию: сообщим по e-mail о её новых победах.';

  @override
  String get followAdded => 'Компания отслеживается';

  @override
  String get followRemoved => 'Отслеживание отключено';

  @override
  String aliasesNote(String names) {
    return 'Другие написания: $names';
  }

  @override
  String get voenUnknown => 'VÖEN пока неизвестен';

  @override
  String get chartMonthlyWins => 'Победы по месяцам';

  @override
  String get chartMonthlyPurchases => 'Закупки по месяцам';

  @override
  String get chartByDay => 'Завершённые тендеры по дням';

  @override
  String get chartByWeek => 'Завершённые тендеры по неделям';

  @override
  String get chartByMonth => 'Завершённые тендеры по месяцам';

  @override
  String get chartPartial => 'неполный период';

  @override
  String get chartTable => 'Показать таблицей';

  @override
  String get seasonTitle => 'Сезонность';

  @override
  String seasonHint(int from, int to) {
    return 'Средняя доля каждого месяца в году, $from–$to';
  }

  @override
  String seasonAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'в среднем $count тендера в год',
      many: 'в среднем $count тендеров в год',
      few: 'в среднем $count тендера в год',
      one: 'в среднем $count тендер в год',
    );
    return '$_temp0';
  }

  @override
  String get sectionPriceBuckets => 'Диапазоны цен';

  @override
  String get sectionTopBuyers => 'Основные заказчики';

  @override
  String get sectionSuppliers => 'Основные поставщики';

  @override
  String get sectionCancelReasons => 'Причины отмены';

  @override
  String get sectionRecentWins => 'Последние победы';

  @override
  String get sectionRecentResults => 'Последние результаты';

  @override
  String get sectionOpenTenders => 'Открытые тендеры';

  @override
  String get openTendersLocked =>
      'Список открытых тендеров доступен в платных тарифах.';

  @override
  String get sectionFields => 'По отраслям';

  @override
  String get sectionWinnerPrices => 'Диапазоны цен победителей';

  @override
  String get shareByCount => 'По числу';

  @override
  String get shareByAmount => 'По сумме';

  @override
  String unpricedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У $count тендеров цена победителя неизвестна, они не учтены.',
      one: 'У $count тендера цена победителя неизвестна, он не учтён.',
    );
    return '$_temp0';
  }

  @override
  String get sectionLargestBuyers => 'Крупнейшие заказчики';

  @override
  String get sectionTopWinners => 'Компании с наибольшими победами';

  @override
  String get allCategories => 'Все отрасли';

  @override
  String get showAll => 'Все';

  @override
  String valueMillion(String value) {
    return '$value млн';
  }

  @override
  String valueBillion(String value) {
    return '$value млрд';
  }

  @override
  String get plansTitle => 'Планы закупок';

  @override
  String get contractsTitle => 'Договоры';

  @override
  String get marketLoading => 'Данные ещё загружаются. Зайдите немного позже.';

  @override
  String get filterMine => 'Мои категории';

  @override
  String get amountUnknown => 'Сумма не указана';

  @override
  String get openTenderLink => 'Открыть тендер';

  @override
  String get plansTabAll => 'Планы';

  @override
  String get plansTabFollowed => 'Отслеживаемые';

  @override
  String get plansSearchHint => 'Закупка или организация...';

  @override
  String plansPlanned(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Планируется: $value закупки',
      many: 'Планируется: $value закупок',
      few: 'Планируется: $value закупки',
      one: 'Планируется: $value закупка',
    );
    return '$_temp0';
  }

  @override
  String plansInPlan(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В плане: $value закупки',
      many: 'В плане: $value закупок',
      few: 'В плане: $value закупки',
      one: 'В плане: $value закупка',
    );
    return '$_temp0';
  }

  @override
  String plansFollowing(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отслеживаются: $value закупки',
      many: 'Отслеживается: $value закупок',
      few: 'Отслеживаются: $value закупки',
      one: 'Отслеживается: $value закупка',
    );
    return '$_temp0';
  }

  @override
  String get plansByMonth => 'По месяцам';

  @override
  String get plansWholeYear => 'Весь год';

  @override
  String get plansTileMine => 'По моим категориям';

  @override
  String get plansTileOpen => 'Открыты для всех';

  @override
  String get plansTileToday => 'Добавлено сегодня';

  @override
  String get plansTileWeek => 'Добавлено за 7 дней';

  @override
  String get plansFreeNote =>
      'В бесплатном аккаунте видны только первые закупки. Все планы, поиск и отслеживание доступны в платных тарифах.';

  @override
  String get plansFollowedEmpty => 'Вы пока ничего не отслеживаете';

  @override
  String get plansFollowedHint =>
      'Нажмите на закладку у нужной закупки в плане.';

  @override
  String get planMethodOpenToAll => 'Открытые для всех способы';

  @override
  String get methodOpenLarge => 'Открытый тендер (>3 млн)';

  @override
  String get methodSingle => 'Закупка у одного источника';

  @override
  String get methodDirect => 'Прямой договор';

  @override
  String get methodOther => 'Другой способ';

  @override
  String get planAddedTitle => 'Добавлено в план';

  @override
  String get planAddedAny => 'За всё время';

  @override
  String get planSortMonth => 'По месяцам';

  @override
  String get planSortNewest => 'Сначала новые';

  @override
  String get planSortBuyer => 'По организациям';

  @override
  String get planStatePlanned => 'Планируется';

  @override
  String get planStateAdded => 'Новое';

  @override
  String get planStateLate => 'Ещё не объявлено';

  @override
  String get planStateAnnounced => 'Объявлено';

  @override
  String get planStateGone => 'Исключено из плана';

  @override
  String get planMonthUnknown => 'Месяц не указан';

  @override
  String planAddedOn(String date) {
    return 'Добавлено: $date';
  }

  @override
  String get planFollowed => 'Добавлено в отслеживаемые';

  @override
  String get planFollowedAlert =>
      'Отслеживается. Сообщим, когда объявят тендер.';

  @override
  String get historyTitle => 'Как закупали раньше';

  @override
  String get historyBought => 'Закупали раньше';

  @override
  String get historySimilar => 'Похожие закупки';

  @override
  String historyTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count раза',
      many: '$count раз',
      few: '$count раза',
      one: '$count раз',
    );
    return '$_temp0';
  }

  @override
  String get historyFirst => 'Впервые';

  @override
  String get historyPrices => 'Цена победителя';

  @override
  String get historyLeader => 'Побеждает чаще всех';

  @override
  String get historyNotSame =>
      'Такой же закупки не нашлось. Ниже только похожие.';

  @override
  String get historyNotSameFree =>
      'Такой же закупки не нашлось, есть только похожие.';

  @override
  String get historyNone =>
      'Ни такой же, ни похожей закупки у этого заказчика не нашлось.';

  @override
  String get historyLocked =>
      'Кто победил и по какой цене, видно в платных тарифах.';

  @override
  String historyAllTenders(int count) {
    return 'Все тендеры этого заказчика ($count)';
  }

  @override
  String get historyContract => 'Договор';

  @override
  String get contractsTabAll => 'Все договоры';

  @override
  String get contractsTabEnding => 'Скоро закончатся';

  @override
  String get contractsSearchHint => 'Название договора...';

  @override
  String contractsFreeNote(int days) {
    return 'В бесплатном аккаунте видны договоры за последние $days дней. Все договоры доступны в платных тарифах.';
  }

  @override
  String get contractsEndingFreeNote =>
      'В бесплатном аккаунте видны только первые договоры. Весь список, поиск и фильтры доступны в платных тарифах.';

  @override
  String get contractsTotal => 'Количество договоров';

  @override
  String get contractsSumNote => 'только в манатах';

  @override
  String contractsEndingFound(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'По $value договора возможен новый тендер',
      many: 'По $value договорам возможен новый тендер',
      few: 'По $value договорам возможен новый тендер',
      one: 'По $value договору возможен новый тендер',
    );
    return '$_temp0';
  }

  @override
  String contractsEndingHint(int days, String amount) {
    return 'Закончатся в ближайшие $days дней, каждый от $amount';
  }

  @override
  String contractsEndingHintAny(int days) {
    return 'Закончатся в ближайшие $days дней, любая сумма';
  }

  @override
  String get contractsMinTitle => 'Минимальная сумма';

  @override
  String get contractsMinLabel => 'Сумма, ₼';

  @override
  String get contractsMinHint =>
      'Договоры на меньшую сумму не показываются. Выбор сохраняется в аккаунте.';

  @override
  String get contractsLetter => 'Еженедельное письмо';

  @override
  String get contractsLetterHint =>
      'Каждый понедельник список придёт вам на почту.';

  @override
  String get contractsLetterOn => 'Письмо будет приходить по понедельникам';

  @override
  String get contractsLetterOff => 'Рассылка остановлена';

  @override
  String contractsCorrected(String text) {
    return 'Показано по запросу «$text»';
  }

  @override
  String get contractWithout => 'Без тендера';

  @override
  String get contractNameless => 'Название не указано';

  @override
  String get supplierLabel => 'Поставщик';

  @override
  String contractSigned(String date) {
    return 'Подписан: $date';
  }

  @override
  String contractEnds(String date) {
    return 'Заканчивается: $date';
  }

  @override
  String contractEnded(String date) {
    return 'Закончился: $date';
  }

  @override
  String contractDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count дня',
      many: 'Осталось $count дней',
      few: 'Осталось $count дня',
      one: 'Остался $count день',
      zero: 'Заканчивается сегодня',
    );
    return '$_temp0';
  }

  @override
  String get contractSortExpected => 'Сначала ближайшие';

  @override
  String get reasonAnnounced => 'Уже объявлен';

  @override
  String get reasonPlanned => 'Есть в плане';

  @override
  String get reasonRepeats => 'Закупают регулярно';

  @override
  String get reasonContinuous => 'Постоянная услуга';

  @override
  String get reasonOnce => 'Разовая закупка';

  @override
  String reasonDeadline(String date) {
    return 'Предложения до $date';
  }

  @override
  String get reasonContinuousText => 'Услуга нужна без перерыва';

  @override
  String get reasonOnceText => 'Признаков повторной закупки нет';

  @override
  String reasonExpected(String month) {
    return 'Новый тендер: $month';
  }

  @override
  String get reasonPlanLink => 'Открыть план';

  @override
  String get rhythmOften => 'несколько раз в год';

  @override
  String get rhythmYearly => 'каждый год';

  @override
  String get rhythmTwoYears => 'примерно раз в 2 года';

  @override
  String rhythmMonths(int count) {
    return 'примерно раз в $count мес.';
  }

  @override
  String get trialTitle => 'Бесплатные дни';

  @override
  String trialUntil(String date) {
    return 'Открыт Korporativ · до $date';
  }

  @override
  String get trialButton => 'Выбрать мой пакет';

  @override
  String get trialKept =>
      'Если оплатить сейчас, бесплатные дни не пропадут: оставшиеся прибавятся к пакету.';

  @override
  String get trialLimits =>
      'В бесплатные дни закрыты «Контакты» и скачивание файлов. Контакты откроются с любым пакетом, файлы с Pro и Korporativ.';

  @override
  String daysKept(String date) {
    return 'Оставшиеся дни не пропадут: пакет будет открыт до $date.';
  }

  @override
  String daysKeptMoney(
    String from,
    int left,
    String plan,
    int days,
    String date,
  ) {
    return 'От пакета $from осталось дней: $left, в $plan это дней: $days. Пакет будет открыт до $date.';
  }

  @override
  String payUntil(String date) {
    return 'Пакет будет открыт до $date.';
  }

  @override
  String get teamPlan => 'Пакетом управляет руководитель команды.';
}
