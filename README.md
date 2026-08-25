# 🚀 Enterprise EKS Infrastructure Automation & DevSecOps Platform

[![Terraform](https://img.shields.io/badge/Terraform-1.13%2B-623CE4?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-EKS%201.28-FF9900?logo=amazonaws&logoColor=white)](https://aws.amazon.com/eks/)
[![Kubernetes](https://img.shields.io/badge/Kubernetes-1.28-326CE5?logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![GitLab CI/CD](https://img.shields.io/badge/GitLab_CI-OIDC_Keyless-FC6D26?logo=gitlab&logoColor=white)](https://about.gitlab.com/)
[![ArgoCD](https://img.shields.io/badge/ArgoCD-GitOps-EF7B4D?logo=argo&logoColor=white)](https://argoproj.github.io/cd/)
[![Istio](https://img.shields.io/badge/Istio-Service_Mesh_1.21-466BB0?logo=istio&logoColor=white)](https://istio.io/)
[![OPA Gatekeeper](https://img.shields.io/badge/OPA-Gatekeeper_3.15-4B8BBE?logo=openpolicyagent&logoColor=white)](https://open-policy-agent.github.io/gatekeeper/)
[![HashiCorp Vault](https://img.shields.io/badge/Vault-Secrets_Management-000000?logo=vault&logoColor=white)](https://www.vaultproject.io/)

---

## 📌 Table of Contents

- [Overview](#-overview)
- [Architecture & Platform Topology](#-architecture--platform-topology)
- [Technologies & Tools](#-technologies--tools)
- [Git Branch Strategy & Feature Roadmap](#-git-branch-strategy--feature-roadmap)
- [Repository Structure](#-repository-structure)
- [Prerequisites](#-prerequisites)
- [Configuration & Environment Variables](#-configuration--environment-variables)
- [Deployment Guide](#-deployment-guide)
  - [1. CI/CD Pipeline (GitLab OIDC)](#1-cicd-pipeline-gitlab-oidc)
  - [2. Local Terraform Deployment](#2-local-terraform-deployment)
- [Core Platform Capabilities](#-core-platform-capabilities)
  - [Role-Based Access Control (RBAC) & IAM Integration](#role-based-access-control-rbac--iam-integration)
  - [GitOps Continuous Delivery (ArgoCD)](#gitops-continuous-delivery-argocd)
  - [Policy-as-Code (OPA Gatekeeper)](#policy-as-code-opa-gatekeeper)
  - [Enterprise Secrets Management (External Secrets & Vault)](#enterprise-secrets-management-external-secrets--vault)
  - [Service Mesh & Ingress Gateway (Istio)](#service-mesh--ingress-gateway-istio)
  - [Autoscaling & Ingress Controller](#autoscaling--ingress-controller)
- [Clean Up & Teardown](#-clean-up--teardown)
- [License & Authors](#-license--authors)

---

## 📖 Overview

**infra-automation-eks** is an enterprise-grade, end-to-end Infrastructure as Code (IaC) and DevSecOps platform engineered to provision, secure, and operate a production-ready **Amazon Elastic Kubernetes Service (EKS)** cluster.

The project incorporates modern cloud-native standards across the entire platform lifecycle:
- **Infrastructure Automation**: Modular Terraform provisioning for VPC, multi-AZ subnets, NAT Gateways, EKS managed node groups, and cluster add-ons.
- **Keyless CI/CD**: GitLab CI/CD pipeline integrated with AWS via **OpenID Connect (OIDC)** and STS assume-role for short-lived, credential-less authentication.
- **GitOps Continuous Delivery**: ArgoCD engine deploying applications and platform configurations from declarative Git repositories.
- **Zero Trust & Service Mesh**: Istio service mesh with mTLS enforcement, traffic routing, sidecar auto-injection, and AWS Network Load Balancer (NLB) ingress integration.
- **Security & Compliance**: Open Policy Agent (OPA) Gatekeeper for Policy-as-Code admission control, least-privilege IAM/RBAC integration, and AWS IRSA (IAM Roles for Service Accounts).
- **Secrets Management**: External Secrets Operator (ESO) syncing secrets from AWS Secrets Manager and HashiCorp Vault into Kubernetes.

---

## 🏗 Architecture & Platform Topology

```mermaid
flowchart TB
    subgraph GitLab_CI["GitLab CI/CD Pipeline"]
        GL_OIDC["GitLab OIDC Token"] -->|Assume Role via STS| AWS_ROLE["AWS IAM Role"]
        Stages["init ➔ build (plan) ➔ deploy (apply) ➔ deploy-argocd"]
    end

    subgraph AWS_Cloud["AWS Cloud Infrastructure"]
        subgraph VPC["AWS VPC (10.0.0.0/16)"]
            subgraph Public_Subnets["Public Subnets (Multi-AZ)"]
                NAT["NAT Gateway"]
                NLB["AWS Network Load Balancer (NLB)"]
            end
            
            subgraph Private_Subnets["Private Subnets (Multi-AZ)"]
                subgraph EKS["Amazon EKS Cluster (v1.28)"]
                    subgraph Addons["EKS Blueprints & Add-ons"]
                        ALB_C["AWS Load Balancer Controller"]
                        CS["Cluster Autoscaler"]
                        MS["Metrics Server"]
                        ESO["External Secrets Operator"]
                    end

                    subgraph Core_Mesh["Istio Service Mesh (v1.21)"]
                        ISTIOD["Istiod (Control Plane)"]
                        IGW["Istio Ingress Gateway"]
                    end

                    subgraph Security_Governance["Security & Governance"]
                        GK["OPA Gatekeeper (v3.15)"]
                        RBAC["Kubernetes RBAC + aws-auth"]
                    end

                    subgraph GitOps_Engine["GitOps Engine"]
                        ARGO["ArgoCD (v6.4)"]
                    end

                    subgraph Workloads["Application Workloads"]
                        OB["Online Boutique App (Namespace)"]
                        OB_SIDE["Envoy Sidecars (mTLS)"]
                    end
                end
            end
        end

        subgraph Security_Secrets["Secrets & Identity Management"]
            ASM["AWS Secrets Manager"]
            IAM["AWS IAM (Roles & Policies / IRSA)"]
            S3["S3 Remote State Backend"]
        end
    end

    subgraph External_Systems["External Systems"]
        VAULT["HashiCorp Vault"]
        GITOPS_REPO["GitOps Config Repository"]
    end

    NLB -->|Traffic Forwarding (Ports 80/443)| IGW
    IGW -->|Mesh Routing / mTLS| OB
    ESO -->|IRSA AssumeRole| ASM
    ESO -->|Vault Auth| VAULT
    ARGO -->|Sync Manifests| GITOPS_REPO
    ARGO -->|Deploy & Self-Heal| Workloads
    ARGO -->|Sync Policies| GK
    AWS_ROLE -->|Provisions| AWS_Cloud
```

---

## 🛠 Technologies & Tools

| Domain | Technology / Tool | Version / Details | Purpose |
| :--- | :--- | :--- | :--- |
| **Cloud Provider** | [Amazon Web Services (AWS)](https://aws.amazon.com/) | Cloud Provider | Managed cloud foundation (VPC, Subnets, Route Tables, NAT, EKS, IAM, NLB, Secrets Manager) |
| **Container Orchestration** | [Amazon EKS](https://aws.amazon.com/eks/) | Kubernetes `v1.28` | Managed Kubernetes control plane with multi-AZ managed node groups (`t3.small`, `t3.medium`) |
| **Infrastructure as Code** | [HashiCorp Terraform](https://www.terraform.io/) | `~> 1.13` (AWS Provider `~> 5.0`) | Declarative provisioning of AWS VPC, EKS, IAM, Security Groups, and Helm charts |
| **IaC Modules** | [Terraform AWS EKS / VPC Modules](https://github.com/terraform-aws-modules) | EKS `v19.16`, VPC `v5.0` | Production-vetted Terraform community modules |
| **EKS Add-on Framework** | [AWS EKS Blueprints Addons](https://github.com/aws-ia/terraform-aws-eks-blueprints-addons) | `~> 1.0` | Standardized deployment of critical Kubernetes addons |
| **CI/CD Automation** | [GitLab CI/CD](https://docs.gitlab.com/ee/ci/) | GitLab Runner + OIDC | Automated lint, build, test, plan, apply, and destroy workflows |
| **Identity & Authentication** | [AWS IAM & STS](https://docs.aws.amazon.com/IAM/latest/UserGuide/id_roles_providers_oidc.html) | OIDC Web Identity | Keyless CI/CD authentication without long-lived static API access keys |
| **GitOps Continuous Delivery**| [ArgoCD](https://argo-cd.readthedocs.io/) | Helm Chart `v6.4.0` | Declarative, automated application and platform lifecycle synchronization |
| **Service Mesh** | [Istio](https://istio.io/) | `v1.21.0` (`istiod`, `base`, `gateway`) | Zero-trust service mesh, mutual TLS (mTLS), intelligent routing, sidecar injection |
| **Policy as Code** | [OPA Gatekeeper](https://open-policy-agent.github.io/gatekeeper/) | Helm Chart `v3.15.0` | Admission controller enforcing security and compliance constraints |
| **Secrets Management** | [External Secrets Operator (ESO)](https://external-secrets.io/) | EKS Blueprint Add-on | Synchronizes secrets from external vaults to native Kubernetes Secrets |
| **Enterprise Vault** | [HashiCorp Vault](https://www.vaultproject.io/) | `v1.15.4` (Dev/Docker) | Centralized secrets engine with Kubernetes service account authentication |
| **AWS Secrets Engine** | [AWS Secrets Manager](https://aws.amazon.com/secrets-manager/) | Native AWS Service | Cloud-native secret storage integrated via IAM Roles for Service Accounts (IRSA) |
| **Ingress & Networking** | [AWS Load Balancer Controller](https://kubernetes-sigs.github.io/aws-load-balancer-controller/) | EKS Blueprint Add-on | Provisions AWS NLB/ALB resources for cluster ingress |
| **Cluster Autoscaling** | [Kubernetes Cluster Autoscaler](https://github.com/kubernetes/autoscaler) | EKS Blueprint Add-on | Dynamic node scaling with tuned scale-down thresholds |
| **Cluster Metrics** | [Kubernetes Metrics Server](https://github.com/kubernetes-sigs/metrics-server) | EKS Blueprint Add-on | Collects resource metrics for Horizontal Pod Autoscalers (HPA) and `kubectl top` |
| **Package Management** | [Helm](https://helm.sh/) | Terraform Helm Provider `~> 3.2` | Kubernetes manifest packaging and deployment engine |

---

## 🌿 Git Branch Strategy & Feature Roadmap

The repository is organized into progressive feature branches illustrating the incremental architecture of the DevSecOps maturity model:

```text
master (Base EKS & VPC)
  │
  ├── feature/1-rbac ───────────────► AWS IAM Roles & Kubernetes RBAC Integration
  │
  ├── feature/2-iac-pipeline ───────► GitLab CI/CD Pipeline with OIDC STS Keyless Auth & S3 Backend
  │
  ├── feature/3-eks-blueprints ─────► EKS Blueprints: Cluster Autoscaler, Metrics Server, AWS LBC
  │
  ├── feature/4-argocd-gitops ──────► ArgoCD Helm Deployment & GitOps Application Controller
  │
  ├── feature/5-policy-as-code ─────► OPA Gatekeeper Admission Controller & Platform GitOps App
  │
  ├── feature/6-secrets-management ─► External Secrets Operator with AWS Secrets Manager (IRSA)
  │   └── feature/6-vault ──────────► HashiCorp Vault Integration & Kubernetes ServiceAccount Auth
  │
  └── feature/7-istio ──────────────► Istio Service Mesh, Ingress Gateway (NLB), and mTLS Policies
```

### Branch Breakdown:

1. **`master` (Baseline Infrastructure)**:
   - Sets up the core AWS VPC (public and private subnets across 3 Availability Zones, NAT Gateway, ELB subnet tags).
   - Provisions the base Amazon EKS cluster with default managed node groups and fundamental add-ons (`vpc-cni`, `coredns`, `kube-proxy`).

2. **`feature/1-rbac` (IAM & Kubernetes RBAC)**:
   - Configures `aws-auth` ConfigMap mapping IAM roles to Kubernetes user identities.
   - Defines `external-admin` (ClusterRole: cluster-wide administrative viewer/exec) and `external-developer` (Role: namespace-scoped read access in `online_boutique`).
   - Introduces STS AssumeRole policies for federated IAM access.

3. **`feature/2-iac-pipeline` (Automated CI/CD & OIDC)**:
   - Adds `.gitlab-ci.yml` defining `init`, `build` (plan), `deploy` (apply), and `destroy` stages.
   - Implements **OIDC Keyless Authentication** using `aws sts assume-role-with-web-identity` to exchange GitLab CI JSON Web Tokens (JWT) for dynamic AWS credentials.
   - Migrates Terraform state to remote AWS S3 backend with locking.

4. **`feature/3-eks-blueprints` (Platform Add-ons & Scaling)**:
   - Adopts the `aws-blueprints/eks-blueprints-addons/aws` module.
   - Automatically provisions AWS Load Balancer Controller, Metrics Server, and tuned Cluster Autoscaler (`scale-down-unneeded-time=1m`, preserving pods with local storage/system pods).

5. **`feature/4-argocd-gitops` (GitOps Engine)**:
   - Deploys ArgoCD via Helm chart `6.4.0` in a dedicated `argocd` namespace.
   - Creates private Git repository credentials secret.
   - Adds `online-boutique-argo-app.yaml` Application CRD targeting the sample microservice repository with automatic pruning and self-healing.
   - Introduces the `deploy-argocd` stage into the GitLab CI pipeline.

6. **`feature/5-policy-as-code` (OPA Gatekeeper Governance)**:
   - Installs Open Policy Agent (OPA) Gatekeeper (`v3.15.0`) in the `openpolicyagent` namespace.
   - Configures `platform-argo-app.yaml` to deploy and synchronize security constraints, Gatekeeper ConstraintTemplates, and admission policies directly via GitOps.

7. **`feature/6-secrets-management` & `feature/6-vault` (Enterprise Secrets)**:
   - Enables External Secrets Operator via EKS Blueprints.
   - Implements IAM Role for Service Accounts (IRSA) (`externalsecrets_sa_role`) granting scoped read permissions to AWS Secrets Manager.
   - Configures `externalsecrets-sa` Kubernetes ServiceAccount.
   - Adds containerized HashiCorp Vault (`docker-compose.yaml`), access policies (`dev-policy.hcl`), and `vault-auth-sa` ServiceAccount.

8. **`feature/7-istio` (Service Mesh & Ingress Gateway)**:
   - Provisions Istio Control Plane (`istiod`), base CRDs, and Istio Ingress Gateway (`v1.21.0`).
   - Creates an internet-facing AWS Network Load Balancer (NLB) with cross-zone load balancing mapped to the Istio Gateway.
   - Configures dedicated Istio worker node groups (`t3.medium`) and node security group ingress rules for webhooks (port `15017`), control plane (port `15012`), and node port ranges (`30000-32767`).
   - Labels namespaces for automatic sidecar injection (`istio-injection=enabled`) and configures PeerAuthentication mTLS.

---

## 📂 Repository Structure

```text
.
├── .gitlab-ci.yml                 # GitLab CI/CD pipeline definition (OIDC auth, Terraform stages, ArgoCD deploy)
├── .gitignore                     # Git ignore rules for Terraform files and local state
├── README.md                      # Comprehensive project documentation
├── main-eks.tf                    # Core VPC, EKS cluster, managed node groups, security groups & EKS blueprints
├── providers.tf                   # Terraform, AWS, Kubernetes, Helm providers & S3 backend definition
├── variables.tf                   # Terraform input variable declarations
├── output.tf                      # Cluster outputs (endpoint, cluster name, kubeconfig update command)
├── terraform.tfvars               # Local variable assignment file (git ignored in production)
├── iam-roles.tf                   # IAM roles for RBAC mapping and External Secrets IRSA
├── kube-resources.tf              # Kubernetes Roles, ClusterRoles, RoleBindings, Namespaces & ServiceAccounts
├── argocd.tf                      # Helm release for ArgoCD and Git repository secret configuration
├── argocd-values.yaml             # Custom Helm values for ArgoCD (Istio sidecar injection enabled)
├── gatekeeper.tf                  # Helm release for OPA Gatekeeper admission controller
├── istio.tf                       # Helm releases for Istio base, istiod, ingress gateway & AWS security group rules
├── istio-ingress-values.yaml.tftpl# Helm values template for Istio Ingress with dynamic NLB security group binding
├── online-boutique-argo-app.yaml  # ArgoCD Application CRD for Google Online Boutique microservices
├── platform-argo-app.yaml         # ArgoCD Application CRD for cluster platform policies & configurations
├── dev-policy.hcl                 # HashiCorp Vault read policy for developer namespace secrets
└── docker-compose.yaml            # Local Docker Compose setup for HashiCorp Vault server
```

---

## 📋 Prerequisites

Before deploying the platform, ensure you have the following installed and configured:

- **[AWS CLI v2](https://docs.aws.amazon.com/cli/latest/userguide/install-cliv2.html)** configured with appropriate IAM permissions (`AdministratorAccess` or dedicated deployment role).
- **[Terraform v1.5+](https://developer.hashicorp.com/terraform/downloads)**
- **[kubectl](https://kubernetes.io/docs/tasks/tools/)** matching the Kubernetes version (`1.28`).
- **[Helm v3](https://helm.sh/docs/intro/install/)**
- **[Git](https://git-scm.com/)**
- **[Docker & Docker Compose](https://docs.docker.com/get-docker/)** (Optional, for local Vault testing).
- **GitLab Account & Project** (Optional, for CI/CD execution).

---

## ⚙️ Configuration & Environment Variables

### Terraform Variables (`variables.tf` / `terraform.tfvars`)

| Variable | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `aws_region` | `string` | `eu-central-1` | Target AWS region for deployment |
| `name` | `string` | `myapp-eks` | Cluster name and resource naming prefix |
| `k8s_version` | `string` | `1.28` | Kubernetes version for the EKS control plane |
| `vpc_cidr_block` | `string` | `10.0.0.0/16` | CIDR block for the AWS VPC |
| `private_subnet_cidr_blocks` | `list(string)` | `["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]` | Private subnet CIDRs across AZs |
| `public_subnet_cidr_blocks` | `list(string)` | `["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]` | Public subnet CIDRs across AZs |
| `user_for_admin_role` | `string` | - | IAM User/Principal ARN for the EKS admin role |
| `user_for_dev_role` | `string` | - | IAM User/Principal ARN for the EKS developer role |
| `gitops_url` | `string` | - | Git repository URL for ArgoCD application definitions |
| `gitops_username` | `string` | - | Git username or deploy token name for ArgoCD repo access |
| `gitops_password` | `string` | - | Git personal access token or password for ArgoCD repo access |
| `tags` | `map(string)` | `{ App = "eks-devsecops" }` | AWS resource tags |

### GitLab CI/CD Variables

Configure these under **Settings > CI/CD > Variables** in your GitLab repository:

- `ROLE_ARN`: AWS IAM Role ARN to assume via GitLab OIDC.
- `TF_VAR_aws_region`: Target AWS Region.
- `TF_VAR_name`: EKS Cluster Name.
- `TF_VAR_user_for_admin_role`: IAM User ARN for Kubernetes Admin.
- `TF_VAR_user_for_dev_role`: IAM User ARN for Kubernetes Developer.
- `TF_VAR_gitops_url`: GitOps repository URL.
- `TF_VAR_gitops_username`: GitOps repo username.
- `TF_VAR_gitops_password`: GitOps repo access token.

---

## 🚀 Deployment Guide

### 1. CI/CD Pipeline (GitLab OIDC)

When running through GitLab CI/CD, the `.gitlab-ci.yml` pipeline automates the entire lifecycle without storing permanent AWS credentials:

1. **`init`**: Authenticates via GitLab OIDC token with AWS STS, assumes the deployment IAM role, and runs `terraform init` with the S3 backend.
2. **`build`**: Runs `terraform plan -out planfile` and saves the plan as a secure job artifact.
3. **`deploy`**: Applies the planfile against the AWS account (`terraform apply`).
4. **`deploy-argocd`**: Authenticates `kubectl` against the new EKS cluster using `aws eks update-kubeconfig` and applies `online-boutique-argo-app.yaml` and `platform-argo-app.yaml`.
5. **`cleanup`**: Manual pipeline stage to run `terraform destroy -auto-approve` when tearing down the environment.

### 2. Local Terraform Deployment

To deploy locally using the CLI:

```bash
# 1. Clone the repository and switch to the target branch (e.g., feature/7-istio)
git clone https://github.com/your-org/infra-automation-eks.git
cd infra-automation-eks
git checkout feature/7-istio

# 2. Configure your AWS credentials
aws configure

# 3. Create a terraform.tfvars file
cat <<EOF > terraform.tfvars
aws_region                = "eu-central-1"
name                      = "devsecops-eks"
k8s_version               = "1.28"
user_for_admin_role       = "arn:aws:iam::123456789012:user/admin-user"
user_for_dev_role         = "arn:aws:iam::123456789012:user/dev-user"
gitops_url                = "https://gitlab.com/your-org/online-boutique-gitops.git"
gitops_username           = "oauth2"
gitops_password           = "glpat-xxxxxxxxxxxxxxxxxxxx"
EOF

# 4. Initialize Terraform (ensure S3 backend bucket exists or adjust providers.tf)
terraform init

# 5. Review the execution plan
terraform plan

# 6. Apply infrastructure changes
terraform apply -auto-approve

# 7. Update local kubeconfig
aws eks update-kubeconfig --region eu-central-1 --name devsecops-eks

# 8. Deploy the GitOps Application CRDs
kubectl apply -f online-boutique-argo-app.yaml
kubectl apply -f platform-argo-app.yaml
```

---

## 🔒 Core Platform Capabilities

### Role-Based Access Control (RBAC) & IAM Integration

The cluster integrates AWS IAM identity federation directly with native Kubernetes RBAC:
- **`external-admin`**: Maps to Kubernetes `admin` user via `ClusterRoleBinding` to `cluster_viewer`. Grants cluster-wide read access, pod execution (`exec`/`attach`), and port forwarding.
- **`external-developer`**: Maps to Kubernetes `developer` user via namespace-level `RoleBinding` in `online_boutique`. Grants scoped access strictly to read pods, services, secrets, deployments, and configmaps.

```bash
# Test developer access (assuming developer role)
aws sts assume-role --role-arn <dev-role-arn> --role-session-name DevSession
kubectl auth can-i get pods -n online_boutique  # Result: yes
kubectl auth can-i delete nodes                 # Result: no
```

---

### GitOps Continuous Delivery (ArgoCD)

ArgoCD continuously monitors the declarative GitOps repositories and reconciles drift automatically:
- **`online-boutique` Application**: Deploys the Google microservices demo from `overlays/dev` with automated self-healing and namespace creation.
- **`platform` Application**: Synchronizes cluster platform configurations, security policies, and Gatekeeper templates.

```bash
# Retrieve the ArgoCD Initial Admin Password
kubectl get secret argocd-initial-admin-secret -n argocd -o jsonpath="{.data.password}" | base64 -d; echo

# Access the ArgoCD Web UI
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

---

### Policy-as-Code (OPA Gatekeeper)

OPA Gatekeeper intercepts admission requests to enforce organizational security constraints before workloads are scheduled:
- Prevents privileged containers and unsafe capabilities.
- Mandates resource limits (CPU/Memory) and image registry whitelisting.
- Enforces strict labels and required security contexts.

```bash
# Check Gatekeeper status and active ConstraintTemplates
kubectl get constrainttemplates
kubectl get constraints
```

---

### Enterprise Secrets Management (External Secrets & Vault)

Secrets are not stored in Git or statically in Kubernetes manifests:
1. **AWS Secrets Manager + IRSA**: External Secrets Operator assumes `externalsecrets_sa_role` via Web Identity (OIDC) to fetch secrets from AWS Secrets Manager.
2. **HashiCorp Vault**: The `vault-auth-sa` ServiceAccount allows pods and ESO to authenticate with HashiCorp Vault using the Kubernetes auth method and scoped policies (`dev-policy.hcl`).

```bash
# Run local HashiCorp Vault instance
docker compose up -d

# Verify ExternalSecrets custom resources
kubectl get secretstores -A
kubectl get externalsecrets -A
```

---

### Service Mesh & Ingress Gateway (Istio)

Istio manages L7 traffic routing, telemetry, and zero-trust encryption:
- **mTLS by Default**: `PeerAuthentication` policies enforce strict mutual TLS between microservices.
- **Istio Ingress Gateway**: Backed by an internet-facing AWS Network Load Balancer (NLB) configured with cross-zone load balancing and dedicated AWS Security Groups.
- **Sidecar Auto-Injection**: Automatic Envoy proxy injection for pods deployed in namespaces labeled with `istio-injection=enabled`.

```bash
# Verify Istio Pods and Ingress NLB Service
kubectl get pods -n istio-system
kubectl get svc -n istio-ingress

# Check sidecar injection status
kubectl get pods -n online_boutique -o wide
```

---

### Autoscaling & Ingress Controller

- **AWS Load Balancer Controller**: Dynamically provisions AWS Network Load Balancers and Application Load Balancers responding to Kubernetes `Service` and `Ingress` annotations.
- **Cluster Autoscaler**: Automatically provisions or terminates EC2 instances in the EKS Managed Node Groups based on pending pod resource requests and node utilization metrics.
- **Metrics Server**: Provides real-time CPU/memory utilization data to the Kubernetes horizontal pod autoscaling engine.

---

## 🧹 Clean Up & Teardown

To avoid incurring cloud infrastructure costs on AWS:

```bash
# 1. Delete GitOps applications first to allow clean resource finalization
kubectl delete -f online-boutique-argo-app.yaml --ignore-not-found
kubectl delete -f platform-argo-app.yaml --ignore-not-found

# 2. Destroy all Terraform-managed infrastructure
terraform destroy -auto-approve
```

Or trigger the manual `cleanup` stage in the GitLab CI/CD pipeline.

---

## 📄 License & Authors

- **Author**: Ibrahim Hussein ([ibrahim.hussein.ee@gmail.com](mailto:ibrahim.hussein.ee@gmail.com))
- **Project**: DevSecOps Bootcamp - Infrastructure Automation for AWS EKS
- **License**: MIT License
