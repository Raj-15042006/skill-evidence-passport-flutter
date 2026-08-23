enum IssuerCategory {
  mnc,
  platform,
  indianUniversity,
  globalUniversity;

  String get displayName {
    switch (this) {
      case IssuerCategory.mnc:
        return 'Global MNC / Enterprise';
      case IssuerCategory.platform:
        return 'Accredited MOOC Platform';
      case IssuerCategory.indianUniversity:
        return 'Premier Indian University (IIT/NIT/IISc)';
      case IssuerCategory.globalUniversity:
        return 'Global Tier-1 University';
    }
  }

  static IssuerCategory fromString(String val) {
    switch (val.toUpperCase()) {
      case 'MNC':
        return IssuerCategory.mnc;
      case 'PLATFORM':
        return IssuerCategory.platform;
      case 'INDIAN_UNIVERSITY':
        return IssuerCategory.indianUniversity;
      case 'GLOBAL_UNIVERSITY':
        return IssuerCategory.globalUniversity;
      default:
        return IssuerCategory.mnc;
    }
  }

  String toJson() {
    switch (this) {
      case IssuerCategory.mnc:
        return 'MNC';
      case IssuerCategory.platform:
        return 'PLATFORM';
      case IssuerCategory.indianUniversity:
        return 'INDIAN_UNIVERSITY';
      case IssuerCategory.globalUniversity:
        return 'GLOBAL_UNIVERSITY';
    }
  }
}

class CertificateIssuer {
  final String id;
  final String name;
  final IssuerCategory category;
  final String logoUrl;
  final String brandColor;
  final String verificationEndpoint;

  const CertificateIssuer({
    required this.id,
    required this.name,
    required this.category,
    required this.logoUrl,
    required this.brandColor,
    required this.verificationEndpoint,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category.toJson(),
      'logoUrl': logoUrl,
      'brandColor': brandColor,
      'verificationEndpoint': verificationEndpoint,
    };
  }

  factory CertificateIssuer.fromJson(Map<String, dynamic> json) {
    return CertificateIssuer(
      id: json['id'] as String,
      name: json['name'] as String,
      category: IssuerCategory.fromString(json['category'] as String),
      logoUrl: json['logoUrl'] as String,
      brandColor: json['brandColor'] as String,
      verificationEndpoint: json['verificationEndpoint'] as String,
    );
  }
}

class CertificateIssuerInfo {
  final String issuerId;
  final String issuerName;
  final IssuerCategory category;
  final String logoUrl;
  final String brandColor;
  final String credentialId;
  final String signatureStatus;
  final String verificationEndpoint;

  const CertificateIssuerInfo({
    required this.issuerId,
    required this.issuerName,
    required this.category,
    required this.logoUrl,
    required this.brandColor,
    required this.credentialId,
    required this.signatureStatus,
    required this.verificationEndpoint,
  });

  Map<String, dynamic> toJson() {
    return {
      'issuerId': issuerId,
      'issuerName': issuerName,
      'category': category.toJson(),
      'logoUrl': logoUrl,
      'brandColor': brandColor,
      'credentialId': credentialId,
      'signatureStatus': signatureStatus,
      'verificationEndpoint': verificationEndpoint,
    };
  }

  factory CertificateIssuerInfo.fromJson(Map<String, dynamic> json) {
    return CertificateIssuerInfo(
      issuerId: json['issuerId'] as String,
      issuerName: json['issuerName'] as String,
      category: IssuerCategory.fromString(json['category'] as String),
      logoUrl: json['logoUrl'] as String,
      brandColor: json['brandColor'] as String,
      credentialId: json['credentialId'] as String,
      signatureStatus: json['signatureStatus'] as String,
      verificationEndpoint: json['verificationEndpoint'] as String,
    );
  }
}
