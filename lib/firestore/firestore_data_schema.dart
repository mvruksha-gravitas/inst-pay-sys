// Firestore data schema for Institution Payment System
// This file defines the structure of documents stored in Firestore

// Institution Registration Request Schema
class InstitutionRegistrationSchema {
  static const String collectionName = 'institutions';
  
  // Document fields
  static const String id = 'id';
  static const String institutionName = 'institution_name';
  static const String personName = 'person_name';
  static const String phoneNumber = 'phone_number';
  static const String email = 'email';
  static const String status = 'status'; // 'pending', 'approved', 'rejected'
  static const String createdAt = 'created_at';
  static const String updatedAt = 'updated_at';
  static const String approvedAt = 'approved_at';
  static const String rejectedAt = 'rejected_at';
  static const String adminNotes = 'admin_notes';
  
  // Generated fields for approved institutions
  static const String uniqueInstitutionId = 'unique_institution_id';
  static const String loginCredentials = 'login_credentials';
  
  // Possible status values
  static const String statusPending = 'pending';
  static const String statusApproved = 'approved';
  static const String statusRejected = 'rejected';
}

// Admin Configuration Schema
class AdminConfigSchema {
  static const String collectionName = 'admin_config';
  
  // Document fields
  static const String institutionIdCounter = 'institution_id_counter';
  static const String lastUpdated = 'last_updated';
}

// Sample document structure for institutions collection:
/*
{
  "id": "auto-generated-document-id",
  "institution_name": "XYZ University",
  "person_name": "John Doe",
  "phone_number": "+1234567890",
  "email": "john@xyzuniversity.edu",
  "status": "pending",
  "created_at": "TIMESTAMP",
  "updated_at": "TIMESTAMP",
  "approved_at": null,
  "rejected_at": null,
  "admin_notes": "",
  "unique_institution_id": null,
  "login_credentials": null
}
*/

// Sample document structure for approved institution:
/*
{
  "id": "auto-generated-document-id",
  "institution_name": "XYZ University",
  "person_name": "John Doe",
  "phone_number": "+1234567890",
  "email": "john@xyzuniversity.edu",
  "status": "approved",
  "created_at": "TIMESTAMP",
  "updated_at": "TIMESTAMP",
  "approved_at": "TIMESTAMP",
  "rejected_at": null,
  "admin_notes": "Approved after verification",
  "unique_institution_id": "INST-2024-001",
  "login_credentials": {
    "username": "xyz_university",
    "password": "temp_pass_123"
  }
}
*/