import '../models/models.dart';
import 'api_service.dart';

class WalletService {

  // ── Get wallet + rewards ──────────────────────────────
  static Future<ApiResponse<WalletModel>> getWallet() async {
    final res = await ApiService.get('/wallet');
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(WalletModel.fromJson(res.data!));
  }

  // ── Get balance only ──────────────────────────────────
  static Future<ApiResponse<int>> getBalance() async {
    final res = await ApiService.get('/wallet/balance');
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(res.data!['balance']);
  }

  // ── Get transactions ──────────────────────────────────
  static Future<ApiResponse<List<TransactionModel>>> getTransactions({
    int limit = 20,
    int offset = 0,
  }) async {
    final res = await ApiService.getList(
        '/wallet/transactions?limit=$limit&offset=$offset');
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(
      res.data!.map((t) => TransactionModel.fromJson(t)).toList(),
    );
  }

  // ── Top up wallet ─────────────────────────────────────
  static Future<ApiResponse<Map<String, dynamic>>> topUp({
    required int amount,
    required String phone,
  }) async {
    final res = await ApiService.post('/wallet/topup', {
      'amount': amount,
      'phone':  phone,
    });
    if (!res.success) return ApiResponse.fail(res.error!);
    return ApiResponse.ok(res.data!);
  }
}