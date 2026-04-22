import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

class Pharmacy {
  final String name;
  final String city;
  final String address;
  final String lat;
  final String lng;

  Pharmacy({required this.name, required this.city, required this.address, required this.lat, required this.lng});
}

class PharmacyLocatorScreen extends StatefulWidget {
  const PharmacyLocatorScreen({super.key});

  @override
  State<PharmacyLocatorScreen> createState() => _PharmacyLocatorScreenState();
}

class _PharmacyLocatorScreenState extends State<PharmacyLocatorScreen> {
  final List<Pharmacy> _pharmacies = [
    Pharmacy(name: 'Pharmacie du Port', city: 'Casablanca', address: 'Boulevard de la Corniche', lat: '33.6000', lng: '-7.6333'),
    Pharmacy(name: 'Pharmacie Royale', city: 'Rabat', address: 'Avenue Mohammed V', lat: '34.0209', lng: '-6.8416'),
    Pharmacy(name: 'Pharmacie Majorelle', city: 'Marrakech', address: 'Rue Yves Saint Laurent', lat: '31.6416', lng: '-8.0033'),
    Pharmacy(name: 'Pharmacie de la Plage', city: 'Agadir', address: 'Secteur Touristique', lat: '30.4278', lng: '-9.5981'),
    Pharmacy(name: 'Pharmacie Ibn Sina', city: 'Tanger', address: 'Place des Nations', lat: '35.7595', lng: '-5.8340'),
  ];

  String _searchQuery = '';

  void _openMaps(String lat, String lng) async {
    final Uri url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredPharmacies = _pharmacies.where((p) => 
      p.name.toLowerCase().contains(_searchQuery.toLowerCase()) || 
      p.city.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        title: Text('Partenaires A2S', style: GoogleFonts.outfit(color: const Color(0xFF2E7D32), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2E7D32)),
      ),
      body: Column(
        children: [
          _buildSearchBox(),
          Expanded(
            child: filteredPharmacies.isEmpty
                ? _buildNoResults()
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: filteredPharmacies.length,
                    itemBuilder: (context, index) {
                      return _buildPharmacyCard(filteredPharmacies[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBox() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
      ),
      child: TextField(
        onChanged: (value) => setState(() => _searchQuery = value),
        style: const TextStyle(color: Colors.black87),
        decoration: InputDecoration(
          hintText: 'Rechercher votre ville...',
          hintStyle: const TextStyle(color: Colors.black26),
          prefixIcon: const Icon(Icons.search, color: Color(0xFF2E7D32)),
          filled: true,
          fillColor: const Color(0xFFF0F0F0),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildPharmacyCard(Pharmacy pharmacy) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.green.withOpacity(0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(Icons.local_pharmacy, color: Color(0xFF2E7D32), size: 30),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pharmacy.name,
                  style: GoogleFonts.outfit(color: const Color(0xFF2E7D32), fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  pharmacy.city,
                  style: GoogleFonts.outfit(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 5),
                Text(
                  pharmacy.address,
                  style: GoogleFonts.outfit(color: Colors.black38, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _openMaps(pharmacy.lat, pharmacy.lng),
            icon: const Icon(Icons.directions, color: Color(0xFF2E7D32), size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off, size: 60, color: Colors.grey),
          const SizedBox(height: 20),
          Text(
            'Aucune pharmacie trouvée',
            style: GoogleFonts.outfit(color: Colors.grey[400], fontSize: 16),
          ),
        ],
      ),
    );
  }
}
