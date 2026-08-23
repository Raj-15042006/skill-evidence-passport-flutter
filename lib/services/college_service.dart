import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/college_model.dart';

const List<IndianCollege> curatedColleges = [
  IndianCollege(
    id: 'c-iitb',
    name: 'Indian Institute of Technology Bombay (IIT Bombay)',
    city: 'Mumbai',
    state: 'Maharashtra',
    district: 'Mumbai Suburban',
    category: 'IIT',
    tier: 'Tier 1',
    addressLine1: 'Main Gate Rd, IIT Area, Powai',
    pinCode: '400076',
  ),
  IndianCollege(
    id: 'c-iitd',
    name: 'Indian Institute of Technology Delhi (IIT Delhi)',
    city: 'New Delhi',
    state: 'Delhi',
    district: 'South Delhi',
    category: 'IIT',
    tier: 'Tier 1',
    addressLine1: 'Hauz Khas',
    pinCode: '110016',
  ),
  IndianCollege(
    id: 'c-iitm',
    name: 'Indian Institute of Technology Madras (IIT Madras)',
    city: 'Chennai',
    state: 'Tamil Nadu',
    district: 'Chennai',
    category: 'IIT',
    tier: 'Tier 1',
    addressLine1: 'Sardar Patel Road',
    pinCode: '600036',
  ),
  IndianCollege(
    id: 'c-iitkgp',
    name: 'Indian Institute of Technology Kharagpur (IIT Kharagpur)',
    city: 'Kharagpur',
    state: 'West Bengal',
    district: 'Paschim Medinipur',
    category: 'IIT',
    tier: 'Tier 1',
    addressLine1: 'Kharagpur',
    pinCode: '721302',
  ),
  IndianCollege(
    id: 'c-iitr',
    name: 'Indian Institute of Technology Roorkee (IIT Roorkee)',
    city: 'Roorkee',
    state: 'Uttarakhand',
    district: 'Haridwar',
    category: 'IIT',
    tier: 'Tier 1',
    addressLine1: 'Roorkee',
    pinCode: '247667',
  ),
  IndianCollege(
    id: 'c-iitg',
    name: 'Indian Institute of Technology Guwahati (IIT Guwahati)',
    city: 'Guwahati',
    state: 'Assam',
    district: 'Kamrup',
    category: 'IIT',
    tier: 'Tier 1',
    addressLine1: 'Amingaon',
    pinCode: '781039',
  ),
  IndianCollege(
    id: 'c-iith',
    name: 'Indian Institute of Technology Hyderabad (IIT Hyderabad)',
    city: 'Sangareddy',
    state: 'Telangana',
    district: 'Sangareddy',
    category: 'IIT',
    tier: 'Tier 1',
    addressLine1: 'Kandi',
    pinCode: '502285',
  ),
  IndianCollege(
    id: 'c-iisc',
    name: 'Indian Institute of Science Bangalore (IISc)',
    city: 'Bengaluru',
    state: 'Karnataka',
    district: 'Bengaluru Urban',
    category: 'Central Univ',
    tier: 'Tier 1',
    addressLine1: 'CV Raman Rd',
    pinCode: '560012',
  ),
  IndianCollege(
    id: 'c-nitt',
    name: 'National Institute of Technology Tiruchirappalli (NIT Trichy)',
    city: 'Tiruchirappalli',
    state: 'Tamil Nadu',
    district: 'Tiruchirappalli',
    category: 'NIT',
    tier: 'Tier 1',
    addressLine1: 'Tanjore Main Road, National Highway 67',
    pinCode: '620015',
  ),
  IndianCollege(
    id: 'c-nitk',
    name: 'National Institute of Technology Karnataka Surathkal (NITK)',
    city: 'Mangaluru',
    state: 'Karnataka',
    district: 'Dakshina Kannada',
    category: 'NIT',
    tier: 'Tier 1',
    addressLine1: 'NH 66, Srinivasnagar, Surathkal',
    pinCode: '575025',
  ),
  IndianCollege(
    id: 'c-nitw',
    name: 'National Institute of Technology Warangal (NIT Warangal)',
    city: 'Warangal',
    state: 'Telangana',
    district: 'Warangal Urban',
    category: 'NIT',
    tier: 'Tier 1',
    addressLine1: 'Fatima Nagar',
    pinCode: '506004',
  ),
  IndianCollege(
    id: 'c-iiith',
    name: 'International Institute of Information Technology Hyderabad (IIIT-H)',
    city: 'Hyderabad',
    state: 'Telangana',
    district: 'Hyderabad',
    category: 'IIIT',
    tier: 'Tier 1',
    addressLine1: 'Gachibowli',
    pinCode: '500032',
  ),
  IndianCollege(
    id: 'c-iiitb',
    name: 'International Institute of Information Technology Bangalore (IIIT-B)',
    city: 'Bengaluru',
    state: 'Karnataka',
    district: 'Bengaluru Urban',
    category: 'IIIT',
    tier: 'Tier 1',
    addressLine1: '26/C, Electronic City',
    pinCode: '560100',
  ),
  IndianCollege(
    id: 'c-bits-pilani',
    name: 'Birla Institute of Technology and Science (BITS Pilani)',
    city: 'Pilani',
    state: 'Rajasthan',
    district: 'Jhunjhunu',
    category: 'Private',
    tier: 'Tier 1',
    addressLine1: 'Vidya Vihar',
    pinCode: '333031',
  ),
  IndianCollege(
    id: 'c-dtu',
    name: 'Delhi Technological University (DTU)',
    city: 'New Delhi',
    state: 'Delhi',
    district: 'North West Delhi',
    category: 'State Univ',
    tier: 'Tier 1',
    addressLine1: 'Bawana Rd, Shahbad Daulatpur',
    pinCode: '110042',
  ),
  IndianCollege(
    id: 'c-nsut',
    name: 'Netaji Subhas University of Technology (NSUT)',
    city: 'New Delhi',
    state: 'Delhi',
    district: 'South West Delhi',
    category: 'State Univ',
    tier: 'Tier 1',
    addressLine1: 'Sector 3, Dwarka',
    pinCode: '110078',
  ),
  IndianCollege(
    id: 'c-vjti',
    name: 'Veermata Jijabai Technological Institute (VJTI)',
    city: 'Mumbai',
    state: 'Maharashtra',
    district: 'Mumbai',
    category: 'State Univ',
    tier: 'Tier 1',
    addressLine1: 'Matunga',
    pinCode: '400019',
  ),
  IndianCollege(
    id: 'c-coep',
    name: 'College of Engineering Pune (COEP Technological University)',
    city: 'Pune',
    state: 'Maharashtra',
    district: 'Pune',
    category: 'State Univ',
    tier: 'Tier 1',
    addressLine1: 'Wellesley Rd, Shivajinagar',
    pinCode: '411005',
  ),
  IndianCollege(
    id: 'c-rvce',
    name: 'RV College of Engineering (RVCE)',
    city: 'Bengaluru',
    state: 'Karnataka',
    district: 'Bengaluru Urban',
    category: 'Autonomous',
    tier: 'Tier 2',
    addressLine1: 'Mysore Road',
    pinCode: '560059',
  ),
  IndianCollege(
    id: 'c-psg',
    name: 'PSG College of Technology',
    city: 'Coimbatore',
    state: 'Tamil Nadu',
    district: 'Coimbatore',
    category: 'Autonomous',
    tier: 'Tier 2',
    addressLine1: 'Avinashi Rd, Peelamedu',
    pinCode: '641004',
  ),
  IndianCollege(
    id: 'c-vit',
    name: 'Vellore Institute of Technology (VIT)',
    city: 'Vellore',
    state: 'Tamil Nadu',
    district: 'Vellore',
    category: 'Private',
    tier: 'Tier 2',
    addressLine1: 'Katpadi',
    pinCode: '632014',
  ),
  IndianCollege(
    id: 'c-manipal',
    name: 'Manipal Institute of Technology (MIT Manipal)',
    city: 'Manipal',
    state: 'Karnataka',
    district: 'Udupi',
    category: 'Private',
    tier: 'Tier 2',
    addressLine1: 'Udupi - Karkala Rd',
    pinCode: '576104',
  ),
  IndianCollege(
    id: 'c-thapar',
    name: 'Thapar Institute of Engineering and Technology (TIET)',
    city: 'Patiala',
    state: 'Punjab',
    district: 'Patiala',
    category: 'Deemed Univ',
    tier: 'Tier 2',
    addressLine1: 'Bhadson Rd',
    pinCode: '147004',
  ),
];

