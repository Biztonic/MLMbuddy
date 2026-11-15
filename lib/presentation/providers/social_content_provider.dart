import 'package:flutter/foundation.dart';
import 'package:mlmbuddy/domain/models/social_post.dart';
import 'package:mlmbuddy/domain/repositories/social_content_repository.dart';

class SocialContentProvider extends ChangeNotifier {
  final SocialContentRepository _repository;

  List<SocialPost> _posts = [];
  bool _isLoading = false;
  String _companyId = 'herbalife';
  final String _distributorName = 'alex_herba';
  SocialPostCategory? _selectedCategory;
  int _postsPublishedToday = 0;

  SocialContentProvider(this._repository);

  List<SocialPost> get posts => _posts;
  bool get isLoading => _isLoading;
  String get companyId => _companyId;
  String get distributorName => _distributorName;
  SocialPostCategory? get selectedCategory => _selectedCategory;
  int get postsPublishedToday => _postsPublishedToday;
  bool get isDailyPostPublished => _postsPublishedToday > 0;

  SocialPost? get todayPost {
    if (_posts.isEmpty) return null;
    final todayWeekday = DateTime.now().weekday;
    try {
      return _posts.firstWhere((p) => p.dayOfWeek == todayWeekday);
    } catch (_) {
      return _posts.first;
    }
  }

  List<SocialPost> get filteredPosts {
    if (_selectedCategory == null) return _posts;
    return _posts.where((p) => p.category == _selectedCategory).toList();
  }

  Future<void> loadPosts(String companyId) async {
    _companyId = companyId;
    _isLoading = true;
    notifyListeners();
    _posts = await _repository.getPostsForCompany(companyId);
    _isLoading = false;
    notifyListeners();
  }

  void setCategoryFilter(SocialPostCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> markAsPublished(String postId) async {
    await _repository.markPostPublished(postId);
    _postsPublishedToday++;
    await loadPosts(_companyId);
  }
}
