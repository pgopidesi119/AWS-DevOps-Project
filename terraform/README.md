# AWS application infrastructure

This Terraform configuration provisions an AWS VPC and EKS cluster for the OpenTelemetry demo, plus the public request path and managed data/monitoring services:

```text
Users -> CloudFront (default DNS/TLS) -> ALB -> NGINX ingress -> demo pods
                                                    |
                                                    +-> private PostgreSQL RDS
CloudWatch <- EKS control-plane logs and Container Insights
```

Terraform installs the NGINX ingress controller and adds the frontend Ingress to the Argo CD overlay. The ALB is reachable only from CloudFront's origin-facing network, and its listener requires a generated origin-verification header. PostgreSQL is private; RDS generates and stores its master credentials in AWS Secrets Manager. The database endpoint and secret ARN are Terraform outputs. The demo currently does not consume those outputs automatically; configure a workload that uses PostgreSQL to read the secret and connect to that endpoint before expecting application data to be stored there.

The CloudFront default hostname is used because no custom domain was supplied. A custom Route 53 record and ACM certificate are not created.

## Prerequisites

- Terraform 1.5 or later
- AWS CLI configured with credentials authorized to create VPC, EC2, EKS, IAM, RDS, CloudFront, ELB, CloudWatch, Secrets Manager, and related resources
- An AWS region with the configured Kubernetes version available

Do not commit credentials, `*.tfvars` files, or Terraform state. State is local by default in this copy; protect it because it may contain sensitive infrastructure data. The fixed S3 backend from the source project was intentionally omitted so this configuration does not depend on a bucket or lock table belonging to another account. Configure a unique remote backend if your team needs shared state.

## Deploy

From this directory:

```shell
terraform init
terraform validate
terraform plan
terraform apply
```

Review the plan carefully before confirming. The defaults select `us-west-2`, three availability zones, and a `t3.medium` node group. This creates billable NAT gateways, EKS, an ALB, CloudFront, and RDS resources. Adjust the defaults in a local `terraform.tfvars` file for your account and region, and confirm the selected EKS version is supported before applying.

After creation, configure `kubectl` and retrieve the CloudFront URL:

```shell
aws eks update-kubeconfig --region us-west-2 --name my-eks-cluster
terraform output -raw application_url
```

Argo CD must be installed and pointed at `argocd/application.yaml` to deploy the demo. Its overlay includes the NGINX Ingress. The RDS credentials remain in Secrets Manager; use the `database_secret_arn` output to grant only the required workload access and retrieve credentials without putting them in source control.

The ALB target group health check accepts HTTP 200-499 so the ingress remains healthy while the application is being rolled out. The default ALB response is 403 unless the request carries CloudFront's generated origin header.

Destroy the infrastructure when it is no longer needed:

```shell
terraform destroy
```

RDS deletion creates a final snapshot, which remains after `terraform destroy`; remove that snapshot separately if it is no longer needed. NAT gateways, EKS control planes, worker nodes, RDS, ALB, and CloudFront can incur ongoing charges. Check AWS pricing for your region and remove resources when finished.
