#!/usr/bin/env bash
set -euo pipefail

: "${DOCKERHUB_USER:?Set DOCKERHUB_USER}"
: "${DOCKERHUB_REPO:=hello-devops}"
: "${AWS_REGION:=eu-west-3}"
: "${CLUSTER_NAME:=hello-eks}"

IMAGE_TAG="$(date +%Y%m%d%H%M%S)"
IMAGE="${DOCKERHUB_USER}/${DOCKERHUB_REPO}:${IMAGE_TAG}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/6] Build Docker image"
docker build -t "${IMAGE}" "${ROOT_DIR}/app"

echo "[2/6] Push image"
docker push "${IMAGE}"

echo "[3/6] Terraform init/apply"
cd "${ROOT_DIR}/terraform"
terraform init
terraform apply -auto-approve -var "aws_region=${AWS_REGION}" -var "cluster_name=${CLUSTER_NAME}"

echo "[4/6] Update kubeconfig"
aws eks update-kubeconfig --region "${AWS_REGION}" --name "${CLUSTER_NAME}"

echo "[5/6] Deploy with Ansible"
cd "${ROOT_DIR}/ansible"
export HELLO_IMAGE="${IMAGE}"
ansible-galaxy collection install kubernetes.core
ansible-playbook deploy.yml

echo "[6/6] Show service endpoint"
kubectl -n hello get svc hello-service

echo "Deploy termine. Image: ${IMAGE}"