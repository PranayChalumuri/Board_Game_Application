# Board Game Application – AWS DevSecOps Project

A Java Spring Boot web application for exploring and playing simple board games, with infrastructure and CI/CD configuration for a containerized AWS deployment.

> **Project status:** This repository contains application code and deployment automation/configuration. A successful end-to-end AWS deployment has not been independently verified.

## Overview

The application combines Spring MVC, Thymeleaf, Spring Security and an H2 database. The repository also includes a Dockerfile, Kubernetes manifests, Terraform infrastructure definitions and a GitHub Actions workflow.

## Application features

- Browse board games and view game details.
- Register and sign in.
- Role-based access for USER and MANAGER roles.
- Add, edit and delete reviews.
- Add board games and access the play hub.
- Record game outcomes and view score summaries and a top-10 leaderboard.

Games represented in the application include Tic-Tac-Toe, Connect Four, Memory Match, Rock Paper Scissors and Number Guess.

### API overview

- GET /api/boardgames – list board games.
- GET /api/boardgames/{id} – retrieve a board game.
- POST /api/boardgames – create a board game.
- GET /secured/api/scores – retrieve score information.
- POST /secured/api/scores – record a game result.

The score API uses the game keys ttt, c4, memory, rps and guess. Outcomes are represented as wins, losses or draws, with the application assigning 3, 0 and 1 points respectively.

## Technology stack

| Area | Technologies |
|---|---|
| Backend | Java, Spring Boot, Spring MVC |
| Security | Spring Security, JDBC user details, BCrypt password encoder |
| UI | Thymeleaf, HTML, CSS, JavaScript, Bootstrap |
| Database | H2, JDBC, SQL schema initialization |
| Build | Maven |
| Container | Docker |
| Orchestration | Kubernetes, Amazon EKS |
| AWS | Amazon ECR, EC2, EKS, IAM, VPC |
| Infrastructure as Code | Terraform |
| CI/CD and security | GitHub Actions, SonarQube, Trivy |
| Metrics endpoint | Spring Boot Actuator, Micrometer, Prometheus registry |

## Deployment architecture (configured)

The repository workflow is intended to follow this path:

1. A push to main or a manual workflow dispatch starts GitHub Actions.
2. The workflow checks out the source and builds the Maven project.
3. SonarQube analysis and a Trivy container scan are run.
4. The Docker image is built and pushed to Amazon ECR.
5. The workflow updates the EKS kubeconfig and applies the Kubernetes manifests.

The Kubernetes Service is configured as a LoadBalancer, exposing port 80 and forwarding traffic to the application container on port 8080.

## Project architecture

This project can be understood in **three simple stages**: prepare the AWS infrastructure, build and deliver the application, and run the application for users.

### 1. Simple architecture diagram

```mermaid
flowchart TD
    A[Developer pushes code] --> B[GitHub Repository]
    B --> C[GitHub Actions CI/CD]
    C --> D[Build application]
    D --> E[Check code with SonarQube]
    E --> F[Build Docker image]
    F --> G[Scan image with Trivy]
    G --> H[Store image in Amazon ECR]
    H --> I[Deploy to Amazon EKS]
    I --> J[Board Game Application]
    J --> K[Users access the application]

    T[Terraform] -. creates AWS infrastructure .-> I
    T -. creates registry .-> H
```

### 2. Understand it in three parts

| Part | What happens | Main tools |
|---|---|---|
| **Infrastructure** | Prepare the AWS network and services needed to host the application. | Terraform, VPC, subnets, IAM, EC2, ECR, EKS |
| **Build and delivery** | Build the code, check quality, package it, scan the image and publish it. | GitHub, GitHub Actions, Maven, SonarQube, Docker, Trivy, ECR |
| **Run the application** | Kubernetes runs the application containers and exposes the app to users. | Amazon EKS, Kubernetes Deployment and LoadBalancer Service |

### 3. What happens when someone uses the application?

1. A developer pushes an updated version of the code to GitHub.
2. GitHub Actions starts the configured pipeline.
3. The pipeline builds the Spring Boot application and runs the configured code-quality analysis.
4. Docker packages the application into an image, and Trivy scans that image.
5. The image is pushed to Amazon ECR, which stores container images.
6. The Kubernetes deployment on Amazon EKS runs the application pods.
7. The Kubernetes LoadBalancer Service provides an entry point for users.

### 4. Where Terraform fits

Terraform is not another step in every application request. It is used to define and provision the AWS environment that supports the deployment, including the VPC, subnets, security groups, IAM resources, EC2 tools host, ECR and EKS.

### 5. Interview explanation

"I built a Java Spring Boot board game application and prepared an AWS deployment pipeline for it. First, I used Terraform to define the AWS infrastructure, including networking and services such as ECR and EKS. When code is pushed to GitHub, GitHub Actions builds the application, runs SonarQube analysis, creates a Docker image, scans it with Trivy and pushes it to ECR. The application is then deployed on Amazon EKS using Kubernetes. The Kubernetes Service exposes the application so users can access it."

