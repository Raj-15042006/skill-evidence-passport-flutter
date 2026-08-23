import '../models/issuer_model.dart';

const List<CertificateIssuer> issuerRegistry = [
  // Global MNCs
  CertificateIssuer(
    id: 'google',
    name: 'Google Cloud Platform (GCP)',
    category: IssuerCategory.mnc,
    logoUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/google/google-original.svg',
    brandColor: '#4285F4',
    verificationEndpoint: 'https://www.credly.com/org/google',
  ),
  CertificateIssuer(
    id: 'microsoft',
    name: 'Microsoft Certified Professional (Azure)',
    category: IssuerCategory.mnc,
    logoUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/azure/azure-original.svg',
    brandColor: '#0078D4',
    verificationEndpoint: 'https://learn.microsoft.com/credentials',
  ),
  CertificateIssuer(
    id: 'ibm',
    name: 'IBM Skills Network & AI',
    category: IssuerCategory.mnc,
    logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/5/51/IBM_logo.svg',
    brandColor: '#1F70C1',
    verificationEndpoint: 'https://www.credly.com/org/ibm',
  ),
  CertificateIssuer(
    id: 'aws',
    name: 'Amazon Web Services (AWS Training)',
    category: IssuerCategory.mnc,
    logoUrl: 'https://cdn.jsdelivr.net/gh/devicons/devicon/icons/amazonwebservices/amazonwebservices-plain-wordmark.svg',
    brandColor: '#FF9900',
    verificationEndpoint: 'https://aws.amazon.com/verification',
  ),

  // Accredited Platforms
  CertificateIssuer(
    id: 'coursera',
    name: 'Coursera Verified Certificates',
    category: IssuerCategory.platform,
    logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/9/97/Coursera-Logo_600x600.svg',
    brandColor: '#0056D2',
    verificationEndpoint: 'https://www.coursera.org/verify',
  ),
  CertificateIssuer(
    id: 'nptel',
    name: 'NPTEL / SWAYAM (Govt. of India)',
    category: IssuerCategory.platform,
    logoUrl: 'https://nptel.ac.in/assets/nptel_logo.png',
    brandColor: '#E65100',
    verificationEndpoint: 'https://nptel.ac.in/noc/verify',
  ),

  // Top Indian Universities
  CertificateIssuer(
    id: 'iit_bombay',
    name: 'IIT Bombay (Indian Institute of Technology)',
    category: IssuerCategory.indianUniversity,
    logoUrl: 'https://upload.wikimedia.org/wikipedia/en/1/1d/IIT_Bombay_Logo.svg',
    brandColor: '#00796B',
    verificationEndpoint: 'https://www.iitb.ac.in/verify',
  ),
  CertificateIssuer(
    id: 'iit_delhi',
    name: 'IIT Delhi',
    category: IssuerCategory.indianUniversity,
    logoUrl: 'https://upload.wikimedia.org/wikipedia/en/f/fd/IIT_Delhi_Logo.svg',
    brandColor: '#00897B',
    verificationEndpoint: 'https://home.iitd.ac.in',
  ),
  CertificateIssuer(
    id: 'iisc_bangalore',
    name: 'IISc Bangalore (Indian Institute of Science)',
    category: IssuerCategory.indianUniversity,
    logoUrl: 'https://upload.wikimedia.org/wikipedia/en/7/77/IISc_logo.svg',
    brandColor: '#3F51B5',
    verificationEndpoint: 'https://iisc.ac.in',
  ),

  // Global Tier-1 Universities
  CertificateIssuer(
    id: 'stanford',
    name: 'Stanford Online / Stanford University',
    category: IssuerCategory.globalUniversity,
    logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/b/b5/Seal_of_Leland_Stanford_Junior_University.svg',
    brandColor: '#8C1515',
    verificationEndpoint: 'https://online.stanford.edu/verify',
  ),
  CertificateIssuer(
    id: 'mit',
    name: 'MIT (Massachusetts Institute of Technology)',
    category: IssuerCategory.globalUniversity,
    logoUrl: 'https://upload.wikimedia.org/wikipedia/commons/0/0c/MIT_logo.svg',
    brandColor: '#A31F34',
    verificationEndpoint: 'https://mitxonline.mit.edu/verify',
  ),
];

CertificateIssuer? findIssuerById(String id) {
  try {
    return issuerRegistry.firstWhere((item) => item.id == id);
  } catch (_) {
    return null;
  }
}
