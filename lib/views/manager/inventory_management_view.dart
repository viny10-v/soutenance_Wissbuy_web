import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart'; // Importation nécessaire
import 'package:image_picker/image_picker.dart';
import 'package:google_fonts/google_fonts.dart';
import '../components/manager_sidebar.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class InventoryManagementView extends StatefulWidget {
  const InventoryManagementView({super.key});

  @override
  State<InventoryManagementView> createState() => _InventoryManagementViewState();
}

class _InventoryManagementViewState extends State<InventoryManagementView> {
  final _searchController = TextEditingController();
  String _filter = "";

  // --- FONCTION POUR UPLOADER L'IMAGE ET OBTENIR UN LIEN PERMANENT ---
Future<String> _uploadImageToStorage(XFile pickedFile) async {
  try {
    // 1. Ta clé API récupérée sur ImgBB
    const String apiKey = "83514c6865caa1b2b2f51c220cb2099e"; 

    // 2. Préparation de la requête
    var request = http.MultipartRequest(
      'POST', 
      Uri.parse('https://api.imgbb.com/1/upload?key=$apiKey')
    );

    // 3. Lecture des bytes de l'image (obligatoire pour le Web)
    var bytes = await pickedFile.readAsBytes();
    var multipartFile = http.MultipartFile.fromBytes(
      'image', 
      bytes, 
      filename: pickedFile.name
    );
    
    request.files.add(multipartFile);

    // 4. Envoi et récupération de la réponse
    var response = await request.send();
    
    if (response.statusCode == 200) {
      var responseData = await response.stream.bytesToString();
      var jsonResponse = jsonDecode(responseData);
      // On récupère l'URL directe de l'image
      return jsonResponse['data']['url']; 
    } else {
      debugPrint("Erreur ImgBB : ${response.statusCode}");
      return "";
    }
  } catch (e) {
    debugPrint("Erreur lors de l'upload ImgBB : $e");
    return "";
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FE),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showProductForm(context),
        backgroundColor: const Color(0xFFFF6600),
        icon: const Icon(Icons.add_box_rounded, color: Colors.white),
        label: const Text("NOUVEAU PRODUIT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: Row(
        children: [
          const ManagerSidebar(currentRoute: '/manager_inventory'),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(35),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 30),
                  _buildSearchBar(),
                  const SizedBox(height: 25),
                  Expanded(child: _buildProductGrid()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- LES COMPOSANTS UI ---
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Gestion des Stocks",
            style: GoogleFonts.plusJakartaSans(fontSize: 32, fontWeight: FontWeight.w800, color: const Color(0xFF1B2559))),
        const Text("Contrôlez l'inventaire et les produits du système Wissbuy.", style: TextStyle(color: Colors.grey, fontSize: 16)),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)]),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _filter = val.toLowerCase()),
        decoration: InputDecoration(
          hintText: "Rechercher un produit...",
          prefixIcon: const Icon(Icons.search, color: Color(0xFFFF6600)),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildProductGrid() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final products = snapshot.data!.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          return (data['nom'] ?? "").toString().toLowerCase().contains(_filter);
        }).toList();

        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, crossAxisSpacing: 25, mainAxisSpacing: 25, childAspectRatio: 0.8),
          itemCount: products.length,
          itemBuilder: (context, index) {
            var product = products[index].data() as Map<String, dynamic>;
            return _buildProductCard(product, products[index].id);
          },
        );
      },
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product, String docId) {
    String imageUrl = product['image_url'] ?? "";
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15)],
      ),
      child: Column(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: imageUrl.isNotEmpty && imageUrl.startsWith('http')
                  ? Image.network(imageUrl, width: double.infinity, fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.broken_image, size: 50))
                  : Container(color: Colors.grey[100], child: const Icon(Icons.image, size: 50)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product['nom'] ?? "Produit", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text("${product['prix']} CFA", style: const TextStyle(color: Color(0xFFFF6600), fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text("Stock: ${product['quantite']}", style: TextStyle(color: (product['quantite'] < 5) ? Colors.red : Colors.green)),
                    Row(
                      children: [
                        IconButton(icon: const Icon(Icons.edit, size: 18, color: Colors.blue), onPressed: () => _showProductForm(context, product: product, docId: docId)),
                        IconButton(icon: const Icon(Icons.delete, size: 18, color: Colors.red), onPressed: () => _confirmDelete(docId)),
                      ],
                    )
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  // --- LE FORMULAIRE FLOTTANT AVEC GESTION D'UPLOAD ---
  void _showProductForm(BuildContext context, {Map<String, dynamic>? product, String? docId}) {
    final nameController = TextEditingController(text: product?['nom']);
    final priceController = TextEditingController(text: product?['prix']?.toString());
    final qtyController = TextEditingController(text: product?['quantite']?.toString());
    final urlController = TextEditingController(text: product?['image_url']);
    XFile? tempPickedFile;
    bool isUploading = false;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black.withOpacity(0.4),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Center(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: Container(
                  width: 500,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
                  child: Material(
                    color: Colors.transparent,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(docId == null ? "Nouveau Produit" : "Modifier Produit", 
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1B2559))),
                          const SizedBox(height: 20),
                          
                          // Sélection d'image
                          GestureDetector(
                            onTap: () async {
                              final img = await ImagePicker().pickImage(source: ImageSource.gallery);
                              if (img != null) {
                                setDialogState(() {
                                  tempPickedFile = img;
                                  urlController.clear();
                                });
                              }
                            },
                            child: Container(
                              height: 150, width: double.infinity,
                              decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(15)),
                              child: tempPickedFile != null 
                                ? ClipRRect(borderRadius: BorderRadius.circular(15), child: kIsWeb ? Image.network(tempPickedFile!.path) : Image.file(File(tempPickedFile!.path), fit: BoxFit.cover))
                                : (urlController.text.isNotEmpty ? Image.network(urlController.text) : const Icon(Icons.add_a_photo, size: 40)),
                            ),
                          ),
                          const SizedBox(height: 15),
                          _buildField(urlController, "Lien URL de l'image (Optionnel)", Icons.link),
                          const SizedBox(height: 15),
                          _buildField(nameController, "Nom du produit", Icons.shopping_bag),
                          const SizedBox(height: 15),
                          Row(
                            children: [
                              Expanded(child: _buildField(priceController, "Prix (CFA)", Icons.money, isNumber: true)),
                              const SizedBox(width: 15),
                              Expanded(child: _buildField(qtyController, "Quantité", Icons.inventory, isNumber: true)),
                            ],
                          ),
                          const SizedBox(height: 30),
                          
                          isUploading 
                            ? const CircularProgressIndicator(color: Color(0xFFFF6600))
                            : SizedBox(
                                width: double.infinity, height: 55,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6600), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                                  onPressed: () async {
                                    setDialogState(() => isUploading = true);

                                    String finalImageUrl = urlController.text;

                                    // Si l'utilisateur a sélectionné un fichier local, on l'uploade
                                    if (tempPickedFile != null) {
                                      finalImageUrl = await _uploadImageToStorage(tempPickedFile!);
                                    }

                                    final data = {
                                      'nom': nameController.text,
                                      'prix': int.tryParse(priceController.text) ?? 0,
                                      'quantite': int.tryParse(qtyController.text) ?? 0,
                                      'image_url': finalImageUrl,
                                    };

                                    if (docId == null) {
                                      await FirebaseFirestore.instance.collection('products').add(data);
                                    } else {
                                      await FirebaseFirestore.instance.collection('products').doc(docId).update(data);
                                    }
                                    
                                    if (mounted) Navigator.pop(context);
                                  },
                                  child: const Text("ENREGISTRER LE PRODUIT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                ),
                              ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }
        );
      },
    );
  }

  Widget _buildField(TextEditingController controller, String label, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF1B2559), size: 20),
        filled: true, fillColor: const Color(0xFFF4F7FE),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }

  void _confirmDelete(String docId) {
    showDialog(context: context, builder: (context) => AlertDialog(
      title: const Text("Supprimer ?"),
      content: const Text("Voulez-vous retirer ce produit de l'inventaire ?"),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("ANNULER")),
        TextButton(onPressed: () { 
          FirebaseFirestore.instance.collection('products').doc(docId).delete();
          Navigator.pop(context);
        }, child: const Text("SUPPRIMER", style: TextStyle(color: Colors.red))),
      ],
    ));
  }
}