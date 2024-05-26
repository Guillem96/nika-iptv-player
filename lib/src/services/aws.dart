import 'package:aws_secretsmanager_api/secretsmanager-2017-10-17.dart';

class AWSSecretsManager {
  late SecretsManager sm;

  AWSSecretsManager(
      {required String region,
      required String awsAccessKeyId,
      required String awsSecretKey}) {
    sm = SecretsManager(
        region: region,
        credentials: AwsClientCredentials(
            accessKey: awsAccessKeyId, secretKey: awsSecretKey));
  }

  Future<String?> fetchSecret(String secretId) async {
    final secretResponse = await sm.getSecretValue(secretId: secretId);
    return secretResponse.secretString;
  }
}
