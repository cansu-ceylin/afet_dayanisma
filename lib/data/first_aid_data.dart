import 'package:flutter/material.dart';

/// İlk yardım rehberi uygulamanın içine gömülüdür; internet gerektirmez.
class FirstAidTopic {
  final String title;
  final String summary;
  final IconData icon;
  final Color color;
  final List<String> steps;
  final List<String> donts;

  const FirstAidTopic({
    required this.title,
    required this.summary,
    required this.icon,
    required this.color,
    required this.steps,
    this.donts = const [],
  });
}

const firstAidTopics = <FirstAidTopic>[
  FirstAidTopic(
    title: 'Deprem anında',
    summary: 'Çök - Kapan - Tutun',
    icon: Icons.house_siding,
    color: Color(0xFFC62828),
    steps: [
      'ÇÖK: Hemen dizlerinin üzerine çök.',
      'KAPAN: Sağlam bir masanın altına gir ya da başını ve enseni kollarınla koru.',
      'TUTUN: Sarsıntı bitene kadar masanın ayağına sıkıca tutun.',
      'Pencere, cam, ayna ve devrilebilecek eşyalardan uzak dur.',
      'Sarsıntı bitince elektrik, su ve gaz vanalarını kapat; merdivenle çık.',
      'Dışarıdaysan binalardan, direklerden ve ağaçlardan uzak açık alana geç.',
      'Araçtaysan güvenli bir yerde dur, köprü ve tünellerden uzak bekle.',
    ],
    donts: [
      'Asansörü kullanma.',
      'Sarsıntı sırasında balkona ya da merdivene koşma.',
      'Pencereden atlama.',
    ],
  ),
  FirstAidTopic(
    title: 'Enkaz altında kaldıysan',
    summary: 'Sakin kal, enerjini koru, sesini duyur',
    icon: Icons.foundation,
    color: Color(0xFF4E342E),
    steps: [
      'Sakin olmaya çalış; yavaş ve düzenli nefes al.',
      'Ağzını ve burnunu bir kumaşla kapat, tozu soluma.',
      'Uygulamadaki DÜDÜK butonunu kullan ya da boruya/duvara düzenli aralıklarla vur.',
      'Bağırmak yerine ses çıkar: bağırmak enerjini ve oksijenini hızla tüketir.',
      'Telefonunun pilini koru: Afet modunu aç, gereksiz uygulamaları kapat.',
      'Durumunu "Enkaz altındayım" mesajı ile yakınlarına bildir.',
      'Kurtarma ekiplerinin sesini duyduğunda üç kez vurarak cevap ver.',
    ],
    donts: [
      'Kibrit, çakmak yakma; gaz kaçağı olabilir.',
      'Üzerindeki enkazı zorla itmeye çalışma, daha fazla çökme olabilir.',
    ],
  ),
  FirstAidTopic(
    title: 'Temel yaşam desteği (Kalp masajı)',
    summary: 'Bilinci kapalı ve nefes almıyorsa',
    icon: Icons.favorite,
    color: Color(0xFFD81B60),
    steps: [
      'Ortamın güvenli olduğundan emin ol.',
      'Omuzlarından hafifçe sarsarak "İyi misiniz?" diye seslen.',
      'Yanıt yoksa 112\'yi ara ya da birine arat.',
      'Baş-çene pozisyonu ver: Bir elin alnında, diğeri çenede; başı hafifçe geriye it.',
      '10 saniye boyunca bak, dinle, hisset: Normal nefes alıyor mu?',
      'Nefes yoksa: Elleri göğsün ortasına üst üste koy, kollar dik.',
      'Dakikada 100-120 hızla, 5-6 cm derinlikte 30 kez bas.',
      'Eğitimliysen 2 kez suni solunum yap; değilsen yalnızca kalp masajına devam et.',
      'Sağlık ekibi gelene ya da kişi nefes almaya başlayana kadar durma.',
    ],
  ),
  FirstAidTopic(
    title: 'Kanama',
    summary: 'Doğrudan baskı uygula',
    icon: Icons.water_drop,
    color: Color(0xFFB71C1C),
    steps: [
      'Mümkünse eldiven ya da poşetle elini koru.',
      'Yaranın üzerine temiz bir bezle doğrudan ve sıkıca bastır.',
      'Kırık yoksa kanayan bölgeyi kalp seviyesinden yukarı kaldır.',
      'Bez kanla ıslanırsa çıkarma, üzerine yeni bez ekleyip baskıya devam et.',
      'Kanama durunca bezi bandajla sabitle.',
      'Durmayan ağır uzuv kanamasında son çare olarak yaranın 5-7 cm üstüne turnike uygula ve saatini not et.',
    ],
    donts: [
      'Yaraya batmış cismi çıkarma; etrafını destekleyerek sabitle.',
      'Yaraya toz, kahve, tütün gibi şeyler koyma.',
    ],
  ),
  FirstAidTopic(
    title: 'Kırık ve çıkık',
    summary: 'Hareket ettirmeden sabitle',
    icon: Icons.accessibility_new,
    color: Color(0xFF5D4037),
    steps: [
      'Yaralı bölgeyi hareket ettirme, bulduğun şekilde bırak.',
      'Karton, tahta ya da dergi ile atel yap: Kırığın bir üst ve bir alt eklemini içine al.',
      'Atel ile uzuv arasına yumuşak bez koy, çok sıkı bağlama.',
      'Açık kırıkta yaranın üzerini temiz bezle ört.',
      'Parmak ucu renk ve ısısını kontrol et; morarırsa bağı gevşet.',
      'Boyun ya da bel yaralanması şüphesi varsa kişiyi kesinlikle hareket ettirme.',
    ],
    donts: ['Kırığı ya da çıkığı yerine oturtmaya çalışma.'],
  ),
  FirstAidTopic(
    title: 'Ezilme (Crush) yaralanması',
    summary: 'Uzun süre enkaz altında kalanlar',
    icon: Icons.back_hand,
    color: Color(0xFF37474F),
    steps: [
      'Uzun süre sıkışmış kişinin çıkarılması mümkünse sağlık ekibi eşliğinde yapılmalı.',
      'Hemen 112\'ye ya da kurtarma ekibine bildir.',
      'Bilinci açık ve yutabiliyorsa küçük yudumlarla su ver.',
      'Kişiyi battaniye ile sıcak tut.',
      'Kurtarıldıktan sonra iyi görünse bile mutlaka hastaneye ulaştır.',
    ],
    donts: [
      'Ezilen bölgeye masaj yapma, sıcak uygulama yapma.',
      'Kişiyi "iyiyim" dese bile sağlık kontrolü olmadan bırakma.',
    ],
  ),
  FirstAidTopic(
    title: 'Yanık',
    summary: 'En az 10 dakika serin su',
    icon: Icons.local_fire_department,
    color: Color(0xFFE65100),
    steps: [
      'Yanan bölgeyi en az 10-20 dakika serin akan suyun altında tut.',
      'Şişme olmadan önce yüzük, saat gibi takıları çıkar.',
      'Yanığı temiz, nemli bir bezle gevşekçe ört.',
      'Geniş, yüzde ya da elde olan yanıklarda 112\'yi ara.',
    ],
    donts: [
      'Buz, diş macunu, yoğurt, salça sürme.',
      'Su toplamış kabarcıkları patlatma.',
      'Yanığa yapışmış giysiyi çekip çıkarma.',
    ],
  ),
  FirstAidTopic(
    title: 'Bilinç kaybı (Derlenme pozisyonu)',
    summary: 'Nefes alıyor ama yanıt vermiyorsa',
    icon: Icons.airline_seat_flat,
    color: Color(0xFF1565C0),
    steps: [
      'Nefes aldığından emin ol.',
      'Yanına diz çök, yakın kolunu dik açıyla yukarı koy.',
      'Uzak kolunu göğsünün üzerinden geçirip elinin sırtını yanağına yasla.',
      'Uzak dizini büküp kişiyi kendine doğru yan çevir.',
      'Başını hafif geriye eğerek ağzın açık kalmasını sağla.',
      'Sağlık ekibi gelene kadar nefesini kontrol etmeye devam et.',
    ],
    donts: ['Omurga yaralanması şüphesi varsa çevirmeden önce yardım bekle.'],
  ),
  FirstAidTopic(
    title: 'Şok',
    summary: 'Soluk, soğuk ter, hızlı nabız',
    icon: Icons.monitor_heart,
    color: Color(0xFF6A1B9A),
    steps: [
      'Kişiyi sırtüstü yatır.',
      'Bacak yaralanması yoksa bacaklarını 30 cm kadar yukarı kaldır.',
      'Üzerini battaniye ile örterek sıcak tut.',
      'Varsa kanamayı durdur ve 112\'yi ara.',
      'Sürekli konuşarak sakinleştir, solunumunu takip et.',
    ],
    donts: ['Yiyecek ya da içecek verme.'],
  ),
  FirstAidTopic(
    title: 'Soğuk çarpması (Hipotermi)',
    summary: 'Titreme, uyuşukluk, konuşma bozukluğu',
    icon: Icons.ac_unit,
    color: Color(0xFF0277BD),
    steps: [
      'Kişiyi rüzgârdan ve soğuktan korunaklı bir yere al.',
      'Islak giysileri çıkar, kuru giysi ve battaniye ile sar.',
      'Önce gövdeyi (göğüs, boyun, kasık) ısıt.',
      'Bilinci açıksa ılık ve şekerli içecek ver.',
    ],
    donts: [
      'Alkol verme.',
      'Kol ve bacakları ovma, sıcak suya sokma.',
    ],
  ),
  FirstAidTopic(
    title: 'Boğulma (Soluk yolu tıkanması)',
    summary: 'Konuşamıyor, öksüremiyorsa',
    icon: Icons.sick,
    color: Color(0xFF00695C),
    steps: [
      'Öksürebiliyorsa öksürmeye teşvik et.',
      'Öksüremiyorsa öne eğ, kürek kemiklerinin arasına 5 kez sertçe vur.',
      'Geçmezse arkasına geç, yumruğunu göbeğin üstüne koy ve 5 kez içeri-yukarı bastır (Heimlich).',
      'Sırt vuruşu ve karın basısını sırayla tekrarla.',
      'Bilinci kaybolursa 112\'yi ara ve kalp masajına başla.',
    ],
  ),
  FirstAidTopic(
    title: 'Göze toz / cisim kaçması',
    summary: 'Bol temiz su ile yıka',
    icon: Icons.visibility,
    color: Color(0xFF455A64),
    steps: [
      'Gözü ovuşturma.',
      'Bol temiz su ile içten dışa doğru yıka.',
      'Batmış cisim varsa çıkarmaya çalışma, iki gözü de kapatıp sağlık ekibine ulaş.',
    ],
  ),
  FirstAidTopic(
    title: 'Psikolojik ilk yardım',
    summary: 'Sakinleştir, dinle, yalnız bırakma',
    icon: Icons.psychology,
    color: Color(0xFF2E7D32),
    steps: [
      'Kişiyi güvenli ve sakin bir alana al.',
      'Kendini tanıt, sakin ve yavaş konuş.',
      'Zorlamadan dinle; anlatmak istemezse ısrar etme.',
      'Su, battaniye gibi temel ihtiyaçlarını karşılamaya yardım et.',
      'Çocukları ailelerinden ayırma, onlara basit ve doğru bilgi ver.',
      'Yakınlarına ulaşmasına yardımcı ol.',
    ],
  ),
];
