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

Think of the project as **three simple parts**:

1. Terraform prepares the AWS environment.
2. GitHub Actions builds, checks and delivers the application.
3. Kubernetes runs the application so users can access it.

### 1. Simple architecture diagram

```mermaid
flowchart TB
    DEV[Developer] -->|Push code| GH[GitHub]
    GH --> CI[GitHub Actions]
    CI --> BUILD[Maven Build]
    BUILD --> SQ[SonarQube Code Check]
    SQ --> IMG[Docker Image Build]
    IMG --> TV[Trivy Image Scan]
    TV --> ECR[Amazon ECR - Stores Image]
    ECR -->|Image for deployment| EKS[Amazon EKS - Runs Kubernetes]

    TF[Terraform] --> AWS[AWS Infrastructure]
    AWS --> NET[VPC and Subnets]
    AWS --> IAM[IAM and Security Groups]
    AWS --> EC2[EC2 Tools Host]
    AWS --> ECR
    AWS --> EKS

    USER[Users] --> LB[LoadBalancer Service]
    LB --> PODS[2 Application Pods]
    EKS --> PODS
    PODS --> APP[Spring Boot Application]
    APP --> DB[(H2 Database)]
```

### 2. Understand the three parts

| Part | What it does | Main tools |
|---|---|---|
| **Infrastructure** | Prepares the AWS environment where the application and image registry will run. | Terraform, VPC, subnets, IAM, security groups, EC2, ECR, EKS |
| **Build and delivery** | Builds the application, checks code quality, creates and scans a Docker image, then publishes it. | GitHub, GitHub Actions, Maven, SonarQube, Docker, Trivy, ECR |
| **Application runtime** | Runs the application containers and provides an endpoint for users. | Amazon EKS, Kubernetes Deployment, Pods, LoadBalancer Service |

### 3. What happens from code to application?

1. The developer pushes code to GitHub.
2. GitHub Actions starts the workflow.
3. Maven builds the Spring Boot application.
4. SonarQube performs code-quality analysis.
5. Docker packages the application into an image.
6. Trivy scans the image for vulnerabilities.
7. The image is pushed to Amazon ECR.
8. The workflow connects to EKS and applies the Kubernetes manifests.
9. Kubernetes runs the application pods. The LoadBalancer Service exposes the application to users.

### 4. Where Terraform fits

Terraform is used to define the AWS environment. It is not a step that runs every time a user opens the application. In this repository, Terraform defines the VPC, public subnets, routing, security groups, IAM resources, an EC2 tools host, ECR and EKS.

### 5. Interview explanation

"I worked on a Java Spring Boot board game application and its AWS DevSecOps deployment configuration. Terraform is used to define the AWS infrastructure, including the network, IAM, ECR and EKS. When code is pushed to GitHub, GitHub Actions builds the application using Maven, runs SonarQube analysis, creates a Docker image and scans it with Trivy. The image is stored in Amazon ECR. The workflow then applies Kubernetes manifests to Amazon EKS, where the application runs in pods. A Kubernetes LoadBalancer Service provides access to the application for users."

**Remember this short flow:**

**Terraform prepares AWS → GitHub Actions builds and checks → ECR stores the image → EKS runs the application → Users access it.**

### 6. Monitoring note

The application includes Spring Boot Actuator and a Prometheus metrics endpoint. A complete Prometheus and Grafana deployment is not represented in the repository, so only describe dashboards or live monitoring as completed if you configured and tested them separately.

> **Accuracy note:** The current workflow uses GitHub Actions, not Jenkins. This diagram represents the configuration in the repository; it does not claim that a successful end-to-end AWS deployment has been verified.

### 7. Important deployment checks

- The workflow creates an image tag from the Git commit SHA, but the Kubernetes Deployment currently contains a fixed image tag. These must be aligned for automated deployment to use the newly built image.
- The Maven project declares Java 11, while the Dockerfile and workflow use Java 17.
- The workflow currently skips Maven tests.
- The EC2 Terraform configuration contains a placeholder AMI ID that must be replaced before provisioning.
- Restrict SSH and management-port access to trusted IP addresses rather than exposing them publicly.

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