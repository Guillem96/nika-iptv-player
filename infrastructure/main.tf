module "secrets_manager" {
  source        = "terraform-aws-modules/secrets-manager/aws"
  name_prefix   = "nika-iptv-settings"
  secret_string = file("./config.json")
}

resource "aws_iam_user" "user" {
  name = "nika-secrets-reader"
}

resource "aws_iam_access_key" "user_access_key" {
  user = aws_iam_user.user.name
}

data "aws_iam_policy_document" "ro" {
  statement {
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [module.secrets_manager.secret_arn]
  }
}

resource "aws_iam_user_policy" "lb_ro" {
  name   = "nika-iptv-read-policy"
  user   = aws_iam_user.user.name
  policy = data.aws_iam_policy_document.ro.json
}

output "access_key_id" {
  value     = aws_iam_access_key.user_access_key.id
  sensitive = true
}

output "access_key_secret" {
  value     = aws_iam_access_key.user_access_key.secret
  sensitive = true
}

output "secret_id" {
  value     = module.secrets_manager.secret_idnika-iptv-settings20240526135701751200000001-u6ZnKx
}
