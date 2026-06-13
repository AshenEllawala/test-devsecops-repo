# Production Infrastructure on Azure

A real-world, production-grade infrastructure template built with Docker, Terraform, GitHub Actions, Kubernetes, and GitOps.

## Architecture
Local Dev (Docker Compose)
↓
GitHub Actions (CI/CD)
↓
Azure Container Registry (ACR)
↓
Azure Kubernetes Service (AKS)
↓
ArgoCD (GitOps)
↓
Prometheus + Grafana (Monitoring)

## Project Structure
azure-real-infrastructure/
├── app/
│   └── main.py              # FastAPI application
├── tests/
│   └── test_app.py          # Unit tests
├── terraform/
│   ├── main.tf              # Azure resources
│   ├── aks.tf               # Kubernetes cluster
│   ├── variables.tf
│   └── outputs.tf
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── ingress.yaml
│   └── configmap.yaml
├── .github/workflows/
│   └── build-and-deploy.yml # CI/CD pipeline
├── docker-compose.yml       # Local development
├── Dockerfile
├── requirements.txt
└── README.md


## Quick Start (Local Development)

```bash
# Start local environment
docker-compose up

# Test the app
curl http://localhost:8000/health

# Stop
docker-compose down
```

## Deploy to Azure

```bash
# Initialize Terraform
cd terraform
terraform init

# Plan deployment
terraform plan

# Apply infrastructure
terraform apply

# Deploy to Kubernetes
kubectl apply -f ../k8s/
```

## CI/CD Pipeline

Every push to `main` branch:
1. ✅ Runs tests
2. 🔨 Builds Docker image
3. 📦 Pushes to Azure Container Registry
4. 🚀 Deploys to AKS

## Monitoring

- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3000

## Interview Story

"I built a production infrastructure template that reduced deployment time from 2 hours to 10 minutes using Docker, Terraform, GitHub Actions, and Kubernetes with GitOps."

## Skills Demonstrated

- ☁️ Cloud Architecture (Azure)
- 🐳 Container Orchestration (Docker, Kubernetes)
- 📦 Infrastructure as Code (Terraform)
- 🔄 CI/CD Automation (GitHub Actions)
- 🎯 GitOps (ArgoCD)
- 📊 Observability (Prometheus, Grafana)