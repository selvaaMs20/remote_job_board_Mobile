class ApiConstants {
  static const String baseUrl = 'https://localhost:7247/api';
  //'https://remotejobportal-api-dafafcaaatcjdagx.centralindia-01.azurewebsites.net/api';

  // Auth
  static const String register = '/auth/register';
  static const String login = '/auth/login';
  static const String refresh = '/auth/refresh';

  // Job Posts
  static const String jobPosts = '/jobpost';

  // Companies
  static const String companies = '/company';

  // Applications
  static const String applications = '/application';
  static const String myApplications = '/application/my';

  //Profile
  static const String profile = '/profile';
  static const String skills = '/skills';
}
