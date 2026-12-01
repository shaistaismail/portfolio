import '../core/utils.dart';

class Profile {
  String brand, name, role, tagline, about;
  String email, phone, whatsapp, location;
  String cvLink, cvFileUrl, cvFileName, photoUrl;
  int years, clients;
  bool available;
  List<String> typingWords;

  Profile({
    this.brand = 'Ali.dev',
    this.name = '',
    this.role = '',
    this.tagline = '',
    this.about = '',
    this.email = '',
    this.phone = '',
    this.whatsapp = '',
    this.location = '',
    this.cvLink = '',
    this.cvFileUrl = '',
    this.cvFileName = '',
    this.photoUrl = '',
    this.years = 0,
    this.clients = 0,
    this.available = true,
    this.typingWords = const [],
  });

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
    brand: ms(m, 'brand', 'Ali.dev'),
    name: ms(m, 'name'),
    role: ms(m, 'role'),
    tagline: ms(m, 'tagline'),
    about: ms(m, 'about'),
    email: ms(m, 'email'),
    phone: ms(m, 'phone'),
    whatsapp: ms(m, 'whatsapp'),
    location: ms(m, 'location'),
    cvLink: ms(m, 'cvLink'),
    cvFileUrl: ms(m, 'cvFileUrl'),
    cvFileName: ms(m, 'cvFileName'),
    photoUrl: ms(m, 'photoUrl'),
    years: mi(m, 'years'),
    clients: mi(m, 'clients'),
    available: m['available'] != false,
    typingWords: ml(m, 'typingWords'),
  );

  Map<String, dynamic> toMap() => {
    'brand': brand,
    'name': name,
    'role': role,
    'tagline': tagline,
    'about': about,
    'email': email,
    'phone': phone,
    'whatsapp': whatsapp,
    'location': location,
    'cvLink': cvLink,
    'cvFileUrl': cvFileUrl,
    'cvFileName': cvFileName,
    'photoUrl': photoUrl,
    'years': years,
    'clients': clients,
    'available': available,
    'typingWords': typingWords,
  };

  Profile copy() => Profile.fromMap(toMap());
  String get firstName => name.split(' ').first;
}