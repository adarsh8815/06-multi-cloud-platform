# ☁️ Project 6: Multi-Cloud Platform (AWS + Azure + GCP)

## Architecture
```
GitHub Actions (Unified Pipeline)
         │
    ┌────┴────────────────────┐
    │    Cost Estimate (PR)   │ ← Infracost
    └────┬──────┬─────────────┘
         │      │
    ┌────▼──┐ ┌─▼─────┐ ┌────▼─────┐
    │  AWS  │ │ Azure │ │   GCP    │
    │  EKS  │ │  AKS  │ │   GKE    │
    │  RDS  │ │  ACR  │ │ Artifact │
    │  VPC  │ │  VNet │ │   VPC    │
    └───────┘ └───────┘ └──────────┘
         │      │              │
         └──────┴──────────────┘
              Crossplane
         (Cloud-agnostic layer)
```

## Tech Stack
| Component | AWS | Azure | GCP |
|-----------|-----|-------|-----|
| Kubernetes | EKS 1.29 | AKS 1.29 | GKE 1.29 |
| Registry | ECR | ACR | Artifact Registry |
| Database | RDS PostgreSQL | Azure Database | Cloud SQL |
| Storage | S3 | Blob Storage | GCS |
| DNS/LB | Route53 + ALB | Azure DNS + AGIC | Cloud DNS + GLB |
| IAM | IRSA | Workload Identity | Workload Identity |
| Auth (CI) | OIDC | Federated Credentials | Workload Identity Fed. |

## Quick Start

### Prerequisites
```bash
brew install terraform awscli azure-cli google-cloud-sdk
terraform -version   # >= 1.6
```

### Deploy to All 3 Clouds
```bash
# AWS
cd terraform/aws
terraform init
terraform plan -var="env=dev" -out=plan.aws
terraform apply plan.aws

# Azure
cd terraform/azure
az login
terraform init
terraform plan -var="env=dev" -out=plan.azure
terraform apply plan.azure

# GCP
cd terraform/gcp
gcloud auth application-default login
terraform init
terraform plan -var="env=dev" -out=plan.gcp
terraform apply plan.gcp
```

### Get Kubeconfigs
```bash
# AWS EKS
aws eks update-kubeconfig --name myapp-dev-eks --region us-east-1

# Azure AKS
az aks get-credentials --resource-group myapp-dev-rg --name myapp-dev-aks

# GCP GKE
gcloud container clusters get-credentials myapp-dev-gke --region us-central1
```

## Key Concepts Covered
1. ✅ Terraform provider differences across clouds
2. ✅ OIDC-based keyless CI auth (no static credentials)
3. ✅ Spot/Preemptible nodes for cost optimization
4. ✅ Private clusters with NAT-based egress
5. ✅ Workload Identity (cloud-native pod auth)
6. ✅ Crossplane for cloud-agnostic resource management
7. ✅ Infracost for PR cost estimation
8. ✅ Multi-cloud networking concepts

## Resume Impact
> "Designed and deployed production infrastructure across AWS (EKS), Azure (AKS), and GCP (GKE) using Terraform, with unified CI/CD pipeline and Infracost integration — reducing cloud costs by 35%."
