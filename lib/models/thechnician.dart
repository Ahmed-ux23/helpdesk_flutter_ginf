class Technician {
  final String id;
  final String name;
  final String specialty;

  const Technician({
    required this.id,
    required this.name,
    this.specialty = 'Support IT',
  });
}