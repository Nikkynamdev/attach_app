import 'package:attach/api/fake_db.dart';
import 'package:attach/componant/transection_histroy_tile.dart';
import 'package:attach/const/app_constante.dart';
import 'package:attach/providers/transection_history_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class TransectionHistoryScreen extends StatefulWidget {
  const TransectionHistoryScreen({super.key});

  @override
  State<TransectionHistoryScreen> createState() => _TransectionHistoryScreenState();
}

class _TransectionHistoryScreenState extends State<TransectionHistoryScreen> {
  final _scrollController = ScrollController();
  bool _isLoadingInitial = false;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeData() async {
    // Add a small delay to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        Provider.of<TransectionHistoryProvider>(context, listen: false)
            .getAllTransection(context);
      }
    });
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMoreData();
    }
  }

  void _loadMoreData() {
    final provider = Provider.of<TransectionHistoryProvider>(context, listen: false);
    if (!provider.loadingMore && provider.hasMore) {
      provider.loadMore(context);
    }
  }

  Future<void> _refreshData() async {
    await Provider.of<TransectionHistoryProvider>(context, listen: false)
        .refresh(context);
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String errorMessage, VoidCallback onRetry) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            errorMessage,
            style: TextStyle(
              color: Colors.red,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreWidget() {
    return Consumer<TransectionHistoryProvider>(
      builder: (context, provider, child) {
        if (provider.loadingMore) {
          return _buildLoadingIndicator();
        } else if (provider.error) {
          return _buildErrorWidget(
            provider.errorMessage,
                () => provider.loadMore(context),
          );
        } else if (!provider.hasMore && provider.allTransection.isNotEmpty) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: const Center(
              child: Text(
                'No more transactions',
                style: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        title: const Text("Transaction History"),
      ),
      body: Consumer<TransectionHistoryProvider>(
        builder: (context, provider, child) {
          if (provider.loading && provider.allTransection.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (provider.error && provider.allTransection.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    provider.errorMessage,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _refreshData(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (provider.allTransection.isEmpty) {
            return RefreshIndicator(
              color: Colors.white,
              backgroundColor: Const.yellow,
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.8,
                  child: const Center(
                    child: Text("No transactions found"),
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            color: Colors.white,
            backgroundColor: Const.yellow,
            onRefresh: _refreshData,
            child: ListView.separated(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: provider.allTransection.length + 1,
              separatorBuilder: (context, index) {
                if (index < provider.allTransection.length - 1) {
                  return Divider(
                    height: 0,
                    thickness: 1,
                    color: Color.fromRGBO(39, 25, 49, 1),
                  );
                }
                return const SizedBox.shrink();
              },
              itemBuilder: (context, index) {
                if (index == provider.allTransection.length) {
                  return _buildLoadMoreWidget();
                }
                return TransectionHistoryTile(
                  info: provider.allTransection[index],
                );
              },
            ),
          );
        },
      ),
    );
  }
}