// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Tender.az';

  @override
  String get appTagline => 'SMART TENDER MONITORING';

  @override
  String get liveIntegration => '24/7 live integration with etender.gov.az';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonError => 'Something went wrong. Please try again later.';

  @override
  String get commonNetworkError =>
      'Could not reach the server. Check your connection.';

  @override
  String get errSessionExpired =>
      'Your session has expired. Please log in again.';

  @override
  String get errSubscriptionRequired => 'This section requires an active plan.';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonOk => 'Got it';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonReset => 'Reset';

  @override
  String get commonAll => 'All';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonChange => 'Change';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonNext => 'Next';

  @override
  String get commonComingSoon => 'This feature is coming soon';

  @override
  String get commonLinkCopied => 'Link copied';

  @override
  String get navHome => 'Home';

  @override
  String get navTenders => 'Tenders';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navNotifications => 'Alerts';

  @override
  String get navSaved => 'Saved';

  @override
  String get navProfile => 'Account';

  @override
  String get onbEyebrow1 => '24/7 integration with etender.gov.az';

  @override
  String get onbTitle1 => 'Be the First to Win';

  @override
  String get onbHighlight1 => 'Public Procurement Deals';

  @override
  String get onbBody1 =>
      'Get instant Email and WhatsApp alerts the moment matching tenders are published.';

  @override
  String get onbEyebrow2 => 'Category filter';

  @override
  String get onbTitle2 => 'Track Only the Tenders';

  @override
  String get onbHighlight2 => 'That Matter to You';

  @override
  String get onbBody2 =>
      'Pick the categories that fit your business — the system watches the rest.';

  @override
  String get onbEyebrow3 => 'Instant alerts';

  @override
  String get onbTitle3 => 'Never Miss a';

  @override
  String get onbHighlight3 => 'Submission Deadline';

  @override
  String get onbBody3 =>
      'Urgent tenders, official document links and countdowns — all in one app.';

  @override
  String get onbStart => 'Get started';

  @override
  String get onbHaveAccount => 'I have an account ·';

  @override
  String get onbLogin => 'Log in';

  @override
  String get statActiveTenders => 'Active tenders';

  @override
  String get statAlertSpeedValue => '< 15 min';

  @override
  String get statAlertSpeed => 'Alert speed';

  @override
  String get statOfficialData => 'Official data';

  @override
  String get artLiveTenders => 'Live Tenders';

  @override
  String get artNotifTitle => 'Tender.az Alert';

  @override
  String get artNotifMeta => 'Email • Now';

  @override
  String get artNewTender => 'NEW TENDER!';

  @override
  String get artOfficialPortal => 'Official State Portal';

  @override
  String get artSampleTender => 'Capital repair works in Sumgayit';

  @override
  String get artSampleOrg => 'Entity: Executive Authority';

  @override
  String get artUrgent => '2 days left';

  @override
  String get authTabLogin => 'Log in';

  @override
  String get authTabRegister => 'Sign up';

  @override
  String get loginTitle => 'Log In to Your Account';

  @override
  String get loginSubtitle =>
      'Access your public procurement monitoring dashboard';

  @override
  String get fieldEmail => 'Email address';

  @override
  String get fieldPassword => 'Password';

  @override
  String get emailHint => 'ali@company.az';

  @override
  String get passwordHint => 'At least 8 characters';

  @override
  String get loginPasswordHint => 'Your password';

  @override
  String get rememberMe => 'Remember me';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get loginButton => 'Log In';

  @override
  String get orDivider => 'or';

  @override
  String get loginWithSms => 'Log in with SMS code';

  @override
  String get noAccount => 'Don\'t have an account?';

  @override
  String get registerLink => 'Sign up';

  @override
  String get secureNote => 'Your data is protected with SSL encryption';

  @override
  String get errRequired => 'This field is required';

  @override
  String get errEmailInvalid => 'Enter a valid email address';

  @override
  String get errPasswordShort => 'Password must be at least 8 characters';

  @override
  String get errVoenInvalid => 'Tax ID (VÖEN) must be 10 digits';

  @override
  String get errVoenNotChecked => 'Check the Tax ID first';

  @override
  String get errVoenNotFound => 'No company found for this Tax ID';

  @override
  String get errPhoneInvalid => 'Enter a valid mobile number';

  @override
  String get errInvalidCredentials => 'Wrong email or password';

  @override
  String get registerTitle => 'Sign Up';

  @override
  String get stepInfo => 'Details';

  @override
  String get stepVerify => 'Verify';

  @override
  String get stepPayment => 'Payment';

  @override
  String get fieldFullName => 'Full name';

  @override
  String get fullNameHint => 'Rashad Aliyev';

  @override
  String get fieldVoen => 'Tax ID (VÖEN, 10 digits)';

  @override
  String get voenHint => '1402715001';

  @override
  String get voenCheck => 'Check';

  @override
  String get fieldCompany => 'Company / Organization';

  @override
  String get fieldCompanyHint => '(auto from Tax ID)';

  @override
  String get companyPlaceholder =>
      'Filled in automatically after the Tax ID check';

  @override
  String get autoBadge => 'Auto';

  @override
  String get fieldPhone => 'Mobile number (SMS OTP)';

  @override
  String get phoneHint => '(50) 123-45-67';

  @override
  String get pwWeak => 'Weak password';

  @override
  String get pwMedium => 'Fair password';

  @override
  String get pwStrong => 'Strong password';

  @override
  String get registerNoteTitle => 'Official Tax ID and 2-step verification';

  @override
  String get registerNoteBody =>
      'Your Tax ID is checked against the tax database in real time, followed by SMS and email confirmation.';

  @override
  String get registerButton => 'Sign Up';

  @override
  String get verifyTitle => 'Verify Account';

  @override
  String get verifyStatus => 'Verification status';

  @override
  String verifyProgress(int done, int total) {
    return '$done / $total completed';
  }

  @override
  String get smsCardTitle => 'Mobile number (SMS OTP)';

  @override
  String get emailCardTitle => 'Email address';

  @override
  String get statusPending => 'Pending';

  @override
  String get statusVerified => 'Verified';

  @override
  String get otpHint => 'Enter the 6-digit code sent to your phone';

  @override
  String otpValidFor(String time) {
    return 'Code is valid for $time';
  }

  @override
  String get otpExpired => 'The code has expired';

  @override
  String get otpInvalid => 'Wrong code, please check again';

  @override
  String get otpAttempts => 'Too many wrong attempts. Request a new code.';

  @override
  String get resend => 'Resend';

  @override
  String resendIn(String time) {
    return 'Resend ($time)';
  }

  @override
  String get confirmSms => 'Confirm SMS Code';

  @override
  String get resendEmail => 'Resend';

  @override
  String get checkStatus => 'Check status';

  @override
  String get codeSent => 'A new code has been sent';

  @override
  String get emailSent => 'Confirmation email sent';

  @override
  String get emailStillPending => 'Email is not confirmed yet';

  @override
  String get verifyInfo =>
      'Once both steps are done, our team reviews your profile (usually within 1 business hour).';

  @override
  String get verifyContinue => 'Continue';

  @override
  String get approvalPendingTitle => 'Your profile is under review';

  @override
  String get approvalPendingBody =>
      'Your e-mail and phone are confirmed. You can log in once our team has reviewed your profile — we will e-mail you the result.';

  @override
  String get welcomeBack => 'Welcome back,';

  @override
  String get searchHint => 'Tender title, entity, Tax ID or No...';

  @override
  String get statActive => 'Active';

  @override
  String get statNewToday => 'New today';

  @override
  String get statUrgent => 'Urgent';

  @override
  String planPackage(String plan) {
    return '$plan plan';
  }

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get myCategories => 'My categories';

  @override
  String get recommendedTenders => 'Latest Tenders for You';

  @override
  String get noSubscription => 'No active plan';

  @override
  String get noSubscriptionHint => 'Choose a plan to start receiving alerts';

  @override
  String get choosePlan => 'Choose plan';

  @override
  String get lockedTitle => 'An active plan is required';

  @override
  String get lockedBody =>
      'Tender lists and details are available with an active plan.';

  @override
  String get noCategoriesYet => 'You haven\'t selected any categories yet';

  @override
  String get addCategories => 'Add categories';

  @override
  String get estimatedBudget => 'Estimated budget';

  @override
  String get deadline => 'Deadline';

  @override
  String get budgetUnknown => 'Not disclosed';

  @override
  String daysShort(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get liveTenders => 'Live Tenders';

  @override
  String syncedAgo(int minutes) {
    return 'Synced with etender.gov.az · $minutes min ago';
  }

  @override
  String get tenderSearchHint => 'Search tenders...';

  @override
  String get foundLabel => 'Found:';

  @override
  String tenderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tenders',
      one: '1 tender',
    );
    return '$_temp0';
  }

  @override
  String get quickActive => 'Active';

  @override
  String get quickLast3 => 'Last 3 days';

  @override
  String get quickToday => 'Today';

  @override
  String get quickLast7 => 'Last 7 days';

  @override
  String get quickWithBudget => 'With budget';

  @override
  String get sortTitle => 'Sort by';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortEndingSoon => 'Ending soonest';

  @override
  String get sortBudgetDesc => 'Budget (high to low)';

  @override
  String get sortBudgetAsc => 'Budget (low to high)';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get emptyTenders => 'No tenders found';

  @override
  String get emptyTendersHint => 'Try changing the filters';

  @override
  String get filtersTitle => 'Filters';

  @override
  String get filterCategory => 'Category';

  @override
  String filterSelected(int count) {
    return '$count selected';
  }

  @override
  String get filterPublished => 'Published';

  @override
  String get periodToday => 'Today';

  @override
  String get periodLast3 => 'Last 3 days';

  @override
  String get periodLast7 => 'Last 7 days';

  @override
  String get periodLast30 => 'Last 30 days';

  @override
  String get filterStatus => 'Status';

  @override
  String get statusActiveOnly => 'Active only';

  @override
  String get statusUrgent3 => 'Urgent (ends in 3 days)';

  @override
  String get statusEnding7 => 'Ends within 7 days';

  @override
  String get statusExpiredFilter => 'Expired';

  @override
  String get filterBudget => 'Estimated budget';

  @override
  String get filterType => 'Procurement type';

  @override
  String showResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Show $count tenders',
      one: 'Show 1 tender',
    );
    return '$_temp0';
  }

  @override
  String get typeOpen => 'Open tender';

  @override
  String get typeOpenTwoStage => 'Open tender (two-stage)';

  @override
  String get typeQuotation => 'Request for quotations';

  @override
  String get typeProposals => 'Request for proposals';

  @override
  String get typePrivate => 'Private procurement';

  @override
  String get catConstruction => 'Construction & Repair';

  @override
  String get catIt => 'IT & Software';

  @override
  String get catMedical => 'Medical & Pharmacy';

  @override
  String get catTransport => 'Transport & Spare Parts';

  @override
  String get catFood => 'Food & Agriculture';

  @override
  String get catFurniture => 'Furniture, Stationery & Supplies';

  @override
  String get catSecurity => 'Security & Safety';

  @override
  String get catEnergy => 'Energy & Utilities';

  @override
  String get catServices => 'Services & Consulting';

  @override
  String get catOther => 'Other Goods & Services';

  @override
  String tenderNumber(String id) {
    return 'Tender #$id';
  }

  @override
  String get statusActive => 'Active';

  @override
  String get statusUrgent => 'Urgent';

  @override
  String get statusExpired => 'Closed';

  @override
  String get procuringEntity => 'Procuring entity';

  @override
  String get timeLeftTitle => 'Time left to apply';

  @override
  String get unitDays => 'd';

  @override
  String get unitHours => 'h';

  @override
  String get unitMinutes => 'min';

  @override
  String get deadlinePassed => 'The submission deadline has passed';

  @override
  String get publishedAt => 'Published';

  @override
  String get openingAt => 'Bid opening';

  @override
  String get procurementType => 'Procurement type';

  @override
  String get documents => 'Tender documents';

  @override
  String filesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get openOnPortal => 'Open on official portal';

  @override
  String get openSource => 'Open source page';

  @override
  String get tenderDescription => 'Description';

  @override
  String get showMore => 'Show more';

  @override
  String get showLess => 'Show less';

  @override
  String sourceCredit(String credit) {
    return 'Source: $credit';
  }

  @override
  String get documentNumber => 'Document No.';

  @override
  String get viewFee => 'Viewing fee';

  @override
  String get participationFee => 'Participation fee';

  @override
  String get lotsTitle => 'Lots';

  @override
  String moreLots(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more lots on the official portal',
      one: '1 more lot on the official portal',
    );
    return '$_temp0';
  }

  @override
  String get contactsTitle => 'Contacts';

  @override
  String contactsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people are responsible for the purchase',
      one: '1 person is responsible for the purchase',
    );
    return '$_temp0';
  }

  @override
  String get contactsHint =>
      'Name, position, phone and email open with one tap.';

  @override
  String contactsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You can open $count more organisations today.',
      one: 'You can open 1 more organisation today.',
    );
    return '$_temp0';
  }

  @override
  String get contactsOpenedToday =>
      'You opened them today; viewing again does not use your limit.';

  @override
  String get contactsOpen => 'Show contacts';

  @override
  String get contactsView => 'View contacts';

  @override
  String phoneExtension(String number) {
    return 'ext. $number';
  }

  @override
  String get contactsSection => 'Contacts';

  @override
  String get contactsTabOrganisations => 'Organisations';

  @override
  String get contactsTabPeople => 'People';

  @override
  String get contactsTabBetween => 'Intermediaries';

  @override
  String get contactsTabOpened => 'Opened today';

  @override
  String get contactsBetween => 'Intermediary';

  @override
  String get contactsBetweenHint =>
      'People named in the tenders of three or more organisations.';

  @override
  String get contactsWithOpen => 'Has an open tender';

  @override
  String get contactsNew => 'New in the last 90 days';

  @override
  String get contactsActivity => 'Activity';

  @override
  String get contactsActiveQuarter => 'Had a tender in the last 3 months';

  @override
  String get contactsActiveYear => 'Had a tender in the last 12 months';

  @override
  String get contactsSortActive => 'Most active';

  @override
  String get contactsSortOpen => 'Most open tenders';

  @override
  String get contactsSortRecent => 'Latest tender';

  @override
  String peopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String contactsBetweenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count intermediaries',
      one: '1 intermediary',
    );
    return '$_temp0';
  }

  @override
  String contactsOpenedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opened today',
      one: '1 opened today',
    );
    return '$_temp0';
  }

  @override
  String contactsOpenTenders(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open',
    );
    return '$_temp0';
  }

  @override
  String contactsLastTender(String date) {
    return 'Latest tender: $date';
  }

  @override
  String contactsLastSeen(String date) {
    return 'latest $date';
  }

  @override
  String contactsUsed(String count) {
    return 'Opened today: $count';
  }

  @override
  String get contactsNoPosition => 'Position not given';

  @override
  String get contactsOpenOne => 'Show contact';

  @override
  String get contactsOpenedBadge => 'Opened';

  @override
  String get contactsOpenedEmpty => 'You have not opened any contacts today.';

  @override
  String contactsOrganisations(String names) {
    return 'Organisations: $names';
  }

  @override
  String get contactsBuyerProfile => 'View the organisation\'s profile';

  @override
  String get contactsSource =>
      'The organisations name these people themselves in their tenders on etender.gov.az.';

  @override
  String get helpButton => 'Help with documents';

  @override
  String helpBody(String contact) {
    return 'Send a request and our specialist will contact you: $contact';
  }

  @override
  String get helpNote => 'Note (optional)';

  @override
  String get helpNoteHint => 'What do you need help with?';

  @override
  String get helpSend => 'Send request';

  @override
  String get helpSent => 'Your request has been sent';

  @override
  String get followOn => 'Reminders for this tender are on';

  @override
  String get followOff => 'Reminders turned off';

  @override
  String get savedAdded => 'Added to saved';

  @override
  String get savedRemoved => 'Removed from saved';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get markAllRead => 'Mark read';

  @override
  String get tabTenders => 'Tenders';

  @override
  String get tabSystem => 'System';

  @override
  String get groupToday => 'TODAY';

  @override
  String get groupYesterday => 'YESTERDAY';

  @override
  String get groupEarlier => 'EARLIER';

  @override
  String get kickerNewTender => 'NEW TENDER!';

  @override
  String get kickerUrgent => 'URGENT';

  @override
  String get kickerSubscription => 'SUBSCRIPTION';

  @override
  String get kickerProfile => 'PROFILE';

  @override
  String get kickerChanged => 'DATE CHANGED';

  @override
  String get kickerPlanEnding => 'PLAN ENDING';

  @override
  String notifUrgentTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tenders you follow close tomorrow',
      one: '1 tender you follow closes tomorrow',
    );
    return '$_temp0';
  }

  @override
  String notifSubscriptionTitle(String plan) {
    return 'Your $plan plan is now active';
  }

  @override
  String planEndsOn(String date) {
    return 'Valid until $date';
  }

  @override
  String get notifProfileTitle => 'Your profile has been approved by our team';

  @override
  String get notifProfileBody => 'You can now select categories';

  @override
  String deadlineAt(String date) {
    return 'Deadline: $date';
  }

  @override
  String get channelEmail => 'Email';

  @override
  String get channelWhatsapp => 'WhatsApp';

  @override
  String minutesAgo(int count) {
    return '$count min';
  }

  @override
  String hoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hrs',
      one: '1 hr',
    );
    return '$_temp0';
  }

  @override
  String get emptyNotifications => 'No notifications yet';

  @override
  String get emptyNotificationsHint =>
      'New tenders will appear here as soon as they are published';

  @override
  String get savedTitle => 'Saved';

  @override
  String get savedEmpty => 'No saved tenders';

  @override
  String get savedEmptyHint =>
      'Tap the bookmark icon on a tender card to save it';

  @override
  String get watchedCategories => 'Watched Categories';

  @override
  String planCategoryLimit(int limit) {
    String _temp0 = intl.Intl.pluralLogic(
      limit,
      locale: localeName,
      other: 'You can select up to $limit categories',
      one: 'You can select 1 category',
    );
    return '$_temp0';
  }

  @override
  String get unlimitedCategoriesHint => 'You can select unlimited categories';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get unlimitedChoice => 'Unlimited →';

  @override
  String saveCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save · $count categories',
      one: 'Save · 1 category',
    );
    return '$_temp0';
  }

  @override
  String get categoryLimitReached =>
      'You\'ve reached your plan\'s limit. Upgrade to Corporate for unlimited categories.';

  @override
  String get categoriesSaved => 'Categories saved';

  @override
  String get pricingTitle => 'Subscription Plans';

  @override
  String get pricingEyebrow => 'Transparent pricing';

  @override
  String get pricingHeadline => 'Monthly and Yearly Subscription Plans';

  @override
  String get billingMonthly => 'Monthly';

  @override
  String get billingYearly => 'Yearly';

  @override
  String get discountBadge => 'Save';

  @override
  String get mostPopular => 'MOST POPULAR';

  @override
  String get planStarter => 'Starter';

  @override
  String get planPro => 'Professional';

  @override
  String get planEnterprise => 'Corporate';

  @override
  String get planStarterDesc => 'Sole traders and small companies';

  @override
  String get planProDesc => 'Mid-sized businesses and active bidders';

  @override
  String get planEnterpriseDesc => 'Large companies and tender departments';

  @override
  String get perMonth => '/ mo';

  @override
  String get perYear => '/ yr';

  @override
  String yearlyMonthlyEquivalent(String price) {
    return 'Billed yearly it\'s $price ₼ per month';
  }

  @override
  String featEmailAddresses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count email alert addresses',
      one: '1 email alert address',
    );
    return '$_temp0';
  }

  @override
  String featTeamEmails(int count) {
    return '$count email addresses for your team';
  }

  @override
  String get featDailyCheck => 'Continuous daily monitoring';

  @override
  String featFastCheck(int minutes) {
    return 'Fast check every $minutes minutes';
  }

  @override
  String get featUnlimitedEmails => 'Unlimited email alerts';

  @override
  String featCategories(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String get featUnlimitedCategories => 'Unlimited categories';

  @override
  String get featDirectLinks => 'Direct links to tenders';

  @override
  String get featExport => 'Excel / CSV export';

  @override
  String get featArchive => 'Tender history archive (3000+ tenders)';

  @override
  String get featWhatsapp => 'Instant WhatsApp + Email alerts';

  @override
  String get featManager => 'Personal manager and 24/7 support';

  @override
  String get subscribeMonthly => 'Subscribe for 1 month';

  @override
  String get subscribeYearly => 'Subscribe for 1 year';

  @override
  String get currentPlanBadge => 'Current plan';

  @override
  String get paymentTitle => 'Payment';

  @override
  String get periodMonthly => 'Monthly';

  @override
  String get periodYearly => 'Yearly';

  @override
  String get summaryCategories => 'Categories';

  @override
  String get summaryChannel => 'Alert channel';

  @override
  String get channelEmailUnlimited => 'Email · unlimited';

  @override
  String get channelEmailWhatsapp => 'Email + WhatsApp';

  @override
  String get channelEmailOnly => 'Email';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get methodCard => 'Bank card';

  @override
  String get methodCardHint => 'Visa · Mastercard · 3D Secure';

  @override
  String get methodWallet => 'Portmanat balance';

  @override
  String get methodWalletHint => 'Pay from your Portmanat account';

  @override
  String get methodCode => 'Portmanat code';

  @override
  String get methodCodeHint => 'With a prepaid payment code';

  @override
  String get paymentPending =>
      'The payment is not confirmed yet. Your plan will start as soon as it is.';

  @override
  String get paymentStatusCompleted => 'Paid';

  @override
  String get paymentStatusPending => 'Pending';

  @override
  String get paymentStatusFailed => 'Failed';

  @override
  String get priceRow => 'Plan price';

  @override
  String get vatRow => 'VAT';

  @override
  String get vatIncluded => 'included';

  @override
  String get totalRow => 'Total due';

  @override
  String payButton(String amount) {
    return 'Pay $amount ₼';
  }

  @override
  String get secure3d => 'Payment is protected by the bank with 3D Secure';

  @override
  String get paymentSuccess => 'Payment successful. Your plan is active!';

  @override
  String get errPaymentDeclined => 'The payment was declined by the bank';

  @override
  String get profileTitle => 'My Account';

  @override
  String get currentPackage => 'CURRENT PLAN';

  @override
  String get packageActive => 'Active';

  @override
  String planEndsShort(String date) {
    return 'until $date';
  }

  @override
  String daysUsed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days used',
      one: '1 day used',
    );
    return '$_temp0';
  }

  @override
  String get upgradePlan => 'Upgrade plan';

  @override
  String get statNotifications => 'Alerts';

  @override
  String get statSaved => 'Saved';

  @override
  String get statCategories => 'Categories';

  @override
  String get menuCategories => 'Watched categories';

  @override
  String get menuChannels => 'Alert channels';

  @override
  String get pushSettingsTitle => 'Push notifications';

  @override
  String get pushSettingsHint =>
      'Choose which notifications reach your phone. Pushes arrive between 09:00 and 21:00: those written at night arrive at 09:00. A kind you switch off is not shown in the notifications list either.';

  @override
  String get pushSettingsUnavailable => 'Push notifications are coming soon.';

  @override
  String get pushPermissionHint =>
      'If pushes do not arrive, allow notifications for Tender.az in your phone\'s settings.';

  @override
  String get pushView => 'View';

  @override
  String get testEmailButton => 'Send a test e-mail';

  @override
  String get testEmailSent => 'Test e-mail sent';

  @override
  String get menuPayments => 'Payment history';

  @override
  String get paymentsEmpty => 'No payments yet';

  @override
  String get paymentsEmptyHint =>
      'Payments will appear here once you buy a plan';

  @override
  String get menuCompany => 'Company details';

  @override
  String get profileSaved => 'Your details have been saved';

  @override
  String get phoneCodeTitle => 'Confirm your number';

  @override
  String get phoneCodeSent => 'We sent a 6-digit code by SMS to:';

  @override
  String get codeConfirm => 'Confirm';

  @override
  String get emailCodeTitle => 'Confirm your e-mail';

  @override
  String get emailCodeSent => 'We sent a 6-digit code by e-mail to:';

  @override
  String get emailCodeSpam => 'No letter? Look in the Spam folder.';

  @override
  String get menuLanguage => 'Language';

  @override
  String get menuTheme => 'Theme';

  @override
  String get menuFaq => 'FAQ';

  @override
  String get menuLogout => 'Log out';

  @override
  String get logoutConfirmTitle => 'Log out of your account?';

  @override
  String get logoutConfirm => 'Log out';

  @override
  String voenLabel(String voen) {
    return 'Tax ID $voen';
  }

  @override
  String get languageTitle => 'Choose language';

  @override
  String get themeTitle => 'Choose theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqSearchHint => 'Search your question...';

  @override
  String get faqHeadline => 'Frequently Asked Questions';

  @override
  String get faqTopicNotifications => 'Alerts';

  @override
  String get faqTopicPayment => 'Payment';

  @override
  String get faqTopicAccount => 'Account';

  @override
  String get faqTopicData => 'Data';

  @override
  String get faqHelpTitle => 'Didn\'t find an answer?';

  @override
  String get faqHelpBody => 'Our team replies within 15 minutes';

  @override
  String get faqWhatsapp => 'WhatsApp';

  @override
  String get faqEmail => 'Send email';

  @override
  String get faqEmpty => 'Nothing found';

  @override
  String get errFullName => 'Enter your first and last name';

  @override
  String moreCategories(int count) {
    return '+$count more';
  }

  @override
  String get tenderNotFound => 'Tender not found';

  @override
  String paymentPeriodRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get intelTitle => 'Market intelligence';

  @override
  String get pastTendersTitle => 'Past tenders';

  @override
  String get competitorsTitle => 'Competitors';

  @override
  String get buyersTitle => 'Buyers';

  @override
  String get analyticsTitle => 'Market analytics';

  @override
  String intelFreeNote(int days) {
    return 'A free account shows the last $days days of results. The full history and company tracking come with a paid plan.';
  }

  @override
  String get intelSource =>
      'Data is collected daily from the public results on etender.gov.az.';

  @override
  String get intelArchiveLoading =>
      'The results archive is still being filled. Please check back later.';

  @override
  String get intelEmpty => 'Nothing found';

  @override
  String get intelNoResults => 'No results for the selected period';

  @override
  String get intelNoResultsFree =>
      'Earlier results are available with a paid plan.';

  @override
  String get periodAll => 'All time';

  @override
  String get periodYear => '12 months';

  @override
  String get periodQuarter => '90 days';

  @override
  String periodFree(int days) {
    return '$days days';
  }

  @override
  String get pastCompleted => 'Completed';

  @override
  String get pastCancelled => 'Cancelled';

  @override
  String get pastSearchHint => 'Tender name...';

  @override
  String get competitorSearchHint => 'Company name...';

  @override
  String get buyerSearchHint => 'Organisation name or VÖEN...';

  @override
  String get winnerLabel => 'Winner';

  @override
  String get buyerLabel => 'Buyer';

  @override
  String get priceFrom => 'Min. amount, ₼';

  @override
  String get priceTo => 'Max. amount, ₼';

  @override
  String get dateRange => 'Date range';

  @override
  String get dateRangeAny => 'Any date';

  @override
  String get minWins => 'Wins, at least';

  @override
  String get minPurchases => 'Purchases, at least';

  @override
  String get applyFilters => 'Show';

  @override
  String get sortPriceDesc => 'Amount: high to low';

  @override
  String get sortPriceAsc => 'Amount: low to high';

  @override
  String get sortSavings => 'Biggest saving';

  @override
  String get sortTotal => 'Total amount';

  @override
  String get sortWins => 'Number of wins';

  @override
  String get sortAverage => 'Average price';

  @override
  String get sortLastWin => 'Latest win';

  @override
  String get sortName => 'Name (A–Z)';

  @override
  String get sortCompleted => 'Number completed';

  @override
  String get sortRate => 'Completion rate';

  @override
  String get sortLastResult => 'Latest result';

  @override
  String winsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wins',
      one: '1 win',
    );
    return '$_temp0';
  }

  @override
  String buyersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count buyers',
      one: '1 buyer',
    );
    return '$_temp0';
  }

  @override
  String suppliersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count suppliers',
      one: '1 supplier',
    );
    return '$_temp0';
  }

  @override
  String winnersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count winners',
      one: '1 winner',
    );
    return '$_temp0';
  }

  @override
  String companiesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count companies',
      one: '1 company',
    );
    return '$_temp0';
  }

  @override
  String organisationsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count organisations',
      one: '1 organisation',
    );
    return '$_temp0';
  }

  @override
  String categoriesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count categories',
      one: '1 category',
    );
    return '$_temp0';
  }

  @override
  String lastWinOn(String date) {
    return 'Latest win: $date';
  }

  @override
  String lastResultOn(String date) {
    return 'Latest result: $date';
  }

  @override
  String get kpiWinnersTotal => 'Winners’ total';

  @override
  String get kpiWinnersAverage => 'Average winning price';

  @override
  String get kpiEstimateTotal => 'Total estimate';

  @override
  String get kpiEstimateAverage => 'Average estimate';

  @override
  String get kpiVsEstimate => 'Against the estimate';

  @override
  String kpiSaved(String amount) {
    return 'Saved: $amount';
  }

  @override
  String kpiMedian(String amount) {
    return 'Median: $amount';
  }

  @override
  String kpiAverage(String amount) {
    return 'Average: $amount';
  }

  @override
  String get kpiWins => 'Wins';

  @override
  String get kpiPriceRange => 'Price range';

  @override
  String get kpiFirstWin => 'First win';

  @override
  String get kpiCompleted => 'Completed';

  @override
  String get kpiCancelled => 'Cancelled';

  @override
  String get kpiContracts => 'Contract total';

  @override
  String get kpiAverageContract => 'Average contract';

  @override
  String get kpiSuppliers => 'Suppliers';

  @override
  String kpiTopShare(String percent) {
    return 'Largest has $percent';
  }

  @override
  String get kpiCompletedTenders => 'Completed tenders';

  @override
  String get kpiCancelledTenders => 'Cancelled tenders';

  @override
  String kpiCancelShare(String percent) {
    return 'Cancelled share: $percent';
  }

  @override
  String diffOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Over $count tenders',
      one: 'Over 1 tender',
    );
    return '$_temp0';
  }

  @override
  String get estimateUnknown => 'Estimate unknown';

  @override
  String get followButton => 'Follow';

  @override
  String get followingButton => 'Following';

  @override
  String get followedCompanies => 'Companies you follow';

  @override
  String get followedHint =>
      'We e-mail you when these companies win a new tender.';

  @override
  String get followIntro =>
      'Follow a company and we will e-mail you when it wins a new tender.';

  @override
  String get followAdded => 'You now follow this company';

  @override
  String get followRemoved => 'You no longer follow this company';

  @override
  String aliasesNote(String names) {
    return 'Also written as: $names';
  }

  @override
  String get voenUnknown => 'VÖEN not known yet';

  @override
  String get chartMonthlyWins => 'Wins by month';

  @override
  String get chartMonthlyPurchases => 'Purchases by month';

  @override
  String get chartByDay => 'Completed tenders by day';

  @override
  String get chartByWeek => 'Completed tenders by week';

  @override
  String get chartByMonth => 'Completed tenders by month';

  @override
  String get chartPartial => 'partial period';

  @override
  String get chartTable => 'Show as a table';

  @override
  String get seasonTitle => 'Seasonality';

  @override
  String seasonHint(int from, int to) {
    return 'Average share of each month in a year, $from–$to';
  }

  @override
  String seasonAverage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tenders a year on average',
      one: '1 tender a year on average',
    );
    return '$_temp0';
  }

  @override
  String get sectionPriceBuckets => 'Price ranges';

  @override
  String get sectionTopBuyers => 'Main buyers';

  @override
  String get sectionSuppliers => 'Main suppliers';

  @override
  String get sectionCancelReasons => 'Cancellation reasons';

  @override
  String get sectionRecentWins => 'Latest wins';

  @override
  String get sectionRecentResults => 'Latest results';

  @override
  String get sectionOpenTenders => 'Open tenders';

  @override
  String get openTendersLocked =>
      'The list of open tenders comes with a paid plan.';

  @override
  String get sectionFields => 'By category';

  @override
  String get sectionWinnerPrices => 'Winning price ranges';

  @override
  String get shareByCount => 'By count';

  @override
  String get shareByAmount => 'By amount';

  @override
  String unpricedNote(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tenders have no known winning price and are left out.',
      one: '1 tender has no known winning price and is left out.',
    );
    return '$_temp0';
  }

  @override
  String get sectionLargestBuyers => 'Largest buyers';

  @override
  String get sectionTopWinners => 'Top winning companies';

  @override
  String get allCategories => 'All categories';

  @override
  String get showAll => 'See all';

  @override
  String valueMillion(String value) {
    return '${value}M';
  }

  @override
  String valueBillion(String value) {
    return '${value}B';
  }

  @override
  String get plansTitle => 'Procurement plans';

  @override
  String get contractsTitle => 'Contracts';

  @override
  String get marketLoading =>
      'The data is still loading. Please check back a little later.';

  @override
  String get filterMine => 'My categories';

  @override
  String get amountUnknown => 'Amount not given';

  @override
  String get openTenderLink => 'View tender';

  @override
  String get plansTabAll => 'Plans';

  @override
  String get plansTabFollowed => 'Following';

  @override
  String get plansSearchHint => 'Purchase or organisation...';

  @override
  String plansPlanned(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Planned: $value purchases',
      one: 'Planned: $value purchase',
    );
    return '$_temp0';
  }

  @override
  String plansInPlan(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In the plan: $value purchases',
      one: 'In the plan: $value purchase',
    );
    return '$_temp0';
  }

  @override
  String plansFollowing(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Following: $value purchases',
      one: 'Following: $value purchase',
    );
    return '$_temp0';
  }

  @override
  String get plansByMonth => 'By month';

  @override
  String get plansWholeYear => 'Whole year';

  @override
  String get plansTileMine => 'In my categories';

  @override
  String get plansTileOpen => 'Open to everyone';

  @override
  String get plansTileToday => 'Added today';

  @override
  String get plansTileWeek => 'Added in the last 7 days';

  @override
  String get plansFreeNote =>
      'A free account shows only the first purchases. All plans, search and following come with the paid plans.';

  @override
  String get plansFollowedEmpty => 'You are not following anything yet';

  @override
  String get plansFollowedHint => 'Tap the bookmark on a purchase you need.';

  @override
  String get planMethodOpenToAll => 'Methods open to everyone';

  @override
  String get methodOpenLarge => 'Open tender (>3 million)';

  @override
  String get methodSingle => 'Single-source purchase';

  @override
  String get methodDirect => 'Direct contract';

  @override
  String get methodOther => 'Other method';

  @override
  String get planAddedTitle => 'Added to the plan';

  @override
  String get planAddedAny => 'Any time';

  @override
  String get planSortMonth => 'By month';

  @override
  String get planSortNewest => 'Newest first';

  @override
  String get planSortBuyer => 'By organisation';

  @override
  String get planStatePlanned => 'Planned';

  @override
  String get planStateAdded => 'New';

  @override
  String get planStateLate => 'Not announced yet';

  @override
  String get planStateAnnounced => 'Announced';

  @override
  String get planStateGone => 'Removed from the plan';

  @override
  String get planMonthUnknown => 'Month not given';

  @override
  String planAddedOn(String date) {
    return 'Added: $date';
  }

  @override
  String get planFollowed => 'Added to your followed purchases';

  @override
  String get planFollowedAlert =>
      'Following. We will tell you when the tender is announced.';

  @override
  String get historyTitle => 'Past purchases';

  @override
  String get historyBought => 'Bought before';

  @override
  String get historySimilar => 'Similar purchases';

  @override
  String historyTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '$count time',
    );
    return '$_temp0';
  }

  @override
  String get historyFirst => 'First time';

  @override
  String get historyPrices => 'Winning price';

  @override
  String get historyLeader => 'Wins most often';

  @override
  String get historyNotSame =>
      'The same purchase was not found. Those below are only similar.';

  @override
  String get historyNotSameFree =>
      'The same purchase was not found, only similar ones.';

  @override
  String get historyNone =>
      'Neither the same nor a similar purchase by this buyer was found.';

  @override
  String get historyLocked =>
      'Who won and at what price is shown in the paid plans.';

  @override
  String historyAllTenders(int count) {
    return 'All tenders of this buyer ($count)';
  }

  @override
  String get historyContract => 'Contract';

  @override
  String get contractsTabAll => 'All contracts';

  @override
  String get contractsTabEnding => 'Ending soon';

  @override
  String get contractsSearchHint => 'Contract name...';

  @override
  String contractsFreeNote(int days) {
    return 'A free account shows the contracts of the last $days days. All of them come with the paid plans.';
  }

  @override
  String get contractsEndingFreeNote =>
      'A free account shows only the first contracts. The whole list, search and filters come with the paid plans.';

  @override
  String get contractsTotal => 'Number of contracts';

  @override
  String get contractsSumNote => 'manat contracts only';

  @override
  String contractsEndingFound(int count, String value) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$value contracts may lead to a new tender',
      one: '$value contract may lead to a new tender',
    );
    return '$_temp0';
  }

  @override
  String contractsEndingHint(int days, String amount) {
    return 'Ending in the next $days days, each from $amount';
  }

  @override
  String contractsEndingHintAny(int days) {
    return 'Ending in the next $days days, any amount';
  }

  @override
  String get contractsMinTitle => 'Minimum amount';

  @override
  String get contractsMinLabel => 'Amount, ₼';

  @override
  String get contractsMinHint =>
      'Smaller contracts are not shown. The choice is kept in your account.';

  @override
  String get contractsLetter => 'Weekly letter';

  @override
  String get contractsLetterHint =>
      'The list comes to your e-mail every Monday.';

  @override
  String get contractsLetterOn => 'The letter will come every Monday';

  @override
  String get contractsLetterOff => 'The letter is stopped';

  @override
  String contractsCorrected(String text) {
    return 'Showing results for “$text”';
  }

  @override
  String get contractWithout => 'Without a tender';

  @override
  String get contractNameless => 'Name not given';

  @override
  String get supplierLabel => 'Supplier';

  @override
  String contractSigned(String date) {
    return 'Signed: $date';
  }

  @override
  String contractEnds(String date) {
    return 'Ends: $date';
  }

  @override
  String contractEnded(String date) {
    return 'Ended: $date';
  }

  @override
  String contractDaysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '$count day left',
      zero: 'Ends today',
    );
    return '$_temp0';
  }

  @override
  String get contractSortExpected => 'Expected soonest';

  @override
  String get reasonAnnounced => 'Already announced';

  @override
  String get reasonPlanned => 'In the plan';

  @override
  String get reasonRepeats => 'Bought repeatedly';

  @override
  String get reasonContinuous => 'Continuous service';

  @override
  String get reasonOnce => 'One-off';

  @override
  String reasonDeadline(String date) {
    return 'Bids until $date';
  }

  @override
  String get reasonContinuousText => 'The service runs without a break';

  @override
  String get reasonOnceText => 'No sign that it will be bought again';

  @override
  String reasonExpected(String month) {
    return 'New tender: $month';
  }

  @override
  String get reasonPlanLink => 'View plan';

  @override
  String get rhythmOften => 'several times a year';

  @override
  String get rhythmYearly => 'every year';

  @override
  String get rhythmTwoYears => 'about every 2 years';

  @override
  String rhythmMonths(int count) {
    return 'about every $count months';
  }

  @override
  String get trialTitle => 'Free days';

  @override
  String trialUntil(String date) {
    return 'Korporativ is open · until $date';
  }

  @override
  String get trialButton => 'Choose my plan';

  @override
  String get trialKept =>
      'Pay now and your free days are not lost: the days left are added to the plan.';

  @override
  String get trialLimits =>
      'Contacts and file downloads are closed in the free days. Contacts open with any plan, files with Pro and Korporativ.';

  @override
  String daysKept(String date) {
    return 'Your days left are not lost: the plan will be open until $date.';
  }

  @override
  String daysKeptMoney(
    String from,
    int left,
    String plan,
    int days,
    String date,
  ) {
    return 'Days left of $from: $left, in $plan that is $days. The plan will be open until $date.';
  }

  @override
  String payUntil(String date) {
    return 'The plan will be open until $date.';
  }

  @override
  String get teamPlan => 'Your team leader manages the plan.';
}
