enum BookingStatus { pending, confirmed, completed, cancelled }

extension BookingStatusX on BookingStatus {
  bool get isCancelled => this == BookingStatus.cancelled;
  bool get isCompleted => this == BookingStatus.completed;
  bool get isConfirmed => this == BookingStatus.confirmed;
  static BookingStatus fromString(String v) {
    switch (v) {
      case 'pending':
        return BookingStatus.pending;
      case 'confirmed':
        return BookingStatus.confirmed;
      case 'completed':
        return BookingStatus.completed;
      case 'cancelled':
        return BookingStatus.cancelled;
      default:
        return BookingStatus.pending;
    }
  }
}

class User {
  final String id;
  final String name;
  final String email;
  final String? avatar;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.avatar,
  });

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'] as String,
        name: j['name'] as String,
        email: j['email'] as String,
        avatar: j['avatar'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'avatar': avatar,
      };

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? avatar,
  }) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        avatar: avatar ?? this.avatar,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is User && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

class Service {
  final String id;
  final String name;
  final int durationMin;
  final double price;
  final String? icon;
  final String? description;

  const Service({
    required this.id,
    required this.name,
    required this.durationMin,
    required this.price,
    this.icon,
    this.description,
  });

  factory Service.fromJson(Map<String, dynamic> j) => Service(
        id: j['id'] as String,
        name: j['name'] as String,
        durationMin: (j['durationMin'] as num).toInt(),
        price: (j['price'] as num).toDouble(),
        icon: j['icon'] as String?,
        description: j['description'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'durationMin': durationMin,
        'price': price,
        'icon': icon,
        'description': description,
      };

  Service copyWith({
    String? id,
    String? name,
    int? durationMin,
    double? price,
    String? icon,
    String? description,
  }) =>
      Service(
        id: id ?? this.id,
        name: name ?? this.name,
        durationMin: durationMin ?? this.durationMin,
        price: price ?? this.price,
        icon: icon ?? this.icon,
        description: description ?? this.description,
      );
}

class TimeSlot {
  final DateTime start;
  final bool available;

  const TimeSlot({required this.start, this.available = true});

  DateTime get end =>
      start.add(Duration(minutes: const _DefaultBookingDuration().minutes));

  factory TimeSlot.fromJson(Map<String, dynamic> j) => TimeSlot(
        start: DateTime.parse(j['start'] as String),
        available: j['available'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'start': start.toIso8601String(),
        'available': available,
      };

  TimeSlot copyWith({DateTime? start, bool? available}) => TimeSlot(
        start: start ?? this.start,
        available: available ?? this.available,
      );
}

class _DefaultBookingDuration {
  const _DefaultBookingDuration();
  int get minutes => 30;
}

class ServiceProvider {
  final String id;
  final String name;
  final String category;
  final double rating;
  final int reviewsCount;
  final String? coverUrl;
  final List<String> gallery;
  final String bio;
  final double? distanceKm;
  final bool favorite;
  final String? location;

  const ServiceProvider({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.reviewsCount,
    required this.gallery,
    required this.bio,
    this.coverUrl,
    this.distanceKm,
    this.favorite = false,
    this.location,
  });

  factory ServiceProvider.fromJson(Map<String, dynamic> j) => ServiceProvider(
        id: j['id'] as String,
        name: j['name'] as String,
        category: j['category'] as String,
        rating: (j['rating'] as num).toDouble(),
        reviewsCount: (j['reviewsCount'] as num).toInt(),
        coverUrl: j['coverUrl'] as String?,
        gallery: (j['gallery'] as List).cast<String>(),
        bio: j['bio'] as String,
        distanceKm: (j['distanceKm'] as num?)?.toDouble(),
        favorite: j['favorite'] as bool? ?? false,
        location: j['location'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'rating': rating,
        'reviewsCount': reviewsCount,
        'coverUrl': coverUrl,
        'gallery': gallery,
        'bio': bio,
        'distanceKm': distanceKm,
        'favorite': favorite,
        'location': location,
      };

  ServiceProvider copyWith({
    String? id,
    String? name,
    String? category,
    double? rating,
    int? reviewsCount,
    String? coverUrl,
    List<String>? gallery,
    String? bio,
    double? distanceKm,
    bool? favorite,
    String? location,
  }) =>
      ServiceProvider(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        rating: rating ?? this.rating,
        reviewsCount: reviewsCount ?? this.reviewsCount,
        coverUrl: coverUrl ?? this.coverUrl,
        gallery: gallery ?? this.gallery,
        bio: bio ?? this.bio,
        distanceKm: distanceKm ?? this.distanceKm,
        favorite: favorite ?? this.favorite,
        location: location ?? this.location,
      );
}

class Booking {
  final String id;
  final String providerId;
  final String providerName;
  final String serviceName;
  final DateTime start;
  final double total;
  final BookingStatus status;

  const Booking({
    required this.id,
    required this.providerId,
    required this.providerName,
    required this.serviceName,
    required this.start,
    required this.total,
    required this.status,
  });

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String,
        providerId: j['providerId'] as String,
        providerName: j['providerName'] as String,
        serviceName: j['serviceName'] as String,
        start: DateTime.parse(j['start'] as String),
        total: (j['total'] as num).toDouble(),
        status: BookingStatusX.fromString(j['status'] as String),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'providerId': providerId,
        'providerName': providerName,
        'serviceName': serviceName,
        'start': start.toIso8601String(),
        'total': total,
        'status': status.name,
      };

  Booking copyWith({
    String? id,
    String? providerId,
    String? providerName,
    String? serviceName,
    DateTime? start,
    double? total,
    BookingStatus? status,
  }) =>
      Booking(
        id: id ?? this.id,
        providerId: providerId ?? this.providerId,
        providerName: providerName ?? this.providerName,
        serviceName: serviceName ?? this.serviceName,
        start: start ?? this.start,
        total: total ?? this.total,
        status: status ?? this.status,
      );
}

/// Input payload for creating a booking.
class BookingInput {
  final String providerId;
  final String providerName;
  final String serviceName;
  final DateTime start;
  final double total;

  const BookingInput({
    required this.providerId,
    required this.providerName,
    required this.serviceName,
    required this.start,
    required this.total,
  });
}
