# TVS Chat Control System — Containerized Deployment

This part of the project implements a **containerized architecture** for the TVS Chat Control System using **Docker and Docker Compose**.

The goal is to run the same application from the previous stage, but this time with a fully containerized infrastructure. The solution includes separate containers for the web application, the language model service, and the reverse proxy responsible for controlling external access.

The architecture allows services to communicate through internal Docker networks while controlling which services are externally exposed.

---

# Architecture Overview

The containerized solution consists of three main services:

- **entry** → reverse proxy (NGINX)
- **webapp** → Node.js chat application
- **llm** → Ollama language model service

The reverse proxy acts as the **single entry point** for external traffic.


Client
│
▼
NGINX (entry container)
│
▼
Web Application (Node.js container)
│
▼
Ollama LLM container


External requests always reach the **entry container**, which decides which internal service receives the request.

---

# Project Structure


cw4
├── webapp
│ └── Dockerfile
│
├── rudis
│ ├── docker-compose.yml
│ ├── nginx.conf
│ └── llm/
│ └── Dockerfile
│
└── probus
├── docker-compose.yml
├── tvschat-set-mode.sh
├── entry/
│ ├── Dockerfile
│ ├── nginx.dev.conf
│ ├── nginx.prod.conf
│ └── set-mode
│
└── llm/
├── Dockerfile
└── start-ollama.sh


---

# Technologies Used

The system integrates several technologies:

| Technology | Purpose |
|-----------|--------|
| Docker | containerization platform |
| Docker Compose | orchestration of multi-container applications |
| NGINX | reverse proxy |
| Node.js | chat web application |
| Ollama | local LLM execution |
| Bash | service control scripts |

---

# Web Application Container

The web application is packaged into a Docker image using a custom **Dockerfile**.

Key characteristics:

- Base image: `node:alpine`
- Working directory: `/home/node/chat`
- Application files copied into container
- Dependencies installed using `npm install`
- Application executed with:


node tvschat.js


The application exposes the port:


NODE_PORT = 54315


---

# LLM Container

The LLM container runs **Ollama**, responsible for executing the language model.

The image is derived from:


ollama/ollama


The model used in the system:


smollm2:135m


Two different strategies are implemented depending on the deployment environment.

---

# Environment 1 — Rudis

The **rudis** environment provides a basic container orchestration setup.

## Services

| Service | Description |
|------|-------------|
| entry | nginx reverse proxy |
| webapp | Node.js application |
| llm | Ollama language model |

## Characteristics

- nginx configuration provided through a **bind mount**
- llm image built using **multi-stage build**
- model is included during image build
- no volumes used for storing models

The solution runs using:


docker compose up -d


Ports exposed on host:

| Host Port | Service |
|----------|--------|
| 42025 | chat service |
| 40080 | nginx default page |

Network topology:


entry → webapp → llm


The reverse proxy **cannot access the LLM container directly**.

---

# Environment 2 — Probus

The **probus** environment extends the previous setup with a more flexible and production-ready configuration.

## Main Improvements

- persistent storage for LLM models
- dynamic nginx configuration
- network isolation between services

---

# Persistent Model Storage

The LLM container uses a **Docker volume**:


ollama_models


Mounted to:


/root/.ollama


This allows the language model to persist between container restarts.

---

# Custom LLM Startup Script

The container replaces the default entrypoint with a custom script.

Responsibilities of the script:

1. start the Ollama server
2. check if the model exists
3. download the model if necessary
4. keep the container running

Startup logic:


ollama serve &
ollama list
ollama pull smollm2:135m (if missing)
wait


---

# Reverse Proxy Container

The entry container is built from:


nginx:alpine


It includes two configurations:


nginx.prod.conf
nginx.dev.conf


The active configuration is selected using a symbolic link.

---

# Runtime Mode Switching

The entry container provides a script:


/usr/local/bin/set-mode


It allows switching between:


prod
dev


Mode switching reloads the nginx configuration.

---

# Network Isolation

In **production mode**, the reverse proxy cannot access the LLM container.

In **development mode**, the reverse proxy is connected to the LLM network.

This behaviour is implemented using Docker networks:


frontend_net
backend_net
llm_net


Network changes are controlled with:


docker network connect
docker network disconnect


---

# Mode Control Script

The script


tvschat-set-mode.sh


automates the process of switching between environments.

Usage:


./tvschat-set-mode.sh prod
./tvschat-set-mode.sh dev


The script performs:

1. docker network connect/disconnect
2. docker compose exec entry set-mode

---

# Running the System

To start the environment:


docker compose up -d


Check logs:


docker compose logs


Access container shell:


docker compose exec webapp sh


Stop the system:


docker compose down


---

# Connectivity Verification

The system must allow the following communication paths:

| From | To | Allowed |
|----|----|--------|
| entry | webapp | yes |
| webapp | llm | yes |
| entry | llm (prod) | no |
| entry | llm (dev) | yes |

This ensures that the LLM service remains protected in production environments.

---

# Summary

This stage of the project demonstrates how to deploy an application using a **container-based architecture**.

Key concepts implemented:

- Docker image creation
- multi-stage builds
- container networking
- service isolation
- reverse proxy configuration
- persistent storage with volumes
- runtime environment switching

The final solution provides a modular and reproducible infrastructure capable of running the chat application and its supporting services in both development and production scenarios.
