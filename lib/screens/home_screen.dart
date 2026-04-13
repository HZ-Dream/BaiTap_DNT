import 'package:flutter/material.dart';
import '../models/article.dart';
import './detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Article> articles = [];

  void _showAddDialog() {
    String title = '';
    String description = '';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Tạo bài báo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Tiêu đề'),
              onChanged: (value) => title = value,
            ),
            TextField(
              decoration: const InputDecoration(labelText: 'Mô tả'),
              onChanged: (value) => description = value,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                articles.add(Article(title: title, description: description));
              });
              Navigator.pop(context);
            },
            child: const Text('Tạo'),
          ),
        ],
      ),
    );
  }

  void _goToDetail(Article article) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailScreen(article: article)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('News App 📰 - Ngọc Hoài')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddDialog,
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: articles.length,
        itemBuilder: (context, index) {
          final article = articles[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ListTile(
              title: Text(article.title),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _goToDetail(article),
            ),
          );
        },
      ),
    );
  }
}
