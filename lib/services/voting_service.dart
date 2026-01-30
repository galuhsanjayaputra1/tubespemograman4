import '../models/voting_model.dart';
import 'api_service.dart';

class VotingService {
  final ApiService _apiService = ApiService();

  // Expose token access
  Future<String?> getToken() async {
    return await _apiService.getToken();
  }

  // Get all voting (Admin)
  Future<List<Voting>> getAllVoting() async {
    final response = await _apiService.get('/admin/voting');
    
    if (response['success']) {
      final List<dynamic> data = response['data'];
      return data.map((json) => Voting.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to get voting');
    }
  }

  // Get available voting for user
  Future<List<Voting>> getAvailableVoting() async {
    final response = await _apiService.get('/voting');
    
    if (response['success']) {
      final List<dynamic> data = response['data'];
      return data.map((json) => Voting.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to get voting');
    }
  }

  // Get voting by ID
  Future<Voting> getVotingById(int id) async {
    final response = await _apiService.get('/voting/$id');
    
    if (response['success']) {
      return Voting.fromJson(response['data']);
    } else {
      throw Exception(response['message'] ?? 'Failed to get voting details');
    }
  }

  // Create voting (Admin)
  Future<void> createVoting({
    required String title,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    required List<String> categories,
  }) async {
    final response = await _apiService.post('/admin/voting', {
      'title': title,
      'description': description,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'categories': categories,
    });

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to create voting');
    }
  }

  // Update voting (Admin)
  Future<void> updateVoting({
    required int id,
    required String title,
    String? description,
    DateTime? startDate,
    DateTime? endDate,
    required List<String> categories,
  }) async {
    final response = await _apiService.put('/admin/voting/$id', {
      'title': title,
      'description': description,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'categories': categories,
    });

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to update voting');
    }
  }

  // Delete voting (Admin)
  Future<void> deleteVoting(int id) async {
    final response = await _apiService.delete('/admin/voting/$id');

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to delete voting');
    }
  }

  // Update voting status (Admin)
  Future<void> updateVotingStatus(int id, String status) async {
    final response = await _apiService.patch('/admin/voting/$id/status', {
      'status': status,
    });

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to update status');
    }
  }

  // Submit vote
  Future<void> submitVote(int votingId, int optionId) async {
    final response = await _apiService.post('/voting/$votingId/vote', {
      'option_id': optionId,
    });

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to submit vote');
    }
  }

  // Get results
  Future<Map<String, dynamic>> getResults(int votingId) async {
    final response = await _apiService.get('/voting/$votingId/results');

    if (response['success']) {
      return response['data'];
    } else {
      throw Exception(response['message'] ?? 'Failed to get results');
    }
  }

  // Get options for voting
  Future<List<VotingOption>> getOptions(int votingId) async {
    final response = await _apiService.get('/admin/voting/$votingId/options');

    if (response['success']) {
      final List<dynamic> data = response['data'];
      return data.map((json) => VotingOption.fromJson(json)).toList();
    } else {
      throw Exception(response['message'] ?? 'Failed to get options');
    }
  }

  // Create option (Admin)
  Future<void> createOption({
    required int votingId,
    required String optionName,
    String? imageUrl,
  }) async {
    final response = await _apiService.post('/admin/voting/$votingId/options', {
      'option_name': optionName,
      'image_url': imageUrl,
    });

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to create option');
    }
  }

  // Update option (Admin)
  Future<void> updateOption({
    required int id,
    required String optionName,
    String? imageUrl,
  }) async {
    final response = await _apiService.put('/admin/options/$id', {
      'option_name': optionName,
      'image_url': imageUrl,
    });

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to update option');
    }
  }

  // Delete option (Admin)
  Future<void> deleteOption(int id) async {
    final response = await _apiService.delete('/admin/options/$id');

    if (!response['success']) {
      throw Exception(response['message'] ?? 'Failed to delete option');
    }
  }
}
