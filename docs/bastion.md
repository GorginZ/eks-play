# Local kubectl through the SSM bastion

This keeps the EKS API private and forwards a local port through the bastion. Run the AWS CLI and `kubectl` on your laptop; no AWS credentials or `kubectl` installation are needed on the bastion.

Prerequisites on your laptop:

- AWS CLI configured with permission to start an SSM session and describe the cluster
- Session Manager plugin installed
- `kubectl` compatible with the cluster's Kubernetes version
- An EKS access entry for the AWS identity used by `kubectl`

Set the cluster endpoint hostname and look up the running bastion by its `Name` tag. The endpoint hostname must not include `https://`.

```bash
AWS_REGION=ap-southeast-2
CLUSTER_NAME=eks-play
EKS_ENDPOINT=$(aws eks describe-cluster \
  --name "$CLUSTER_NAME" \
  --region "$AWS_REGION" \
  --query 'cluster.endpoint' \
  --output text)
EKS_ENDPOINT_HOST=${EKS_ENDPOINT#https://}
BASTION_INSTANCE_ID=$(aws ec2 describe-instances \
  --region "$AWS_REGION" \
  --filters "Name=tag:Name,Values=eks-play-bastion" "Name=instance-state-name,Values=running" \
  --query 'Reservations[].Instances[].InstanceId' \
  --output text)
```

## Terminal 1: open the tunnel

Leave this command running while using `kubectl`. “Waiting for connections...” is expected until a local client connects.

```bash
aws ssm start-session \
  --region "$AWS_REGION" \
  --target "$BASTION_INSTANCE_ID" \
  --document-name AWS-StartPortForwardingSessionToRemoteHost \
  --parameters "{\"host\":[\"${EKS_ENDPOINT_HOST}\"],\"portNumber\":[\"443\"],\"localPortNumber\":[\"8443\"]}"
```

## Terminal 2: configure local kubectl

Shell variables are not shared between terminals. Set them again here, then create a separate kubeconfig and point it at the forwarded local port:

```bash
AWS_REGION=ap-southeast-2
CLUSTER_NAME=eks-play
EKS_ENDPOINT=$(aws eks describe-cluster \
  --name "$CLUSTER_NAME" \
  --region "$AWS_REGION" \
  --query 'cluster.endpoint' \
  --output text)
EKS_ENDPOINT_HOST=${EKS_ENDPOINT#https://}

KUBECONFIG="$HOME/.kube/eks-play-ssm"
mkdir -p "$HOME/.kube"

aws eks update-kubeconfig \
  --name "$CLUSTER_NAME" \
  --region "$AWS_REGION" \
  --alias eks-play-ssm \
  --kubeconfig "$KUBECONFIG"

CLUSTER_ARN=$(aws eks describe-cluster \
  --name "$CLUSTER_NAME" \
  --region "$AWS_REGION" \
  --query 'cluster.arn' \
  --output text)

kubectl config set-cluster "$CLUSTER_ARN" \
  --server=https://127.0.0.1:8443 \
  --tls-server-name="$EKS_ENDPOINT_HOST" \
  --kubeconfig "$KUBECONFIG"
```

The kubeconfig keeps EKS's CA data and local AWS token authentication; `tls-server-name` ensures TLS is still verified against the real EKS endpoint.

test 

```bash
kubectl --kubeconfig "$KUBECONFIG"kubectl --kubeconfig "$KUBECONFIG" get nodes
kubectl --kubeconfig "$KUBECONFIG" get pods --all-namespaces
```

and for now we'll just

alias k="kubectl --kubeconfig "$KUBECONFIG""
