# Guestbook microservices

Go microservices for the guestbook app, built by Jenkins and deployed to Amazon EKS.
The AWS infrastructure (VPC, EKS, ECR, Jenkins/SonarQube server) lives in
[guestbook-infra](https://github.com/phuocan803/guestbook-infra).

## Layout

| Path | Description |
| --- | --- |
| `web/` | Static frontend (port 3001) |
| `gateway/` | Public entry point, routes to web and APIs (port 3000) |
| `entry-service/` | Guestbook entries, Redis master/replica, publishes to NATS (port 8080) |
| `like-service/` | Likes, own Redis, subscribes to NATS (port 8082) |
| `k8s/` | Kustomize manifests for the `guestbook` namespace |
| `Jenkinsfile` | CI/CD: test, SonarQube, Trivy, build, push to ECR, deploy to EKS |
| `sonar-project.properties` | SonarQube project settings |

## Run locally

```bash
docker compose -f docker-compose.local.yml up --build
# open http://localhost:3000
```

## Tests

```bash
for s in web gateway entry-service like-service; do (cd $s && go test ./...); done
```
