import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart';
import 'package:university_laba_app/config/Environment.dart';

class AppwriteService {
  static late final Client client;
  static late final Account account;
  static late final User user;
  static late final Databases databases;

  static void init() async {
    client = Client()
        .setEndpoint(Environment.appwritePublicEndpoint)
        .setProject(Environment.appwriteProjectId);

    account = Account(client);
    databases = Databases(client);
  }
}
