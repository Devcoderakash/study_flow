class StudentProfile {
  final String name;
  final String enrollmentNumber;
  final String initials;

  const StudentProfile({
    required this.name,
    required this.enrollmentNumber,
    required this.initials,
  });

  static const StudentProfile akash = StudentProfile(
    name: 'Akash Lodhi',
    enrollmentNumber: '0187AS241017',
    initials: 'AL',
  );
}
