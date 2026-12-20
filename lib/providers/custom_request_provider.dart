import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/utils/action_guard.dart';
import '../models/custom_request_model.dart';
import '../services/custom_request_service.dart';

class CustomRequestProvider extends ChangeNotifier {
  final CustomRequestService _service;
  final ActionGuard _guard = ActionGuard();

  CustomRequestProvider(ApiClient client)
      : _service = CustomRequestService(client);

  List<CustomRequestModel> _myRequests = [];
  List<CustomRequestModel> _adminRequests = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<CustomRequestModel> get myRequests => _myRequests;
  List<CustomRequestModel> get adminRequests => _adminRequests;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  Future<void> loadMyRequests({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _myRequests = await _service.getMyRequests(status: status);
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<CustomRequestModel?> fetchDetail(int id) async {
    try {
      return await _service.getDetail(id);
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<CustomRequestModel?> createRequest({
    required String title,
    required String categoryName,
    required String scaleSize,
    required String finishType,
    int? budgetEstimate,
    required String description,
    List<MultipartUploadFile> images = const [],
  }) async {
    return _guard.runLocked<CustomRequestModel?>('custom_request_create', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        final created = await _service.createRequest(
          title: title,
          categoryName: categoryName,
          scaleSize: scaleSize,
          finishType: finishType,
          budgetEstimate: budgetEstimate,
          description: description,
          images: images,
        );
        _myRequests = [created, ..._myRequests];
        return created;
      } catch (e) {
        _errorMessage = e.toString();
        return null;
      } finally {
        _isSubmitting = false;
        notifyListeners();
      }
    });
  }

  Future<CustomRequestModel?> respondRequest(int id, String action) async {
    return _guard.runLocked<CustomRequestModel?>('custom_request_respond_$id', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        final updated = await _service.respondRequest(id, action);
        _myRequests = _myRequests
            .map((e) => e.id == id ? updated : e)
            .toList();
        return updated;
      } catch (e) {
        _errorMessage = e.toString();
        return null;
      } finally {
        _isSubmitting = false;
        notifyListeners();
      }
    });
  }

  Future<void> loadAdminRequests({String? status, String? search}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      _adminRequests = await _service.getAdminRequests(
        status: status,
        search: search,
      );
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<CustomRequestModel?> adminUpdateRequest(
    int id, {
    required String status,
    int? quotedPrice,
    String? adminNote,
  }) async {
    return _guard.runLocked<CustomRequestModel?>('admin_custom_update_$id', () async {
      _isSubmitting = true;
      _errorMessage = null;
      notifyListeners();
      try {
        final updated = await _service.adminUpdateRequest(
          id,
          status: status,
          quotedPrice: quotedPrice,
          adminNote: adminNote,
        );
        _adminRequests = _adminRequests
            .map((e) => e.id == id ? updated : e)
            .toList();
        return updated;
      } catch (e) {
        _errorMessage = e.toString();
        return null;
      } finally {
        _isSubmitting = false;
        notifyListeners();
      }
    });
  }
}
