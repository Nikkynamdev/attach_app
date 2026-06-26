import 'package:attach/componant/online_user_widget.dart';
import 'package:attach/const/app_constante.dart';
import 'package:attach/myfile/screen_dimension.dart';
import 'package:attach/path_configuration/navigation_paths.dart';
import 'package:attach/providers/anylistics_provider.dart';
import 'package:attach/providers/listener_filer_provider.dart';
import 'package:attach/screens/home_sub_screen/ageRangeDailod.dart';
import 'package:attach/screens/home_sub_screen/language%20dailoge.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ListerFilterScreen extends StatefulWidget {
  const ListerFilterScreen({super.key});

  @override
  State<ListerFilterScreen> createState() => _ListerFilterScreenState();
}

class _ListerFilterScreenState extends State<ListerFilterScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Initialize provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ListenerFilterProvider>(context, listen: false).init(context);
    });

    // Setup scroll listener for pagination
    _scrollController.addListener(_scrollListener);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels ==
        _scrollController.position.maxScrollExtent) {
      _loadMoreData();
    }
  }

  void _loadMoreData() {
    final provider = Provider.of<ListenerFilterProvider>(context, listen: false);
    if (!provider.loadingMore && provider.hasMore) {
      provider.getMore();
    }
  }

  Future<void> _refreshData() async {
    await Provider.of<ListenerFilterProvider>(context, listen: false).refresh();
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.orange,),
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String errorMessage, VoidCallback onRetry) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 40),
          const SizedBox(height: 10),
          Text(
            errorMessage,
            style: TextStyle(
              color: Colors.red,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadMoreWidget() {
    return Consumer<ListenerFilterProvider>(
      builder: (context, provider, child) {
        if (provider.loadingMore) {
          return _buildLoadingIndicator();
        } else if (provider.error) {
          return _buildErrorWidget(
            provider.errorMessage,
                () => provider.getMore(),
          );
        } else if (!provider.hasMore && provider.listener.isNotEmpty) {
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: const Center(
              child: Text(
                'No more listeners',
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
    return Consumer<ListenerFilterProvider>(
      builder: (context, p, child) => WillPopScope(
        onWillPop: () async {
          Provider.of<ListenerFilterProvider>(context, listen: false).clear(context);
          return true;
        },
        child: Scaffold(
          appBar: AppBar(
            title: const Text("All Listeners"),
            centerTitle: false,
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    // Language Filter
                    Expanded(
                      child: Container(
                        height: SC.from_width(40),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white),
                        ),
                        child: InkWell(
                          onTap: () {
                            showModalBottomSheet(
                              isScrollControlled: true,
                              context: context,
                              builder: (context) => LanguageDialog(),
                            );
                          },
                          child: Row(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                  left: SC.from_width(13),
                                  right: SC.from_width(11),
                                ),
                                child: Image.asset(
                                  "assets/icons/home_icon/solar_user-speak-bold.png",
                                  width: SC.from_width(20),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  p.selectedLanguage?.name ?? 'Language',
                                  style: Const.font_500_14(
                                    context,
                                    size: SC.from_width(15),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                  right: SC.from_width(13),
                                ),
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: SC.from_width(30),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: SC.from_width(11)),

                    // Age Group Filter
                    Expanded(
                      child: Container(
                        height: SC.from_width(40),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: Colors.white),
                        ),
                        child: InkWell(
                          onTap: () {
                            showModalBottomSheet(
                              isScrollControlled: true,
                              context: context,
                              builder: (context) => AgeRangeDialog(),
                            );
                          },
                          child: Row(
                            children: [
                              Padding(
                                padding: EdgeInsets.only(
                                  left: SC.from_width(13),
                                  right: SC.from_width(11),
                                ),
                                child: Image.asset(
                                  "assets/icons/home_icon/age-group 1.png",
                                  width: SC.from_width(20),
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  p.selectedRange == null
                                      ? 'Age Range'
                                      : '${p.selectedRange?.start.toInt()}-${p.selectedRange?.end.toInt()}',
                                  style: Const.font_500_14(
                                    context,
                                    size: SC.from_width(15),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(
                                  right: SC.from_width(13),
                                ),
                                child: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  size: SC.from_width(30),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          body: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<ListenerFilterProvider>(
      builder: (context, p, child) {
        // Initial loading
        if (p.loading && p.listener.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Colors.orange,));
        }

        // Error state with no data
        if (p.error && p.listener.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 50),
                const SizedBox(height: 16),
                Text(
                  p.errorMessage,
                  style: const TextStyle(color: Colors.red, fontSize: 16),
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

        // Empty state
        if (p.listener.isEmpty) {
          return RefreshIndicator(
            onRefresh: _refreshData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.8,
                child: const Center(
                  child: Text("No listeners found"),
                ),
              ),
            ),
          );
        }

        // Main list with pagination
        return RefreshIndicator(
          color: Colors.orange,
          onRefresh: _refreshData,
          child: ListView.separated(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: p.listener.length + 1, // +1 for load more widget
            separatorBuilder: (context, index) {
              if (index < p.listener.length - 1) {
                return SizedBox(height: SC.from_width(0));
              }
              return const SizedBox.shrink();
            },
            itemBuilder: (context, index) {
              if (index == p.listener.length) {
                return _buildLoadMoreWidget();
              }
              return OnlineUserWidget(
                key: ValueKey(p.listener[index].id),
                onFollow: () {
                  p.updateFollow(p.listener[index]);
                },
                listener: p.listener[index],
              );
            },
          ),
        );
      },
    );
  }
}