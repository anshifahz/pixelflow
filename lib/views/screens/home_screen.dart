import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../view_models/photo_view_model.dart';
import '../../theme/app_theme.dart';
import '../widgets/photo_card.dart';
import '../widgets/shimmer_loading.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  bool _isGridView = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_scrollListener);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PhotoViewModel>(context, listen: false).fetchInitialPhotos();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _pageController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
      Provider.of<PhotoViewModel>(context, listen: false).loadMorePhotos();
    }
  }

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: [
          _buildExploreFeed(),
          const FavoritesScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.white.withOpacity(0.08),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          backgroundColor: AppTheme.darkBackground,
          selectedItemColor: AppTheme.accentColor,
          unselectedItemColor: AppTheme.bodyText,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          unselectedLabelStyle: const TextStyle(fontSize: 12),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline_rounded),
              activeIcon: Icon(Icons.favorite_rounded),
              label: 'Favorites',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExploreFeed() {
    final viewModel = Provider.of<PhotoViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const ShaderMask(
          shaderCallback: _createGradientShader,
          child: Text(
            'PICXELFLOW',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(_isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded),
            onPressed: () {
              setState(() {
                _isGridView = !_isGridView;
              });
            },
            tooltip: _isGridView ? 'Switch to List' : 'Switch to Grid',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
        
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withOpacity(0.05),
                  width: 1.5,
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: viewModel.setSearchQuery,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                decoration: InputDecoration(
                  hintText: 'Search creators...',
                  hintStyle: const TextStyle(color: AppTheme.bodyText, fontSize: 15),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.bodyText),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, color: AppTheme.bodyText),
                          onPressed: () {
                            _searchController.clear();
                            viewModel.setSearchQuery('');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),


          Expanded(
            child: _buildFeedState(viewModel),
          ),
        ],
      ),
    );
  }

  static Shader _createGradientShader(Rect bounds) {
    return AppTheme.primaryGradient.createShader(bounds);
  }

  Widget _buildFeedState(PhotoViewModel viewModel) {
    switch (viewModel.state) {
      case ViewState.initial:
      case ViewState.loading:
        return _buildShimmerGrid();
      case ViewState.error:
        return _buildErrorState(viewModel);
      case ViewState.loaded:
        if (viewModel.photos.isEmpty) {
          return _buildEmptyState();
        }
        return RefreshIndicator(
          color: AppTheme.accentColor,
          backgroundColor: AppTheme.cardColor,
          onRefresh: viewModel.refreshPhotos,
          child: _isGridView ? _buildGrid(viewModel) : _buildList(viewModel),
        );
    }
  }

  Widget _buildGrid(PhotoViewModel viewModel) {
    return GridView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: 0.75,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemCount: viewModel.photos.length + (viewModel.isLoadingMore ? 2 : 0),
      itemBuilder: (context, index) {
        if (index < viewModel.photos.length) {
          return PhotoCard(photo: viewModel.photos[index]);
        } else {
          return const ShimmerPlaceholder(width: double.infinity, height: double.infinity);
        }
      },
    );
  }

  Widget _buildList(PhotoViewModel viewModel) {
    return ListView.builder(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: viewModel.photos.length + (viewModel.isLoadingMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index < viewModel.photos.length) {
          final photo = viewModel.photos[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: SizedBox(
              height: 240,
              child: PhotoCard(photo: photo),
            ),
          );
        } else {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: SizedBox(
              height: 180,
              child: ShimmerPlaceholder(width: double.infinity, height: 180),
            ),
          );
        }
      },
    );
  }

  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 220,
        childAspectRatio: 0.75,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
      ),
      itemCount: 10,
      itemBuilder: (context, index) => const ShimmerPlaceholder(
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  Widget _buildErrorState(PhotoViewModel viewModel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              color: AppTheme.secondaryAccent,
              size: 72,
            ),
            const SizedBox(height: 16),
            const Text(
              'Oops! Connection Error',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              viewModel.errorMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.bodyText,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: viewModel.fetchInitialPhotos,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Try Again', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.search_off_rounded,
            color: AppTheme.bodyText,
            size: 60,
          ),
          const SizedBox(height: 16),
          const Text(
            'No matching creators found',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Try adjusting your search criteria.',
            style: TextStyle(
              color: AppTheme.bodyText,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