### 6. Monitoring note

The application includes Spring Boot Actuator and a Prometheus metrics endpoint. A complete Prometheus and Grafana deployment is not currently represented in the repository, so describe those tools as implemented only if you have separately configured and tested them.

> **Accuracy note:** This diagram represents the configuration currently present in the repository. It does not claim that a successful end-to-end deployment to AWS has been verified. The current GitHub Actions workflow uses GitHub Actions; Jenkins is not part of that workflow.

## Repository structure

    .
    ├── .github/workflows/deployment.yaml
    ├── board/
    │   ├── src/
    │   ├── k8s/deployment.yaml
    │   ├── k8s/service.yaml
    │   ├── Dockerfile
    │   └── pom.xml
    ├── infrastructure/terraform/
    │   ├── provider.tf
    │   ├── vpc.tf
    │   ├── ec2.tf
    │   ├── ecr.tf
    │   ├── eks.tf
    │   ├── iam.tf
    │   ├── security-groups.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── install.sh
    └── README.md

## Run locally

Prerequisites: a compatible JDK and Maven.

From the repository root:

    cd board
    mvn clean package
    java -jar target/*.jar

If the Maven wrapper is present, use ./mvnw clean package on Linux/macOS or ./mvnw.cmd clean package in Windows PowerShell.

The application is configured to use an embedded H2 database. Check the application configuration for the active local port and database settings before running.

## Build and run with Docker

From the board directory:

    docker build -t board-game-app:local .
    docker run --rm -p 8080:8080 board-game-app:local

Then open http://localhost:8080.

## Kubernetes deployment

The manifests are in board/k8s/. The Deployment currently declares two replicas, and the Service uses type LoadBalancer.

Before applying the manifests:

1. Update the Deployment image to the exact ECR image URI and tag produced by your workflow.
2. Ensure your kubectl context points to the intended EKS cluster.
3. Review namespace, resource, networking and access requirements.

Apply and inspect from the board directory:

    kubectl apply -f k8s/
    kubectl get deployments
    kubectl get pods
    kubectl get services

## AWS infrastructure with Terraform

Terraform configuration is located in infrastructure/terraform/. It defines AWS resources including a VPC, public subnets, routing, security groups, IAM resources, an EC2 tools instance, an ECR repository and an EKS cluster/node group.

Review and customize the configuration before provisioning. Run these commands from infrastructure/terraform/:

    terraform init
    terraform validate
    terraform plan

Review the plan carefully before considering terraform apply; provisioning AWS resources can incur charges.

## GitHub Actions workflow

The workflow at .github/workflows/deployment.yaml is configured for pushes to main and manual dispatch. Its steps include Java setup, Maven packaging, SonarQube analysis, AWS credential configuration, ECR login, Docker build, Trivy scanning, image push and Kubernetes apply.

Configure the required repository secrets and variables for your own AWS, ECR, EKS and SonarQube environment. Never commit access keys or tokens.

## Security and configuration notes

- Remove demo accounts and passwords from public documentation. If any published sample credential is real or was reused, rotate it immediately.
- Do not commit AWS keys, private keys, tokens, Terraform state files or plan files.
- Restrict management ports and security-group ingress to trusted IP ranges. Avoid exposing SSH, SonarQube or Grafana management interfaces to 0.0.0.0/0.
- Replace the placeholder AMI value in the EC2 Terraform configuration with a valid AMI for the target region.
- Review the H2 console and Actuator exposure before using the application outside a local development environment.
- Apply least-privilege IAM policies and protect deployment credentials.

## Items to validate before deployment

- **Java version consistency:** the Maven project declares Java 11, while the Dockerfile and GitHub Actions workflow use Java 17. Standardize and test the intended version.
- **AMI configuration:** replace the placeholder AMI ID before Terraform provisioning.
- **Image tag consistency:** ensure the image URI/tag in the Kubernetes Deployment matches the image pushed by the workflow.
- **CI test coverage:** the workflow currently packages with tests skipped. Add and run automated tests before relying on the pipeline.
- **Trivy enforcement:** confirm the scan's vulnerability threshold and failure behavior meet your security requirements.
- **AWS configuration:** verify required secrets, IAM permissions, EKS access and region-specific settings.
- **Monitoring:** Actuator/Micrometer Prometheus metrics support is configured in the application, but this repository does not include a complete Prometheus/Grafana deployment configuration.

## Possible next improvements

- Standardize the Java version across Maven, Docker and CI.
- Add unit and integration tests and make CI fail when tests fail.
- Use immutable image tags and pass the generated image reference into deployment.
- Add Kubernetes readiness/liveness probes and resource requests/limits.
- Tighten security-group rules and IAM permissions.
- Add a documented monitoring stack if Prometheus and Grafana are required.
- Document environment variables, secret names and deployment prerequisites without exposing secret values.

---

Repository: https://github.com/PranayChalumuri/Board_Game_Application