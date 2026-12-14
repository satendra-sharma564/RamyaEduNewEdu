class LibraryBookModel {
  final String id;
  final String title;
  final String author;
  final String isbn;
  final String category;
  final int totalCopies;
  final int availableCopies;
  final String issuedTo;

  const LibraryBookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.isbn,
    required this.category,
    required this.totalCopies,
    required this.availableCopies,
    required this.issuedTo,
  });

  factory LibraryBookModel.fromJson(Map<String, dynamic> json) {
    return LibraryBookModel(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      author: (json['author'] ?? '').toString(),
      isbn: (json['isbn'] ?? '').toString(),
      category: (json['category'] ?? '').toString(),
      totalCopies: int.tryParse('${json['totalCopies'] ?? 1}') ?? 1,
      availableCopies: int.tryParse('${json['availableCopies'] ?? 0}') ?? 0,
      issuedTo: (json['issuedTo'] ?? '').toString(),
    );
  }
}
