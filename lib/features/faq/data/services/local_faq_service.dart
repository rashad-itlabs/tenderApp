import '../models/faq_item_model.dart';
import 'faq_service.dart';

/// Mətnlər tətbiqin içindədir: serverdə FAQ API-si yoxdur.
class LocalFaqService implements FaqService {
  const LocalFaqService();

  @override
  Future<List<FaqItemModel>> fetchFaq(String languageCode) async {
    final data = _content[languageCode] ?? _content['az']!;
    return [
      for (var i = 0; i < data.length; i++)
        FaqItemModel(id: 'faq_$i', topic: data[i].$1, question: data[i].$2, answer: data[i].$3),
    ];
  }

  static const _content = <String, List<(String, String, String)>>{
    'az': [
      (
        'notifications',
        'Bildirişlər hansı kanalla çatdırılır?',
        'Bütün paketlərdə yeni elan edilmiş tenderlər anında qeydiyyat zamanı göstərdiyiniz **E-poçt** ünvanınıza detallı şəkildə göndərilir. Korporativ paketdə isə əlavə olaraq **WhatsApp** üzərindən də bildiriş təqdim olunur.',
      ),
      (
        'notifications',
        'Yalnız mənim sahəm üzrə tenderləri ala bilərəmmi?',
        'Bəli! Şəxsi kabinetinizdə fəaliyyət kateqoriyalarınızı seçirsiniz (Başlanğıc paketdə 1, Peşəkar paketdə 3, Korporativ paketdə limitsiz) və sistem yalnız seçdiyiniz kateqoriyalar üzrə bildiriş göndərir.',
      ),
      (
        'account',
        'Qeydiyyatdan sonra hesab necə aktivləşir?',
        'SMS və e-poçt təsdiqindən sonra əməkdaşlarımız profilinizi yoxlayıb təsdiqləyir. Bundan sonra seçdiyiniz paket üçün ödəniş edərək xidməti aktivləşdirirsiniz.',
      ),
      (
        'data',
        'Məlumatlar haradan götürülür?',
        'Bütün tender məlumatları **Dövlət Satınalmalarının Vahid İnternet Portalından** (etender.gov.az) avtomatik toplanır. Hər tenderdə rəsmi portala birbaşa keçid olur.',
      ),
      (
        'payment',
        'Ödənişi necə edə bilərəm?',
        'Ödənişi **bank kartı** ilə (Visa, Mastercard), **Portmanat** hesabınızın balansından və ya Portmanat ödəniş kodu ilə edə bilərsiniz. Kart məlumatları bankın təhlükəsiz səhifəsində daxil edilir.',
      ),
      (
        'payment',
        'Abunəliyi necə ləğv edə bilərəm?',
        'Abunəlik avtomatik yenilənmir. Müddət bitdikdə yeni ödəniş etməsəniz, bildirişlər dayandırılır.',
      ),
    ],
    'en': [
      (
        'notifications',
        'Which channels are alerts sent through?',
        'On every plan, newly published tenders are sent instantly and in detail to the **Email** address you registered with. The Corporate plan also delivers alerts via **WhatsApp**.',
      ),
      (
        'notifications',
        'Can I receive tenders only for my field?',
        'Yes! In your account you pick the categories you work in (1 on Starter, 3 on Professional, unlimited on Corporate), and you only get alerts for those categories.',
      ),
      (
        'account',
        'How is my account activated after sign-up?',
        'After SMS and email confirmation our team reviews and approves your profile. You then activate the service by paying for the plan you chose.',
      ),
      (
        'data',
        'Where does the data come from?',
        'All tender data is collected automatically from the **Unified State Procurement Portal** (etender.gov.az). Every tender links directly to the official portal.',
      ),
      (
        'payment',
        'How can I pay?',
        'You can pay by **bank card** (Visa, Mastercard), from your **Portmanat** balance or with a Portmanat payment code. Card details are entered on the bank’s secure page.',
      ),
      (
        'payment',
        'How do I cancel my subscription?',
        'Subscriptions do not renew automatically. If you do not pay again when the term ends, alerts simply stop.',
      ),
    ],
    'ru': [
      (
        'notifications',
        'По каким каналам приходят уведомления?',
        'На всех тарифах новые тендеры сразу и подробно отправляются на **Email**, указанный при регистрации. На тарифе Корпоративный уведомления дополнительно приходят в **WhatsApp**.',
      ),
      (
        'notifications',
        'Можно ли получать тендеры только по моей сфере?',
        'Да! В личном кабинете вы выбираете свои категории (1 на Стартовом, 3 на Профессиональном, без ограничений на Корпоративном), и уведомления приходят только по ним.',
      ),
      (
        'account',
        'Как активируется аккаунт после регистрации?',
        'После подтверждения SMS и email наши сотрудники проверяют и одобряют профиль. Затем вы активируете сервис, оплатив выбранный тариф.',
      ),
      (
        'data',
        'Откуда берутся данные?',
        'Все данные о тендерах автоматически собираются с **Единого интернет-портала госзакупок** (etender.gov.az). У каждого тендера есть прямая ссылка на официальный портал.',
      ),
      (
        'payment',
        'Как можно оплатить?',
        'Оплатить можно **банковской картой** (Visa, Mastercard), с баланса **Portmanat** или платёжным кодом Portmanat. Данные карты вводятся на защищённой странице банка.',
      ),
      (
        'payment',
        'Как отменить подписку?',
        'Подписка не продлевается автоматически. Если по окончании срока не оплатить снова, уведомления просто прекратятся.',
      ),
    ],
  };
}
