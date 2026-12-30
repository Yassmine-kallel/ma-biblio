
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/service.dart';

class ServiceService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  // Ajouter un service
  Future<void> addService(Service service) async {
    final docRef = _firestore.collection('services').doc();

    final newService = Service(
      id: docRef.id,
      name: service.name,
      description: service.description,
      price: service.price,
      imageUrl: service.imageUrl,
      professionalId: service.professionalId,
      category: service.category, // AJOUTÉ
    );

    await docRef.set(newService.toMap());
  }

  // Afficher tous les services
  Stream<List<Service>> getAllServices() {
    return _firestore
        .collection('services')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Service.fromMap(doc.data());
      }).toList();
    });
  }

  // Afficher les services d'un professionnel
  Stream<List<Service>> getProfessionalServices(
    String professionalId,
  ) {
    return _firestore
        .collection('services')
        .where(
          'professionalId',
          isEqualTo: professionalId,
        )
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Service.fromMap(doc.data());
      }).toList();
    });
  }

  // Modifier un service
  Future<void> updateService(Service service) async {
    await _firestore
        .collection('services')
        .doc(service.id)
        .update(service.toMap());
  }

  // Supprimer un service
  Future<void> deleteService(String serviceId) async {
    await _firestore
        .collection('services')
        .doc(serviceId)
        .delete();
  }
}
