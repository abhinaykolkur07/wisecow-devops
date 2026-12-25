# Wisecow on Kubernetes

A Bash web server that returns a random quote from a cow, containerised and deployed with TLS.

## Run with Docker

    docker build -t wisecow:local .
    docker run --rm -p 4499:4499 wisecow:local
    # open http://localhost:4499

## Deploy on Kubernetes (Kind)

    kind create cluster --name wisecow
    kind load docker-image wisecow:local --name wisecow

    openssl req -x509 -newkey rsa:2048 -nodes -days 365 \
      -keyout tls.key -out tls.crt \
      -subj "/CN=localhost" -addext "subjectAltName=DNS:localhost"
    kubectl create secret tls wisecow-tls --cert=tls.crt --key=tls.key

    kubectl apply -f k8s/
    kubectl rollout status deployment/wisecow
    kubectl port-forward service/wisecow 8443:443
    # in another terminal
    curl -k https://localhost:8443

## CI

Each push to `main` builds the image and pushes it to `ghcr.io/<owner>/<repo>`.
To deploy that image, set it in `k8s/deployment.yaml`. A private package also
needs an `imagePullSecrets` entry.

## TLS note

The certificate is self-signed, for testing only. Never commit `tls.key`.
