enum AccountType {
  personal,
  enterprise,
}

class PersonalProfileModel {
  final String? firstName;
  final String? lastName;
  final String? country;
  final String? city;
  final String? occupation;
  final String? sustainabilityGoals;

  PersonalProfileModel({
    this.firstName,
    this.lastName,
    this.country,
    this.city,
    this.occupation,
    this.sustainabilityGoals,
  });

  factory PersonalProfileModel.fromJson(Map<String, dynamic> json) {
    return PersonalProfileModel(
      firstName: json['first_name'] as String?,
      lastName: json['last_name'] as String?,
      country: json['country'] as String?,
      city: json['city'] as String?,
      occupation: json['occupation'] as String?,
      sustainabilityGoals: json['sustainability_goals'] as String?,
    );
  }
}

class OrgMembershipModel {
  final String organizationId;
  final String organizationName;
  final String role;
  final String? jobTitle;

  OrgMembershipModel({
    required this.organizationId,
    required this.organizationName,
    required this.role,
    this.jobTitle,
  });

  factory OrgMembershipModel.fromJson(Map<String, dynamic> json) {
    return OrgMembershipModel(
      organizationId: json['organization_id'] as String? ?? '',
      organizationName: json['organization_name'] as String? ?? '',
      role: json['role'] as String? ?? 'VIEWER',
      jobTitle: json['job_title'] as String?,
    );
  }
}

class UserModel {
  final String id;
  final String email;
  final String fullName;
  final AccountType accountType;
  final bool isVerified;
  final PersonalProfileModel? personalProfile;
  final List<OrgMembershipModel> memberships;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.accountType,
    required this.isVerified,
    this.personalProfile,
    this.memberships = const [],
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final typeStr = json['account_type'] as String? ?? 'enterprise';
    final accType = typeStr == 'personal' ? AccountType.personal : AccountType.enterprise;

    PersonalProfileModel? profile;
    if (json['personal_profile'] != null) {
      profile = PersonalProfileModel.fromJson(json['personal_profile'] as Map<String, dynamic>);
    }

    final membershipsList = <OrgMembershipModel>[];
    if (json['memberships'] is List) {
      for (final m in json['memberships']) {
        if (m is Map<String, dynamic>) {
          membershipsList.add(OrgMembershipModel.fromJson(m));
        }
      }
    }

    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
      accountType: accType,
      isVerified: json['is_verified'] as bool? ?? false,
      personalProfile: profile,
      memberships: membershipsList,
    );
  }

  String get organizationName {
    if (memberships.isNotEmpty) {
      return memberships.first.organizationName;
    }
    return '';
  }
}