class CollegeService {
  static List<IndianCollege> searchLocalColleges(String query, {int limit = 30}) {
    final cleanQuery = query.trim().toLowerCase();
    if (cleanQuery.isEmpty) {
      return curatedColleges.take(limit).toList();
    }

    final terms = cleanQuery.split(RegExp(r'\s+'));

    return curatedColleges.where((c) {
      final combined = '${c.name} ${c.city} ${c.state} ${c.district ?? ''} ${c.category} ${c.tier}'.toLowerCase();
      return terms.every((term) => combined.contains(term));
    }).take(limit).toList();
  }

  static Future<List<IndianCollege>> fetchColleges({
    required String query,
    int limit = 30,
    String? supabaseUrl,
    String? supabaseAnonKey,
  }) async {
    final clean = query.trim();

    // If Supabase credentials are provided, attempt PostgreSQL RPC trigram search
    if (supabaseUrl != null && supabaseAnonKey != null && supabaseUrl.isNotEmpty) {
      try {
        final uri = Uri.parse('$supabaseUrl/rest/v1/rpc/search_indian_colleges');
        final response = await http.post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'apikey': supabaseAnonKey,
            'Authorization': 'Bearer $supabaseAnonKey',
          },
          body: jsonEncode({'search_term': clean, 'max_limit': limit}),
        ).timeout(const Duration(milliseconds: 3000));

        if (response.statusCode == 200) {
          final List<dynamic> list = jsonDecode(response.body) as List<dynamic>;
          if (list.isNotEmpty) {
            return list.map((item) => IndianCollege.fromJson(item as Map<String, dynamic>)).toList();
          }
        }
      } catch (_) {
        // Fallback to local
      }
    }

    return searchLocalColleges(clean, limit: limit);
  }
}
