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
        'Yeni tenderlər mənə necə gəlir?',
        'Seçdiyiniz sahələrin yeni tenderləri **e-poçtunuza** gəlir, adətən saat 11:00 və 14:00-da. Yeni tender yoxdursa, məktub da olmur. Bütün paketlərdə belədir.',
      ),
      (
        'notifications',
        'Yalnız öz sahəm üzrə məktub ala bilərəmmi?',
        'Bəli. Kabinetdə sahənizi seçirsiniz və məktublar yalnız seçdiyiniz sahələr üzrə gəlir: **Starter** paketində 1, **Pro** paketində 3, **Korporativ** paketində bütün 10 sahə. Tətbiqdə isə bütün sahələrin tenderləri hər paketdə açıqdır.',
      ),
      (
        'account',
        'Qeydiyyatdan sonra nə olur?',
        'Nömrənizi və e-poçtunuzu təsdiqləyirsiniz, sonra biz profilinizi yoxlayırıq, adətən bir gün ərzində. Təsdiqdən sonra **7 gün pulsuz** istifadə edirsiniz, kart lazım deyil. Bu günlərdə fayl yükləmək və «Əlaqələr» bağlıdır. Sonra paketi özünüz seçirsiniz.',
      ),
      (
        'data',
        'Məlumatlar haradan götürülür?',
        'Dövlət tenderləri **etender.gov.az** portalından, özəl tenderlər açıq elanlardan toplanır. Dövlət tenderlərində portala keçid var.',
      ),
      (
        'payment',
        'Ödənişi necə edə bilərəm?',
        '**Bank kartı** ilə (Visa, Mastercard), **Portmanat** balansından və ya Portmanat kodu ilə. Kart məlumatları bankın səhifəsində yazılır. Pulsuz günlərdə ödəsəniz, qalan günlər itmir, paketə əlavə olunur.',
      ),
      (
        'payment',
        'Paket özü uzadılırmı?',
        'Xeyr. Paket avtomatik uzadılmır, kartdan təkrar pul tutulmur. Bir aylıq da, bir illik də ödəyə bilərsiniz. Müddət bitəndə davam etmək istəsəniz, özünüz ödəyirsiniz.',
      ),
    ],
    'en': [
      (
        'notifications',
        'How do new tenders reach me?',
        'New tenders in the fields you pick come by **e-mail**, usually at 11:00 and 14:00. No new tenders, no letter. It is the same in every plan.',
      ),
      (
        'notifications',
        'Can I get e-mails only for my field?',
        'Yes. You pick your fields in the account and the e-mails cover only them: 1 on **Starter**, 3 on **Pro**, all 10 on **Korporativ**. In the app, tenders of every field are open in every plan.',
      ),
      (
        'account',
        'What happens after I sign up?',
        'You confirm your number and e-mail, then we check your profile, usually within a day. After that you have **7 free days**, no card needed. File downloads and Contacts are closed in these days. Then you choose a plan yourself.',
      ),
      (
        'data',
        'Where does the data come from?',
        'Public tenders come from the **etender.gov.az** portal, private ones from open announcements. Public tenders link to the portal.',
      ),
      (
        'payment',
        'How can I pay?',
        'By **bank card** (Visa, Mastercard), from your **Portmanat** balance or with a Portmanat code. Card details are entered on the bank’s page. If you pay in the free days, the days left are added to the plan.',
      ),
      (
        'payment',
        'Does the plan renew itself?',
        'No. The plan does not renew itself and your card is not charged again. You can pay for a month or for a year. When the term ends, you decide whether to pay again.',
      ),
    ],
    'ru': [
      (
        'notifications',
        'Как приходят новые тендеры?',
        'Новые тендеры выбранных сфер приходят на **почту**, обычно в 11:00 и 14:00. Нет новых тендеров, нет и письма. Так в любом пакете.',
      ),
      (
        'notifications',
        'Можно получать письма только по своей сфере?',
        'Да. В кабинете вы выбираете сферы, и письма приходят только по ним: в **Starter** одна, в **Pro** три, в **Korporativ** все 10. А в приложении тендеры всех сфер открыты в любом пакете.',
      ),
      (
        'account',
        'Что будет после регистрации?',
        'Вы подтверждаете номер и почту, затем мы проверяем профиль, обычно в течение суток. После проверки у вас **7 бесплатных дней**, карта не нужна. В эти дни закрыты скачивание файлов и «Контакты». Потом вы сами выбираете пакет.',
      ),
      (
        'data',
        'Откуда берутся данные?',
        'Государственные тендеры собираем с портала **etender.gov.az**, частные из открытых объявлений. У государственных тендеров есть ссылка на портал.',
      ),
      (
        'payment',
        'Как можно оплатить?',
        '**Банковской картой** (Visa, Mastercard), с баланса **Portmanat** или кодом Portmanat. Данные карты вводятся на странице банка. Если оплатить в бесплатные дни, оставшиеся не пропадут, а прибавятся к пакету.',
      ),
      (
        'payment',
        'Продлевается ли пакет сам?',
        'Нет. Пакет сам не продлевается, с карты повторно не списывают. Можно оплатить и месяц, и год. Когда срок закончится, вы сами решите, платить ли дальше.',
      ),
    ],
  };
}
