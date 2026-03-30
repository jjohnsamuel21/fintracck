/// All API endpoint paths — single source of truth.
/// Base URL is configured via AppConfig per environment.
abstract final class ApiEndpoints {
  static const String _v1 = '/api/v1';

  // ── Auth ──────────────────────────────────────────────────
  static const String authGoogle = '$_v1/auth/google';
  static const String authPhoneVerify = '$_v1/auth/phone/verify';
  static const String authRefresh = '$_v1/auth/refresh';
  static const String authLogout = '$_v1/auth/logout';

  // ── Users ─────────────────────────────────────────────────
  static const String usersMe = '$_v1/users/me';

  // ── Accounts ─────────────────────────────────────────────
  static const String accounts = '$_v1/accounts';
  static String accountById(String id) => '$_v1/accounts/$id';
  static String accountBalance(String id) => '$_v1/accounts/$id/balance';

  // ── Transactions ─────────────────────────────────────────
  static const String transactions = '$_v1/transactions';
  static String transactionById(String id) => '$_v1/transactions/$id';
  static const String transactionSummary = '$_v1/transactions/summary';
  static const String transactionNeedsReview = '$_v1/transactions/needs-review';

  // ── Dashboard ─────────────────────────────────────────────
  static const String dashboardOverview = '$_v1/dashboards/overview';
  static const String dashboardCashflow = '$_v1/dashboards/cashflow';
  static const String dashboardSpending = '$_v1/dashboards/spending';

  // ── Insights ─────────────────────────────────────────────
  static const String insights = '$_v1/insights';
  static const String insightsActive = '$_v1/insights/active';

  // ── Query ─────────────────────────────────────────────────
  static const String queryNatural = '$_v1/query/natural';

  // ── Health ────────────────────────────────────────────────
  static const String health = '/health';
}
