# DevOps EFT | Cloud Native CI/CD & Observability

<p align="center"><strong>Cuidarte360 · Cloud Native Healthcare Platform</strong></p>

![Java](https://img.shields.io/badge/Java-21-orange) ![Docker](https://img.shields.io/badge/Docker-Containers-2496ED?logo=docker) ![AWS](https://img.shields.io/badge/AWS-EKS-FF9900) ![GitHub](https://img.shields.io/badge/CI%2FCD-GitHub_Actions-2088FF?logo=githubactions) ![Istio](https://img.shields.io/badge/Istio-Service_Mesh-466BB0) ![Sonar](https://img.shields.io/badge/SonarQube-Quality-4E9BCD) ![Prometheus](https://img.shields.io/badge/Prometheus-Metrics-E6522C)

Proyecto académico de Ingeniería DevOps — Duoc UC. Evolución de CuidartePlus EV2, con microservicios Usuarios y Pacientes, PostgreSQL y automatización CI/CD.

## Arquitectura objetivo

```mermaid
flowchart LR
 GitHub --> Actions --> GHCR --> EKS
 EKS --> Istio --> Usuarios & Pacientes
 Usuarios & Pacientes --> PostgreSQL
 Istio --> Prometheus --> Kiali
 EKS --> CloudWatch
```

## Ejecución local

Copiar `.env.example` a `.env` y reemplazar contraseña y JWT por valores aleatorios (mínimo 32 bytes para JWT). Ejecutar `docker compose up -d --build --wait` y `bash scripts/acceptance-tests.sh`. No utilizar datos clínicos reales.

## AWS Academy

Desde Git Bash o WSL, configurar credenciales temporales AWS (incluido session token), instalar AWS CLI, kubectl, eksctl e istioctl compatibles. Ejecutar:

```bash
bash scripts/preflight.sh
bash scripts/create-cluster.sh
bash scripts/install-platform.sh
bash scripts/cloudwatch.sh
```

Los valores de versión EKS/Istio heredados de EV3 deben comprobarse contra las versiones disponibles en la cuenta antes de crear el clúster. El add-on CloudWatch requiere permisos del rol LabRole.

## CI/CD

Configurar variables `SONAR_PROJECT_KEY`, `SONAR_ORGANIZATION` y secreto `SONAR_TOKEN`. Deshabilitar análisis automático de Sonar si se usa CI. Configurar entorno GitHub `production` con aprobación, y secretos AWS temporales, `POSTGRES_PASSWORD`, `JWT_SECRET`. Publicar ambos paquetes GHCR como públicos para este laboratorio (solo código y datos sintéticos); si son privados, configurar imagePullSecrets antes del despliegue. El clúster debe existir y autorizar a la identidad del pipeline.

Push a develop y PR hacia main ejecutan validaciones; push a main publica y despliega tras aprobación. Configurar reglas de protección de ramas y revisión real en GitHub. GHCR sustituye Docker Hub por solicitud del usuario; confirmar aceptación docente.

## Observabilidad

```bash
kubectl -n istio-system port-forward svc/kiali 20001:20001
kubectl -n istio-system port-forward svc/prometheus 9090:9090
kubectl -n istio-system port-forward svc/istio-ingressgateway 8080:80
bash scripts/generate-traffic.sh
```

Consultar CloudWatch Container Insights y logs. PostgreSQL usa almacenamiento efímero para la demostración; no es apto para producción real. El endpoint de consulta de usuarios del proyecto original requiere revisión de autorización antes de exponerlo públicamente.

## Limpieza

`bash scripts/cleanup.sh` elimina el clúster tras confirmación. Verificar recursos residuales y logs en AWS.

## Estado

Base de trabajo sin validación de compilación ni despliegue real. Pendientes: pruebas funcionales completas, cobertura, permisos, dashboards personalizados y evidencias. Las decisiones técnicas y reflexiones deben ser redactadas y validadas por el equipo. Declarar el uso de IA conforme a la pauta.
