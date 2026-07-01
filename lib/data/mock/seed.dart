import '../../domain/models/models.dart';

/// Builds a Trae text-to-image URL for a given prompt. The image is generated
/// on-demand the first time it's requested, then cached by cached_network_image.
String traeImage(String prompt, {String size = 'landscape_16_9'}) {
  return 'https://trae-api-cn.mchost.guru/api/ide/v1/text_to_image'
      '?prompt=${Uri.encodeComponent(prompt)}'
      '&image_size=$size';
}

const Duration kMockLatency = Duration(milliseconds: 450);

final List<Service> _salonServices = [
  Service(id: 's1', name: 'قص وتصفيف شعر', durationMin: 45, price: 80, icon: '✂', description: 'قص احترافي وتصفيف يناسب وجهك.'),
  Service(id: 's2', name: 'صبغة شعر', durationMin: 90, price: 180, icon: '🎨', description: 'صبغة عصرية بألوان ثابتة.'),
  Service(id: 's3', name: 'علاج وبروتين', durationMin: 120, price: 250, icon: '💧', description: 'ترطيب عميق وفرده بالبروتين.'),
];

final List<Service> _barberServices = [
  Service(id: 'b1', name: 'حلاقة رجالية', durationMin: 30, price: 45, icon: '💈', description: 'قصة كلاسيكية مع تشذيب اللحية.'),
  Service(id: 'b2', name: 'قص أطفال', durationMin: 25, price: 35, icon: '🧒', description: 'قصة مريحة للأطفال.'),
];

final List<Service> _dentalServices = [
  Service(id: 'd1', name: 'فحص وتنظيف الأسنان', durationMin: 45, price: 150, icon: '🦷', description: 'فحص شامل وتنظيف بالأولتراساوند.'),
  Service(id: 'd2', name: 'حشو تجميلي', durationMin: 60, price: 300, icon: '✨', description: 'حشو ضوئي بلون الأسنان.'),
  Service(id: 'd3', name: 'تبييض الأسنان', durationMin: 75, price: 500, icon: '🌟', description: 'تبييض احترافي بنتائج فورية.'),
];

final List<Service> _generalServices = [
  Service(id: 'g1', name: 'استشارة طبية', durationMin: 30, price: 120, icon: '🩺', description: 'استشارة مع طبيب عام.'),
  Service(id: 'g2', name: 'فحص شامل', durationMin: 60, price: 220, icon: '📋', description: 'فحص دوري شامل.'),
];

final List<Service> _spaServices = [
  Service(id: 'sp1', name: 'مساج سويدي', durationMin: 60, price: 200, icon: '💆', description: 'مساج استرخاء لكامل الجسم.'),
  Service(id: 'sp2', name: 'جلسة عناية بالوجه', durationMin: 50, price: 160, icon: '🌸', description: 'تنظيف وترطيب عميق للبشرة.'),
  Service(id: 'sp3', name: 'حمام مغربي', durationMin: 90, price: 240, icon: '🧖', description: 'تنظيف وتقشير تقليدي.'),
];

final List<Service> _craftsmanServices = [
  Service(id: 'c1', name: 'صيانة سباكة', durationMin: 60, price: 100, icon: '🔧', description: 'كشف وإصلاح تسريبات.'),
  Service(id: 'c2', name: 'تركيب أثاث', durationMin: 90, price: 130, icon: '🪚', description: 'تجميع وتركيب الأثاث المنزلي.'),
];

