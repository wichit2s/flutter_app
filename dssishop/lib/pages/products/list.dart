/*
Create Product list page with infinite scroll 
and realtime update.
*/
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:pocketbase/pocketbase.dart';

class ProductListPage extends StatefulWidget {
  const ProductListPage({Key? key}) : super(key: key);

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage> {
  final PocketBase pb = PocketBase('http://127.0.0.1:8090');
  final ScrollController _scrollController = ScrollController();
  List<RecordModel> _products = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _page = 1;
  final int _perPage = 20;
  //StreamSubscription? _realtimeSub;

  @override
  void initState() {
    super.initState();
    _fetchProducts();
    _scrollController.addListener(_onScroll);
    _subscribeRealtime();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    //_realtimeSub?.cancel();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMore) {
      _fetchProducts();
    }
  }

  Future<void> _fetchProducts({bool refresh = false}) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);

    if (refresh) {
      _page = 1;
      _products.clear();
      _hasMore = true;
    }

    final result = await pb
        .collection('products')
        .getList(page: _page, perPage: _perPage, sort: '-created');

    setState(() {
      _products.addAll(result.items);
      _isLoading = false;
      _hasMore = result.items.length == _perPage;
      if (_hasMore) _page++;
    });
  }

  void _subscribeRealtime() {
    //_realtimeSub =
    pb.collection('products').subscribe('*', (e) {
      // For simplicity, refresh the list on any change
      _fetchProducts(refresh: true);
    });
    //as StreamSubscription?;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Products')),
      body: RefreshIndicator(
        onRefresh: () => _fetchProducts(refresh: true),
        child: ListView.builder(
          controller: _scrollController,
          itemCount: _products.length + (_hasMore ? 1 : 0),
          itemBuilder: (context, index) {
            if (index >= _products.length) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            final product = _products[index];
            return ListTile(
              leading: product.data['image'] != null
                  ? Image.network(
                      product.data['image'],
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                    )
                  : null,
              title: Text(product.data['name'] ?? ''),
              subtitle: Text('\$${product.data['price'] ?? ''}'),
            );
          },
        ),
      ),
    );
  }
}
