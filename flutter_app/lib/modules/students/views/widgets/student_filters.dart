import 'package:flutter/material.dart';

class StudentFilters extends StatelessWidget {
  final ValueChanged<String> onSearch;

  const StudentFilters({super.key, required this.onSearch});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: TextField(
          onChanged: onSearch,
          decoration: InputDecoration(
            hintText: 'Search by name or admission number',
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }
}
