class UserProfile {
  final String fullName;
  final String email;
  final String phone;
  final String city;
  final String address;

  UserProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.city,
    required this.address,
  });

  bool get isProfileComplete {
    return fullName.trim().isNotEmpty &&
        email.trim().isNotEmpty &&
        phone.trim().isNotEmpty &&
        city.trim().isNotEmpty &&
        address.trim().isNotEmpty;
  }
}