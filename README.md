# OpenClaw Assistant Configuration - Raspberry Pi

Este repositorio contiene la configuración optimizada para el despliegue de **OpenClaw Assistant** en una Raspberry Pi (DietPi), enfocada en el monitoreo de hardware en tiempo real y seguridad de infraestructura.

## 🚀 Características Principales

* **Monitoreo de Hardware Real:** Configurado para leer métricas directamente del kernel (`/sys/class/thermal`) y cgroups, permitiendo visibilidad total de la temperatura de la CPU y uso real de RAM.
* **Seguridad Zero-Trust:** El socket de Docker se monta en modo **Solo Lectura (RO)** para el asistente, minimizando la superficie de ataque.
* **Red Optimizada:** Integración con Nginx Proxy Manager en **modo host** para garantizar la resolución DNS y la renovación automática de certificados SSL (Let's Encrypt).
* **Persistencia Segura:** Gestión de datos mediante volúmenes específicos, excluyendo archivos temporales y sensibles mediante `.gitignore`.

## 🛠️ Requisitos Técnico

* **OS:** DietPi / Raspberry Pi OS (Debian basado).
* **Kernel:** Soporte de cgroup habilitado para visibilidad de RAM.
* **Docker & Docker Compose.**

## 📦 Despliegue

1. Clonar el repositorio.
2. Crear un archivo `.env` basado en `env.example` con tus credenciales (Telegram Bot Token, etc.).
3. Ejecutar:
   ```bash
   docker-compose up -d


---

## 🇺🇸 English Version

```markdown
# OpenClaw Assistant Configuration - Raspberry Pi

This repository contains the optimized deployment configuration for **OpenClaw Assistant** on a Raspberry Pi (DietPi), focusing on real-time hardware monitoring and infrastructure security.

## 🚀 Key Features

* **Real Hardware Monitoring:** Configured to read metrics directly from the kernel (`/sys/class/thermal`) and cgroups, providing full visibility of CPU temperature and actual RAM usage.
* **Zero-Trust Security:** The Docker socket is mounted in **Read-Only (RO)** mode for the assistant, minimizing the attack surface.
* **Optimized Networking:** Integration with Nginx Proxy Manager in **host mode** to ensure DNS resolution and automatic SSL certificate renewal (Let's Encrypt).
* **Secure Persistence:** Data management through specific volumes, excluding temporary and sensitive files via `.gitignore`.

## 🛠️ Technical Requirements

* **OS:** DietPi / Raspberry Pi OS (Debian-based).
* **Kernel:** cgroup support enabled for RAM visibility.
* **Docker & Docker Compose.**

## 📦 Deployment

1. Clone the repository.
2. Create a `.env` file based on `env.example` with your credentials (Telegram Bot Token, etc.).
3. Run:
   ```bash
   docker-compose up -d
