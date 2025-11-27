# initial setup of terraform backend and state
# locking - just for the first run

# create s3 bucket
resource "aws_s3_bucket" "mybucket" {
    bucket = "cicd-terraform-state-shani"
}

resource "aws_s3_bucket_versioning" "mybucket_versioning" {
  bucket = aws_s3_bucket.mybucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "mybucket_encryption" {
  bucket = aws_s3_bucket.mybucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# create dynamoDB for state locking
resource "aws_dynamodb_table" "statelock" {
  name = "state-lock"
  billing_mode = "PAY_PER_REQUEST"
  # table primary key
  hash_key = "LockID"
  attribute {
    name = "LockID"
    # S for string
    type = "S"
  }
}

