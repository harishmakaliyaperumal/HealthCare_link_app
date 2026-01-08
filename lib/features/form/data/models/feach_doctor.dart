
// Doctor model class
class Doctor {
  final int id;
  final String firstname;
  final String lastName;
  final List<String> specialties;

  Doctor({
    required this.id,
    required this.firstname,
    required this.lastName,
    required this.specialties,
  });

  factory Doctor.fromJson(Map<String, dynamic> json) {
    return Doctor(
      id: json['id'] ?? 0,
      firstname: json['firstname'] ?? '',
      lastName: json['lastName'] ?? '',
      specialties: json['specialties'] != null
          ? List<String>.from(json['specialties'])
          : [],
    );
  }
}