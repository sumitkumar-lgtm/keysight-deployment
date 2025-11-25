class Endpoints {
  static String baseUrl = 'https://eloqua-campaign-node-dev.thewitslab.com/api';

  //AuthAPIS
  static String refreshToken = '$baseUrl/auth/refresh-token';
  static String login = '$baseUrl/auth/login';
  static String microsoftLogin = '$baseUrl/auth/login/microsoft';
  static String forgotPassword = '$baseUrl/auth/forgot-password';
  static String resetPassword = '$baseUrl/auth/reset-password';
  static String createPassword = '$baseUrl/auth/create-password';
  static String logout = '$baseUrl/auth/logout';

  //CampaignAPIS
  static String create = '$baseUrl/campaign/create';
  static String fetchParentProgram = '$baseUrl/campaign/fetch-parent-program';
  static String editCampaign = '$baseUrl/campaign/edit-campaign';
  static String update = '$baseUrl/campaign/update';
  // static String addTactics = '$baseUrl/campaign/add-tactics';
  static String fetchCampaign = '$baseUrl/campaign/fetchCampaign';
  static String fetchCampaignsByFilter =
      '$baseUrl/campaign/fetchCampaignByFilter';
  static String fetchManagerCampaignsByFilter =
      '$baseUrl/campaign/fetchManagerCampaignByFilter';
  static String fetchAdminCampaignsByFilter =
      '$baseUrl/campaign/fetchAdminCampaignByFilter';
  static String updateCampaign = '$baseUrl/campaign/update';
  static String campaignDetails = '$baseUrl/campaign/campaignDetails';
  static String getCampaignFieldKey = '$baseUrl/campaign/getCampaignFieldKey';
  static String fetchReviewCampaign = '$baseUrl/campaign/fetchReviewCampaign';
  static String reviewCampaign = '$baseUrl/campaign/reviewCampaign';
  static String bulkCampaignReview = '$baseUrl/campaign/bulkCampaignReview';
  static String exportCsv = '$baseUrl/campaign/export-csv';
  static String exportCsvByManager = '$baseUrl/campaign/export-csv-by-manager';
  static String exportCsvByAdmin = '$baseUrl/campaign/export-csv-by-admin';
  static String syncCampaigns = '$baseUrl/campaign/sync-campaign-details';
  static String fetchDuplicateCampaigns =
      '$baseUrl/campaign/fetch-duplicate-campaign';

  // Pass campaign id
  // campaign/addAdditionalField/id
  static String addAdditionalField = '$baseUrl/campaign/addAdditionalField';
  static String bulkAdditionalField = '$baseUrl/campaign/bulkAdditionalField';
  static String removeCampaign = '$baseUrl/campaign/removeCampaign';
  static String generateDescriptor = '$baseUrl/campaign/generate-descriptor';
  // Pass campaign name in last  /name
  static String fetchCampaignFields = '$baseUrl/campaign/campaign-field-key';
  static String addNewCampaignField = '$baseUrl/campaign/add-new-key';
  static String deleteCampaignField = '$baseUrl/campaign/delete-field-key';
  static String updateCampaignField = '$baseUrl/campaign/update-field-key';
  static String updateFieldDescription =
      '$baseUrl/campaign/update-field-description';

  //Admin Endpoints
  static String getAdminCampaignFields =
      '$baseUrl/admin/fetchCampaignMetaFields';
  static String updateAdminCampaignFields = '$baseUrl/admin/updateField';

  // Admin campaign template endpoints
  static String fetchCampaignTemplate =
      '$baseUrl/campaign/fetchCampaignRegionalTemplate';
  static String addCampaignTemplate = '$baseUrl/campaign/addCampaignTemplate';
  static String updateCampaignTemplate =
      '$baseUrl/campaign/updateCampaignRegionalTemplate';
  static String deleteCampaignTemplate =
      '$baseUrl/campaign/removeCampaignRegionalTemplate';

  //UserAPIS
  static String fetchUser = '$baseUrl/user/fetchUser';
  static String updateUserNoId = '$baseUrl/user';

  static String users = '$baseUrl/user';
  static String deleteUser(final String userId) => '$baseUrl/user/$userId';
  static String updateUser(final String userId) => '$baseUrl/user/$userId';
  static String resendInvitationUser = "$baseUrl/invite/resend-invite";
  static String updateUserProfile = "$baseUrl/user";
  static String fetchUserByID(final String userId) => '$baseUrl/user/$userId';
  static String exportUsers = '$baseUrl/user/export-all-users';

  //Invite User APIs
  static String inviteUser = '$baseUrl/invite/send-invite';
  static String acceptInvite = '$baseUrl/invite/accept-invite';
}

class KApiResponseCodes {
  static const int statusUnauthorisedAccess = 401;
  static const int statusServiceUnavailable = 503;
  static const int statusForbidden = 403;
  static const int statusMalformed = 401;
  static const int statusRequestTimeOut = 408;
  static const int requestConflict = 409;
  static const int statusNotFound = 404;
}
