enum UserRole {
  employee("employee", "Employee"),
  manager("manager", "Manager"),
  admin("admin", "Admin");

  const UserRole(this.role, this.title);
  final String role;
  final String title;
}

enum DashboardManageLaneOption {
  primaryCampaign("Primary Campaign"),
  topic("Topic"),
  startDate("Start Date"),
  endDate("End Date");

  const DashboardManageLaneOption(this.label);
  final String label;
}

enum TacticManageLaneOption {
  startDate("Start Date"),
  endDate("End Date");

  const TacticManageLaneOption(this.label);
  final String label;
}

enum CampaignNameManageLaneOption {
  region("Region"),
  emailGroup("Email Group"),
  startDate("Start Date"),
  endDate("End Date");

  const CampaignNameManageLaneOption(this.label);
  final String label;
}

enum Status {
  all("all", "All"),
  approved("accepted", "Accepted"),
  draft("draft", "Draft"),
  inReview("in-review", "In-Review"),
  rejected("rejected", "Rejected");

  const Status(this.status, this.title);
  final String status;
  final String title;
}

enum PageMode { add, edit }
