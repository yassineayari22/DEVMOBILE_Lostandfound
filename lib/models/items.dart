class Item {
  final String title;
  final String category;
  final String location;
  final String date;
  final String description;
  final bool isLost; // true = perdu, false = trouvé

  const Item({
    required this.title,
    required this.category,
    required this.location,
    required this.date,
    required this.description,
    required this.isLost,
  });
}