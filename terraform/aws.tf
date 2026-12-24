resource "aws_s3_bucket" "immich_backup" {
  bucket = "immich-${var.aws_account_id}-ap-northeast-3-an"
}

resource "aws_s3_bucket_versioning" "immich_backup" {
  bucket = aws_s3_bucket.immich_backup.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "immich_backup" {
  bucket = aws_s3_bucket.immich_backup.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "immich_backup" {
  bucket = aws_s3_bucket.immich_backup.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "immich_backup" {
  bucket = aws_s3_bucket.immich_backup.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "immich_backup" {
  bucket = aws_s3_bucket.immich_backup.id

  rule {
    id     = "immich-backup-lifecycle"
    status = "Enabled"

    filter {
      prefix = ""
    }

    transition {
      days          = 30
      storage_class = "DEEP_ARCHIVE"
    }

    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "DEEP_ARCHIVE"
    }

    noncurrent_version_expiration {
      noncurrent_days = 60
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }
}

resource "aws_s3_bucket" "hollo_backup" {
  bucket = "hollo-${var.aws_account_id}-ap-northeast-3-an"
}

resource "aws_s3_bucket_versioning" "hollo_backup" {
  bucket = aws_s3_bucket.hollo_backup.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "hollo_backup" {
  bucket = aws_s3_bucket.hollo_backup.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "hollo_backup" {
  bucket = aws_s3_bucket.hollo_backup.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "hollo_backup" {
  bucket = aws_s3_bucket.hollo_backup.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "hollo_backup" {
  bucket = aws_s3_bucket.hollo_backup.id

  rule {
    id     = "hollo-backup-lifecycle"
    status = "Enabled"

    filter {
      prefix = ""
    }

    transition {
      days          = 30
      storage_class = "DEEP_ARCHIVE"
    }

    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "DEEP_ARCHIVE"
    }

    noncurrent_version_expiration {
      noncurrent_days = 60
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 1
    }
  }
}

resource "aws_iam_user" "terraform" {
  name = "terraform"
}

resource "aws_iam_user" "immich_backup" {
  name = "immich-backup"
}

resource "aws_iam_access_key" "immich_backup" {
  user = aws_iam_user.immich_backup.name
}

resource "aws_iam_user" "hollo_backup" {
  name = "hollo-backup"
}

resource "aws_iam_access_key" "hollo_backup" {
  user = aws_iam_user.hollo_backup.name
}

resource "aws_iam_user" "kazuki" {
  name = "kazuki"
}

resource "aws_iam_user_policy_attachment" "kazuki_change_password" {
  user       = aws_iam_user.kazuki.name
  policy_arn = "arn:aws:iam::aws:policy/IAMUserChangePassword"
}

resource "aws_iam_user_group_membership" "kazuki" {
  user   = aws_iam_user.kazuki.name
  groups = [aws_iam_group.administrator.name]
}

resource "aws_iam_group" "administrator" {
  name = "administrator"
}

resource "aws_iam_group_policy_attachment" "administrator_system_administrator" {
  group      = aws_iam_group.administrator.name
  policy_arn = "arn:aws:iam::aws:policy/job-function/SystemAdministrator"
}

resource "aws_iam_group_policy_attachment" "administrator_iam_full_access" {
  group      = aws_iam_group.administrator.name
  policy_arn = "arn:aws:iam::aws:policy/IAMFullAccess"
}

resource "aws_iam_group_policy_attachment" "administrator_sign_in" {
  group      = aws_iam_group.administrator.name
  policy_arn = "arn:aws:iam::aws:policy/SignInLocalDevelopmentAccess"
}

data "aws_iam_policy_document" "terraform_execution" {
  statement {
    sid = "AllowCallerIdentity"

    actions = [
      "sts:GetCallerIdentity",
    ]

    resources = ["*"]
  }

  statement {
    sid = "AllowS3BucketManagement"

    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation",
      "s3:GetBucketVersioning",
      "s3:PutBucketVersioning",
      "s3:GetBucketPolicy",
      "s3:GetBucketTagging",
      "s3:PutBucketTagging",
      "s3:DeleteBucketTagging",
      "s3:GetLifecycleConfiguration",
      "s3:PutLifecycleConfiguration",
      "s3:DeleteLifecycleConfiguration",
      "s3:GetBucketPublicAccessBlock",
      "s3:PutBucketPublicAccessBlock",
      "s3:DeleteBucketPublicAccessBlock",
      "s3:GetEncryptionConfiguration",
      "s3:PutEncryptionConfiguration",
      "s3:DeleteBucketEncryption",
      "s3:GetBucketOwnershipControls",
      "s3:PutBucketOwnershipControls",
      "s3:DeleteBucketOwnershipControls",
      "s3:GetAccelerateConfiguration",
      "s3:GetBucketAcl",
      "s3:GetBucketCORS",
      "s3:GetBucketLogging",
      "s3:GetBucketObjectLockConfiguration",
      "s3:GetBucketRequestPayment",
      "s3:GetBucketWebsite",
      "s3:GetReplicationConfiguration",
    ]

    resources = [aws_s3_bucket.immich_backup.arn, aws_s3_bucket.hollo_backup.arn]
  }

  statement {
    sid = "AllowIamUserRead"

    actions = [
      "iam:GetUser",
      "iam:GetUserPolicy",
      "iam:ListAccessKeys",
      "iam:ListAttachedUserPolicies",
      "iam:ListGroupsForUser",
      "iam:ListUserPolicies",
      "iam:ListUserTags",
    ]

    resources = [
      aws_iam_user.terraform.arn,
      aws_iam_user.immich_backup.arn,
      aws_iam_user.hollo_backup.arn,
      aws_iam_user.kazuki.arn,
    ]
  }

  statement {
    sid = "AllowIamGroupRead"

    actions = [
      "iam:GetGroup",
      "iam:ListAttachedGroupPolicies",
    ]

    resources = [aws_iam_group.administrator.arn]
  }
}

resource "aws_iam_user_policy" "terraform_execution" {
  name   = "terraform-execution"
  user   = aws_iam_user.terraform.name
  policy = data.aws_iam_policy_document.terraform_execution.json
}

resource "aws_iam_user_policy_attachment" "terraform_sign_in" {
  user       = aws_iam_user.terraform.name
  policy_arn = "arn:aws:iam::aws:policy/SignInLocalDevelopmentAccess"
}

data "aws_iam_policy_document" "immich_backup_s3" {
  statement {
    sid = "AllowS3BucketListing"

    actions = [
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads",
    ]

    resources = [aws_s3_bucket.immich_backup.arn]
  }

  statement {
    sid = "AllowS3ObjectReadWriteAndMultipart"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts",
    ]

    resources = ["${aws_s3_bucket.immich_backup.arn}/*"]
  }
}

resource "aws_iam_user_policy" "immich_backup_s3" {
  name   = "immich-backup-s3"
  user   = aws_iam_user.immich_backup.name
  policy = data.aws_iam_policy_document.immich_backup_s3.json
}

data "aws_iam_policy_document" "hollo_backup_s3" {
  statement {
    sid = "AllowS3BucketListing"

    actions = [
      "s3:ListBucket",
      "s3:ListBucketMultipartUploads",
    ]

    resources = [aws_s3_bucket.hollo_backup.arn]
  }

  statement {
    sid = "AllowS3ObjectReadWriteAndMultipart"

    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:AbortMultipartUpload",
      "s3:ListMultipartUploadParts",
    ]

    resources = ["${aws_s3_bucket.hollo_backup.arn}/*"]
  }
}

resource "aws_iam_user_policy" "hollo_backup_s3" {
  name   = "hollo-backup-s3"
  user   = aws_iam_user.hollo_backup.name
  policy = data.aws_iam_policy_document.hollo_backup_s3.json
}
