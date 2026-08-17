provider "kubernetes" {
    host = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)
        exec {
            api_version = "client.authentication.k8s.io/v1"
            args        = ["eks", "get-token", "--cluster-name", module.eks.cluster_name]
            command     = "aws"
        }
}

resource "kubernetes_namespace" "online_boutique" {
    metadata {
        name = "online_boutique"
        labels = {
            "istio-injection" = "enabled"
        }
    }
}

resource "kubernetes_role" "namespace_viewer" {
    metadata {
        name      = "namespace_viewer"
        namespace = "online_boutique"
    }

    rule {
        api_groups = [""]
        resources  = ["pods", "services", "secrets", "configmaps", "persistentvolumes"]
        verbs      = ["get", "list", "watch"]
    }

    rule {
        api_groups = ["apps"]
        resources  = ["deployments", "daemonsets", "statefulsets"]
        verbs      = ["get", "list", "watch"]
    }
}

resource "kubernetes_role_binding" "namespace_viewer" {
    metadata {
        name      = "namespace_viewer"
        namespace = "online_boutique"
    }

    role_ref {
        api_group = "rbac.authorization.k8s.io"
        kind      = "Role"
        name      = "namespace_viewer"
    }

    subject {
            kind      = "User"
            name      = "developer"
    }
}

resource "kubernetes_cluster_role" "cluster_viewer" {
    metadata {
        name      = "cluster_viewer"
    }

    rule {
        api_groups = [""]
        resources  = ["*"]
        verbs      = ["get", "list", "watch"]
    }

    rule {
        api_groups = [""]
        resources = ["pods/portforward"]
        verbs = ["get", "list", "create"]
    }

    rule {
        api_groups = ["apiextensions.k8s.io"]
        resources = ["customresourcedefinitions"]
        verbs = ["get", "list"]
    }

    rule {
        api_groups = ["security.istio.io"]
        resources = ["peerauthentications"]
        verbs = ["get", "list"]
    }

    rule {
        api_groups = [""]
        resources = ["pods/exec", "pods/attach"]
        verbs = ["get", "list", "create"]
  }
  
  rule {
        api_groups = [""]
        resources = ["pods"]
        verbs = ["get", "list", "create", "delete", "update"]
  }
}

resource "kubernetes_cluster_role_binding" "cluster_viewer" {
    metadata {
        name      = "cluster_viewer"
    }

    role_ref {
        api_group = "rbac.authorization.k8s.io"
        kind      = "ClusterRole"
        name      = "cluster_viewer"
    }

    subject {
        kind      = "User"
        name      = "admin"
    }
}

# service account that can assume aws externalsecrets-role
resource "kubernetes_service_account" "externalsecrets-sa" {
  depends_on = [ aws_iam_role.externalsecrets-role ]
  metadata {
    name = "externalsecrets-sa"
    namespace = "online-boutique"

    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.externalsecrets-role.arn
    }
  }
}

resource "kubernetes_service_account" "vault_auth" {
  metadata {
    name      = "vault-auth-sa"
    namespace = "online-boutique"
  }
}