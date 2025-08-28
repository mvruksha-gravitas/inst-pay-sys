import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:institutation_payment_system/models/institution_models.dart';
import 'package:institutation_payment_system/firestore/firestore_data_schema.dart';

class FirebaseInstitutionRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Get reference to institutions collection
  CollectionReference<Map<String, dynamic>> get _institutionsRef =>
      _firestore.collection(InstitutionRegistrationSchema.collectionName);

  // Submit a new institution registration request
  Future<String> submitInstitutionRequest({
    required String institutionName,
    required String personName,
    required String phoneNumber,
    required String email,
  }) async {
    try {
      final now = DateTime.now();
      final docRef = await _institutionsRef.add({
        InstitutionRegistrationSchema.institutionName: institutionName,
        InstitutionRegistrationSchema.personName: personName,
        InstitutionRegistrationSchema.phoneNumber: phoneNumber,
        InstitutionRegistrationSchema.email: email,
        InstitutionRegistrationSchema.status: InstitutionRegistrationSchema.statusPending,
        InstitutionRegistrationSchema.createdAt: Timestamp.fromDate(now),
        InstitutionRegistrationSchema.updatedAt: Timestamp.fromDate(now),
        InstitutionRegistrationSchema.approvedAt: null,
        InstitutionRegistrationSchema.rejectedAt: null,
        InstitutionRegistrationSchema.adminNotes: '',
        InstitutionRegistrationSchema.uniqueInstitutionId: null,
        InstitutionRegistrationSchema.loginCredentials: null,
      });
      
      // Update the document with its own ID
      await docRef.update({
        InstitutionRegistrationSchema.id: docRef.id,
      });
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to submit institution request: $e');
    }
  }

  // Get all pending institution requests
  Future<List<InstitutionRequestModel>> getPendingRequests() async {
    try {
      final querySnapshot = await _institutionsRef
          .where(InstitutionRegistrationSchema.status, isEqualTo: InstitutionRegistrationSchema.statusPending)
          .orderBy(InstitutionRegistrationSchema.createdAt, descending: true)
          .limit(50)
          .get();

      return querySnapshot.docs
          .map((doc) => InstitutionRequestModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch pending requests: $e');
    }
  }

  // Get all approved institutions
  Future<List<InstitutionRequestModel>> getApprovedInstitutions() async {
    try {
      final querySnapshot = await _institutionsRef
          .where(InstitutionRegistrationSchema.status, isEqualTo: InstitutionRegistrationSchema.statusApproved)
          .orderBy(InstitutionRegistrationSchema.createdAt, descending: true)
          .limit(50)
          .get();

      return querySnapshot.docs
          .map((doc) => InstitutionRequestModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch approved institutions: $e');
    }
  }

  // Approve an institution request
  Future<void> approveInstitutionRequest({
    required String documentId,
    required String uniqueInstitutionId,
    required GeneratedCredentials credentials,
    String? adminNotes,
  }) async {
    try {
      final now = DateTime.now();
      await _institutionsRef.doc(documentId).update({
        InstitutionRegistrationSchema.status: InstitutionRegistrationSchema.statusApproved,
        InstitutionRegistrationSchema.updatedAt: Timestamp.fromDate(now),
        InstitutionRegistrationSchema.approvedAt: Timestamp.fromDate(now),
        InstitutionRegistrationSchema.uniqueInstitutionId: uniqueInstitutionId,
        InstitutionRegistrationSchema.loginCredentials: credentials.toMap(),
        InstitutionRegistrationSchema.adminNotes: adminNotes ?? 'Approved',
      });
    } catch (e) {
      throw Exception('Failed to approve institution request: $e');
    }
  }

  // Reject an institution request
  Future<void> rejectInstitutionRequest({
    required String documentId,
    String? adminNotes,
  }) async {
    try {
      final now = DateTime.now();
      await _institutionsRef.doc(documentId).update({
        InstitutionRegistrationSchema.status: InstitutionRegistrationSchema.statusRejected,
        InstitutionRegistrationSchema.updatedAt: Timestamp.fromDate(now),
        InstitutionRegistrationSchema.rejectedAt: Timestamp.fromDate(now),
        InstitutionRegistrationSchema.adminNotes: adminNotes ?? 'Rejected',
      });
    } catch (e) {
      throw Exception('Failed to reject institution request: $e');
    }
  }

  // Stream of pending requests for real-time updates
  Stream<List<InstitutionRequestModel>> getPendingRequestsStream() {
    return _institutionsRef
        .where(InstitutionRegistrationSchema.status, isEqualTo: InstitutionRegistrationSchema.statusPending)
        .orderBy(InstitutionRegistrationSchema.createdAt, descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => InstitutionRequestModel.fromFirestore(doc))
            .toList());
  }

  // Stream of approved institutions for real-time updates
  Stream<List<InstitutionRequestModel>> getApprovedInstitutionsStream() {
    return _institutionsRef
        .where(InstitutionRegistrationSchema.status, isEqualTo: InstitutionRegistrationSchema.statusApproved)
        .orderBy(InstitutionRegistrationSchema.createdAt, descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => InstitutionRequestModel.fromFirestore(doc))
            .toList());
  }

  // Generate unique institution ID
  Future<String> generateUniqueInstitutionId() async {
    try {
      final counterRef = _firestore.collection(AdminConfigSchema.collectionName).doc('counter');
      
      return await _firestore.runTransaction<String>((transaction) async {
        final counterDoc = await transaction.get(counterRef);
        
        int currentCounter = 1;
        if (counterDoc.exists) {
          currentCounter = (counterDoc.data()?[AdminConfigSchema.institutionIdCounter] ?? 0) + 1;
        }
        
        // Update counter
        transaction.set(counterRef, {
          AdminConfigSchema.institutionIdCounter: currentCounter,
          AdminConfigSchema.lastUpdated: Timestamp.fromDate(DateTime.now()),
        });
        
        // Generate ID in format: INST-YYYY-XXX
        final year = DateTime.now().year;
        final paddedCounter = currentCounter.toString().padLeft(3, '0');
        return 'INST-$year-$paddedCounter';
      });
    } catch (e) {
      throw Exception('Failed to generate unique institution ID: $e');
    }
  }

  // Generate credentials
  GeneratedCredentials generateCredentials(String institutionName) {
    final username = institutionName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), '')
        .replaceAll(' ', '_')
        .substring(0, institutionName.length > 20 ? 20 : institutionName.length);
    
    final password = 'temp_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    
    return GeneratedCredentials(username: username, password: password);
  }
}