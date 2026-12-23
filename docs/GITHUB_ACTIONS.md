# GitHub Actions configuration

Workflow: [terraform-eks.yml](../.github/workflows/terraform-eks.yml)

This workflow is committed on the feature branches that contained the original GitLab pipeline:
`feature/2-iac-pipeline`, `feature/3-eks-blueprints`, `feature/4-argocd-gitops`, `feature/5-policy-as-code`, `feature/6-secrets-management`, `feature/6-vault`, and `feature/7-istio`.

## Required configuration

Repository secrets:
- `AWS_ROLE_ARN`: IAM role assumed through GitHub OIDC.
- `TF_VAR_GITOPS_PASSWORD`: GitOps repository credential used by Terraform where the selected branch declares that variable.

Repository variables:
- `AWS_REGION`
- `EKS_CLUSTER_NAME` (optional; defaults to `myapp-eks`)
- `TF_VAR_USER_FOR_ADMIN_ROLE`
- `TF_VAR_USER_FOR_DEV_ROLE`
- `TF_VAR_GITOPS_URL`
- `TF_VAR_GITOPS_USERNAME`

Create a GitHub Environment named `infrastructure` and require reviewer approval before applying or destroying resources, and before deploying Argo CD applications. Configure the AWS IAM OIDC trust policy for this repository and each intended feature branch. The workflow uses temporary AWS credentials; it does not require static AWS access keys.

The Argo CD deployment operation is present only on branches whose GitLab pipeline included the Argo CD deployment stage. Review Terraform variables, backend bucket access, cluster names, and IAM permissions before running apply/destroy.
