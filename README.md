# Terraform Backend Bootstrap

One-time setup for creating AWS backend infrastructure to store Terraform state files securely. This project provisions the S3 bucket and DynamoDB table required for remote state management with state locking.

![Terraform](https://img.shields.io/badge/Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)
![AWS](https://img.shields.io/badge/AWS-232F3E?style=for-the-badge&logo=amazon-aws&logoColor=white)

## Purpose

When working with Terraform in a team or CI/CD environment, storing state locally is not recommended. This bootstrap project creates the necessary AWS resources to enable:

- **Remote State Storage** - S3 bucket with versioning and encryption
- **State Locking** - DynamoDB table to prevent concurrent modifications

```
┌─────────────────────────────────────────────────────────────┐
│                   Terraform Backend                         │
│                                                             │
│  ┌─────────────────────────┐   ┌─────────────────────────┐  │
│  │      S3 Bucket          │   │    DynamoDB Table       │  │
│  │                         │   │                         │  │
│  │  • Versioning: Enabled  │   │  • Table: state-lock    │  │
│  │  • Encryption: AES256   │   │  • Key: LockID (String) │  │
│  │  • State file storage   │   │  • Billing: On-demand   │  │
│  └─────────────────────────┘   └─────────────────────────┘  │
│              │                            │                 │
│              └──────────┬─────────────────┘                 │
│                         ▼                                   │
│              ┌─────────────────────┐                        │
│              │  Other Terraform    │                        │
│              │     Projects        │                        │
│              └─────────────────────┘                        │
└─────────────────────────────────────────────────────────────┘
```

## Project Structure

```
.
├── .gitignore      # Terraform-specific ignore rules
├── main.tf         # S3 bucket and DynamoDB table resources
├── provider.tf     # AWS provider configuration
└── README.md
```

## Resources Created

| Resource | Name | Description |
|----------|------|-------------|
| S3 Bucket | `cicd-terraform-state-shani` | Stores Terraform state files |
| S3 Versioning | - | Enables version history for state recovery |
| S3 Encryption | AES256 | Server-side encryption for security |
| DynamoDB Table | `state-lock` | Provides state locking mechanism |

## Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform installed (v1.0+)
- IAM permissions for S3 and DynamoDB

## Usage

This is a **one-time setup** that should be run before using any other Terraform projects that require remote state.

```bash
# Clone the repository
git clone https://gitlab.com/ShaniNahaissi/cicd_terraform_bootstrap.git
cd cicd_terraform_bootstrap

# Initialize Terraform
terraform init

# Preview resources to be created
terraform plan

# Create the backend infrastructure
terraform apply
```

## After Setup

Once the backend is created, other Terraform projects can reference it in their `backend.tf`:

```hcl
terraform {
  backend "s3" {
    bucket         = "cicd-terraform-state-shani"
    dynamodb_table = "state-lock"
    key            = "your-project/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
  }
}
```

## Related Projects

- [cicd_terraform](https://gitlab.com/ShaniNahaissi/cicd_terraform) - Main infrastructure project using this backend

## Important Notes

⚠️ **Do not destroy** this infrastructure while other projects depend on it for state storage.

⚠️ The state file for this bootstrap project is stored **locally** (not in S3) since the backend doesn't exist yet when first running this project.

## Author

**Shani Nahaissi**

- GitLab: [@ShaniNahaissi](https://gitlab.com/ShaniNahaissi)

## License

This project is open source and available under the [MIT License](LICENSE).