List<ServiceProvider> seedProviders() {
  return [
    ServiceProvider(
      id: 'p1',
      name: 'صالون لمسة أناقة',
      category: 'salon',
      rating: 4.8,
      reviewsCount: 312,
      coverUrl: traeImage('elegant hair salon interior, bright minimalist, warm lighting, professional photography'),
      gallery: [
        traeImage('elegant hair salon styling station, mirror, plants, bright'),
        traeImage('hair salon products shelf, premium, clean minimal'),
        traeImage('salon waiting area, cozy, modern, warm light'),
      ],
      bio: 'صالون نسائي عصري بخبرة تتجاوز عشر سنوات، يقدم خدمات تجميل متكاملة بأيدي مختصات.',
      distanceKm: 1.2,
      location: 'حي النخيل',
    ),
    ServiceProvider(
      id: 'p2',
      name: 'حلاقة الرجال المتميزة',
      category: 'salon',
      rating: 4.7,
      reviewsCount: 198,
      coverUrl: traeImage('vintage barbershop interior, leather chairs, warm lighting, professional photography'),
      gallery: [
        traeImage('barbershop classic chair and mirror, vintage wood'),
        traeImage('barber tools layout, scissors razors, clean'),
      ],
      bio: 'حلاقة رجالية كلاسيكية بلمسة عصرية، بيئة مريحة وخدمة دقيقة.',
      distanceKm: 2.4,
      location: 'شارع الأمير',
    ),
    ServiceProvider(
      id: 'p3',
      name: 'مركز الابتسامة لطب الأسنان',
      category: 'dental',
      rating: 4.9,
      reviewsCount: 524,
      coverUrl: traeImage('clean modern dental clinic reception, bright, professional medical photography'),
      gallery: [
        traeImage('dental clinic treatment chair room, modern, clean'),
        traeImage('dental clinic sterilization room, hygienic, modern'),
        traeImage('dental clinic lobby, calm, plants, professional'),
      ],
      bio: 'مركز أسنان متخصص بأحدث الأجهزة وفريق من استشاريي طب وتجميل الأسنان.',
      distanceKm: 0.8,
      location: 'برج الطب',
    ),
    ServiceProvider(
      id: 'p4',
      name: 'عيادة الشفاء العامة',
      category: 'general',
      rating: 4.6,
      reviewsCount: 287,
      coverUrl: traeImage('modern medical clinic interior, clean bright, professional healthcare photography'),
      gallery: [
        traeImage('doctor consultation room, modern, clean, soft light'),
        traeImage('clinic reception desk, welcoming, bright'),
      ],
      bio: 'عيادة عامة تقدم استشارات طب الأسرة والفحوصات الدورية بمواعيد مرنة.',
      distanceKm: 3.1,
      location: 'حي الصحة',
    ),
    ServiceProvider(
      id: 'p5',
      name: 'منتجع السكينة للسبا',
      category: 'spa',
      rating: 4.9,
      reviewsCount: 412,
      coverUrl: traeImage('luxury spa treatment room, calm zen atmosphere, candles, professional photography'),
      gallery: [
        traeImage('spa relaxation room, soft towels, candles, zen'),
        traeImage('spa massage table, warm light, plants, serene'),
        traeImage('spa indoor pool, calm water, ambient lighting'),
        traeImage('spa herbal tea corner, minimalist, cozy'),
      ],
      bio: 'ملاذ هادئ للاسترخاء والعناية، جلسات مساج وعناية بالبشرة بمنتجات طبيعية.',
      distanceKm: 4.5,
      location: 'ضاحية الورد',
    ),
    ServiceProvider(
      id: 'p6',
      name: 'مركز النقاء الطبيعي',
      category: 'spa',
      rating: 4.7,
      reviewsCount: 156,
      coverUrl: traeImage('serene spa relaxation area, soft lighting, minimalist natural materials, professional photography'),
      gallery: [
        traeImage('spa facial treatment room, clean, natural light'),
        traeImage('spa sauna room, wood, warm ambiance'),
      ],
      bio: 'مركز علاج طبيعي وسبا متخصص في تجديد الطاقة والعناية الشاملة.',
      distanceKm: 5.0,
      location: 'طريق البحر',
    ),
    ServiceProvider(
      id: 'p7',
      name: 'معمل النجارة الحرفية',
      category: 'craftsman',
      rating: 4.8,
      reviewsCount: 143,
      coverUrl: traeImage('professional carpentry workshop, organized tools, warm light, woodcraft professional photography'),
      gallery: [
        traeImage('carpentry tools wall, organized, wood shavings'),
        traeImage('handcrafted wood furniture, fine finish, workshop'),
      ],
      bio: 'حرفي نجارة محترف لأعمال الأثاث المخصص والترميم والصيانة المنزلية.',
      distanceKm: 6.2,
      location: 'المنطقة الصناعية',
    ),
    ServiceProvider(
      id: 'p8',
      name: 'خدمات الصيانة السريعة',
      category: 'craftsman',
      rating: 4.5,
      reviewsCount: 209,
      coverUrl: traeImage('professional plumber service van, clean modern, professional tools photography'),
      gallery: [
        traeImage('plumbing tools kit, organized, professional'),
        traeImage('modern kitchen sink repair, clean, professional'),
      ],
      bio: 'فريق صيانة منزلي سريع الاستجابة للسباكة والكهرباء وتركيب الأثاث.',
      distanceKm: 3.8,
      location: 'حي الخدمات',
    ),
  ];
}

Map<String, List<Service>> seedServices() {
  return {
    'p1': _salonServices,
    'p2': _barberServices,
    'p3': _dentalServices,
    'p4': _generalServices,
    'p5': _spaServices,
    'p6': _spaServices,
    'p7': _craftsmanServices,
    'p8': _craftsmanServices,
  };
}

/// Deterministic slot generator: 10 slots/day from 10:00, some marked busy by
/// the day-of-month so the calendar feels alive and stable.
List<TimeSlot> seedSlots(String providerId, DateTime date) {
  final today = DateTime(date.year, date.month, date.day);
  // Sunday (weekday == 7) is treated as a day off.
  if (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday) {
    return [];
  }
  final seed = providerId.hashCode ^ today.day;
  final slots = <TimeSlot>[];
  for (var i = 0; i < 9; i++) {
    final start = DateTime(date.year, date.month, date.day, 10, i * 60);
    final busy = ((seed + i * 7) % 5) == 0;
    slots.add(TimeSlot(start: start, available: !busy));
  }
  return slots;
}

List<String> onboardingImages() {
  return [
    traeImage('friendly flat illustration of person booking an appointment on phone, calm emerald and coral colors, minimal'),
    traeImage('friendly flat illustration of calendar with checkmarks and offline cloud, calm emerald colors, minimal'),
    traeImage('friendly flat illustration of happy customer and service provider handshake, trust concept, calm colors, minimal'),
  ];
}
