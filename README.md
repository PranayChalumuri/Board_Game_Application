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

## System architecture

The diagram below shows the intended application and deployment flow represented by the repository configuration. It describes the configured design, not proof that every AWS component has been deployed and tested end to end.

### High-level architecture

```mermaid
flowchart TB
    U[Players / Users] -->|HTTPS / HTTP| LB[AWS Load Balancer]
    LB --> SVC[Kubernetes Service]
    SVC --> DEP[Amazon EKS Deployment]
    DEP --> POD1[Board Game App Pod]
    DEP --> POD2[Board Game App Pod]
    POD1 --> APP[Spring Boot Application]
    POD2 --> APP
    APP --> WEB[Thymeleaf UI / REST APIs]
    APP --> DB[(H2 Database)]

    DEV[Developer] -->|Push to main| GH[GitHub Repository]
    GH --> GHA[GitHub Actions]
    GHA --> BUILD[Maven Build]
    BUILD --> SQ[SonarQube Analysis]
    BUILD --> TRIVY[Trivy Image Scan]
    BUILD --> DOCKER[Docker Image Build]
    DOCKER --> ECR[Amazon ECR]
    ECR -->|Image pull / deploy reference| DEP
    GHA -->|kubectl apply / update kubeconfig| EKS[Amazon EKS Cluster]
    EKS --> DEP

    TF[Terraform] --> VPC[AWS VPC / Subnets / Routing]
    TF --> EKS
    TF --> ECR
    TF --> EC2[EC2 DevSecOps Tools Host]
```

### Request flow

1. A player accesses the application through the Kubernetes LoadBalancer Service.
2. The Service routes traffic to the Spring Boot application pods running in the EKS Deployment.
3. Spring MVC controllers handle page requests and REST API calls.
4. Thymeleaf renders the web pages; Spring Security controls authentication and role-based access.
5. The application uses the configured H2 database for application data.

### CI/CD and infrastructure flow

1. A developer pushes code to the GitHub repository's main branch.
2. GitHub Actions runs the Maven build and the configured SonarQube and Trivy checks.
3. The workflow builds a Docker image and pushes it to Amazon ECR.
4. The workflow configures access to the EKS cluster and applies the Kubernetes manifests.
5. Terraform defines the AWS infrastructure components, including networking, ECR, EKS, IAM and the EC2 tools host.

### How to explain this project to a recruiter

**30–45 second explanation:**

"I developed a Java Spring Boot board game application and worked on preparing its AWS DevSecOps deployment architecture. The application provides game listings, user authentication, reviews and score tracking. On the deployment side, I containerized the application using Docker and configured Kubernetes manifests for running it on Amazon EKS. I used Terraform to define AWS infrastructure such as the VPC, subnets, ECR and EKS. I also configured a GitHub Actions pipeline that builds the application, runs SonarQube analysis and Trivy image scanning, pushes the image to ECR and applies the Kubernetes deployment. This project helped me understand how application development, infrastructure as code, containerization and CI/CD fit together."

**If the interviewer asks whether it is live in AWS:**

" I have implemented the application and prepared the infrastructure and CI/CD configuration in the repository. I would distinguish that from a fully verified production deployment; I am not claiming a live production rollout unless I have validated it end to end."

### Be ready to explain these five areas

- **Application:** Spring Boot controllers, Thymeleaf, Spring Security and H2.
- **Containerization:** Why Docker packages the application and its runtime.
- **CI/CD:** What each GitHub Actions stage does and how code reaches the image registry.
- **AWS infrastructure:** Why VPC, subnets, IAM, ECR and EKS are used.
- **Kubernetes:** How a Deployment maintains pods and how a Service exposes the application.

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