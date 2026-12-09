import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_user.dart';
import '../models/group.dart';
import '../services/group_service.dart';

class GroupProvider extends ChangeNotifier {
  final GroupService _groupService;

  StreamSubscription<List<Group>>? _groupsSub;
  String? _activeUid;
  List<Group> _groups = const [];
  bool _isLoading = false;
  String? _errorMessage;

  GroupProvider({GroupService? groupService})
      : _groupService = groupService ?? GroupService();

  List<Group> get groups => _groups;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void bindUser(String? uid) {
    if (uid == _activeUid) return;
    _activeUid = uid;
    _groupsSub?.cancel();
    _groups = const [];
    _errorMessage = null;

    if (uid == null) {
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    _groupsSub = _groupService.watchMyGroups(uid).listen(
      (items) {
        _groups = items;
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      },
      onError: (_) {
        _isLoading = false;
        _errorMessage = 'Could not load study groups.';
        notifyListeners();
      },
    );
  }

  Future<Group?> createGroup({
    required String name,
    required String description,
    required String uid,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final group = await _groupService.createGroup(
        name: name,
        description: description,
        uid: uid,
      );
      _isLoading = false;
      notifyListeners();
      return group;
    } catch (_) {
      _errorMessage = 'Failed to create group. Please try again.';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> joinByCode({
    required String code,
    required String uid,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _groupService.joinByCode(code: code, uid: uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } on StateError catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Failed to join group. Check the code and try again.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> leaveGroup({
    required String groupId,
    required String uid,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _groupService.leaveGroup(groupId: groupId, uid: uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Failed to leave group.';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<List<AppUser>> fetchMembers(List<String> memberIds) {
    return _groupService.fetchMembers(memberIds);
  }

  void clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _groupsSub?.cancel();
    super.dispose();
  }
}
