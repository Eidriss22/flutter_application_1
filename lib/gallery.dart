import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Gallery extends StatefulWidget {
  const Gallery({super.key});

  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  String keyword = '';
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    if (value.trim().isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => GalleryData(value)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        title: Text(keyword),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: <Widget>[
            TextField(
              controller: _controller,
              decoration: const InputDecoration(hintText: 'Key word'),
              onChanged: (value) {
                setState(() {
                  keyword = value;
                });
              },
              onSubmitted: _submit,
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _submit(keyword),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Get Data'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GalleryData extends StatefulWidget {
  final String keyWord;
  const GalleryData(this.keyWord, {super.key});

  @override
  State<GalleryData> createState() => _GalleryDataState();
}

class _GalleryDataState extends State<GalleryData> {
  int currentPage = 1;
  int pageSize = 10;
  int totalPages = 0;
  final ScrollController _scrollController = ScrollController();
  dynamic dataGallery;
  List<dynamic> hits = [];

  Future<void> getData(String url) async {
    try {
      final resp = await http.get(Uri.parse(url));
      if (!mounted) return;
      setState(() {
        dataGallery = json.decode(resp.body);
        hits.addAll(dataGallery['hits'] as List);
        final totalHits = dataGallery['totalHits'] as int;
        if (totalHits % pageSize == 0) {
          totalPages = totalHits ~/ pageSize;
        } else {
          totalPages = 1 + (totalHits / pageSize).floor();
        }
      });
    } catch (err) {
      // ignore: avoid_print
      print(err);
    }
  }

  @override
  void initState() {
    super.initState();
    loadData();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        if (currentPage < totalPages) {
          ++currentPage;
          loadData();
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void loadData() {
    final url =
        'https://pixabay.com/api/?key=5832566-81dc7429a63c86e3b707d0429&q=${widget.keyWord}&page=$currentPage&per_page=$pageSize';
    // ignore: avoid_print
    print(url);
    getData(url);
  }

  @override
  Widget build(BuildContext context) {
    final totalHits = (dataGallery == null) ? 0 : dataGallery['totalHits'];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        title: Text('${widget.keyWord} : ${hits.length} / $totalHits'),
      ),
      body: (dataGallery == null)
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              controller: _scrollController,
              itemCount: hits.length,
              itemBuilder: (context, index) {
                final item = hits[index] as Map<String, dynamic>;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: double.infinity,
                        color: Colors.deepOrange,
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          item['tags'] as String,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Image.network(
                        item['webformatURL'] as String,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
