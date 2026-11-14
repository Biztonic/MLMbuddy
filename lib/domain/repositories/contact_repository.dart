import 'package:mlmbuddy/domain/models/contact_lead.dart';

abstract class ContactRepository {
  Future<List<ContactLead>> getContacts();
  Future<ContactLead?> getContactById(String id);
  Future<void> addContact(ContactLead contact);
  Future<void> addContacts(List<ContactLead> contacts);
  Future<void> updateContact(ContactLead contact);
  Future<void> deleteContact(String id);
  Future<List<ContactLead>> getDueFollowups();
  Future<List<ContactLead>> getDueRepurchases();
}
