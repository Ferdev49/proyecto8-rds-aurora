# Proyecto 8: RDS Aurora MySQL

**Base de datos relacional serverless y escalable en AWS usando Terraform Infrastructure as Code.**

---

## 📋 Descripción General

Este proyecto implementa un **cluster de base de datos Aurora MySQL** completamente gestionado por AWS. Aurora es una base de datos relacional compatible con MySQL que ofrece alto rendimiento, escalabilidad automática y backups continuos.

**Objetivo:** Aprender a desplegar bases de datos empresariales con alta disponibilidad, respaldos automáticos y monitoreo centralizado.

---

## 🎯 ¿Qué se espera que pase?

Cuando ejecutes `terraform apply`:

1. ✅ **VPC se crea** con subnets para base de datos
2. ✅ **DB Subnet Group se crea** para multi-AZ
3. ✅ **Security Group se crea** para controlar acceso
4. ✅ **RDS Cluster se crea** (Aurora MySQL)
5. ✅ **RDS Instance se crea** dentro del cluster
6. ✅ **CloudWatch Logs se configura** para error y slow queries
7. ✅ **Encryption se habilita** para seguridad
8. ✅ **Backups automáticos** cada 24 horas (retención 7 días)

**Resultado:** Base de datos lista para aplicaciones, con endpoint público para conexión remota.

---

## 🏗️ Arquitectura

```
[ Internet (0.0.0.0/0) ]
          │
          ▼
   [ Internet Gateway ]
          │
          ▼
┌───────────────────────────────────────────────────────────────────────────────┐
│ VPC (10.0.0.0/16) ── Región: us-east-1 | Ambiente: dev | Proyecto: proyecto8 │
│                                                                               │
│  ┌─────────────────────────────────────────────────────────────────────────┐  │
│  │ PUBLIC SUBNETS (Capa de Balanceo de Carga)                              │  │
│  │                                                                         │  │
│  │   us-east-1a (10.0.1.0/24)             us-east-1b (10.0.2.0/24)         │  │
│  │   ┌────────────────────────┐           ┌────────────────────────┐       │  │
│  │   │ [ NAT Gateway ]        │           │                        │       │  │
│  │   │                        │           │                        │       │  │
│  │   │ [ Application Balancer ]<─ Public ─>│ [ Application Balancer ]       │  │
│  │   │   (Puerto 80 / Publico)│   DNS     │   (Puerto 80 / Publico)│       │  │
│  │   └───────────┬────────────┘           └───────────┬────────────┘       │  │
│  └───────────────┼────────────────────────────────────┼────────────────────┘  │
│                  │                                    │                       │
│                  ▼ (Tráfico HTTP redirigido)          ▼                       │
│  ┌─────────────────────────────────────────────────────────────────────────┐  │
│  │ PRIVATE SUBNETS (Capa de Aplicacion - ECS Fargate & Auto Scaling)       │  │
│  │                                                                         │  │
│  │   Security Group ECS: Ingress [80] ONLY from ALB Security Group         │  │
│  │   ECS Cluster / Service: Escala de 2 a 4 tareas (nginx)                 │  │
│  │                                                                         │  │
│  │   us-east-1a (10.0.10.0/24)            us-east-1b (10.0.11.0/24)        │  │
│  │   ┌────────────────────────┐           ┌────────────────────────┐       │  │
│  │   │ [ ECS Task 1 ] (nginx) │           │ [ ECS Task 2 ] (nginx) │       │  │
│  │   └───────────┬────────────┘           └───────────┬────────────┘       │  │
│  └───────────────┼────────────────────────────────────┼────────────────────┘  │
│                  │                                    │                       │
│                  └───────────────┐    ┌───────────────┘                       │
│                                  │    │ (Queries SQL - Puerto 3306)           │
│                                  ▼    ▼                                       │
│  ┌─────────────────────────────────────────────────────────────────────────┐  │
│  │ DATABASE SUBNETS (Capa de Datos Privada - Multi-AZ)                     │  │
│  │                                                                         │  │
│  │   Security Group BD: Ingress [3306] (Permite acceso para appdb)         │  │
│  │   Cluster Aurora: Encriptación en tránsito/reposo | Failover < 1 min   │  │
│  │                                                                         │  │
│  │   us-east-1a (10.0.20.0/24)            us-east-1b (10.0.21.0/24)        │  │
│  │   ┌────────────────────────┐           ┌────────────────────────┐       │  │
│  │   │ AWS RDS Aurora MySQL   │           │ AWS RDS Aurora MySQL   │       │  │
│  │   │ [ Writer Instance ]    │ ◄──Replic.│ [ Reader Instance ]    │       │  │
│  │   │ (Primary - db.t2.small)│   Auto──► │ (Optional- db.t2.small)│       │  │
│  │   │ Reads & Writes         │           │ Reads Only (Escalar)   │       │  │
│  │   └────────────────────────┘           └────────────────────────┘       │  │
│  │   Storage (Shared, Auto-Scaling): Crece automáticamente según necesidad │  │
│  └─────────────────────────────────────────────────────────────────────────┘  │
└───────────────────────────────────────────────────────────────────────────────┘
          ▲                                                 │
          │ (Pull imagen)                                   ▼ (Logs centralizados)
   [ Amazon ECR ]                                    [ CloudWatch Logs ]
                                                       ├── /aws/ecs/ (Tareas)
                                                       ├── /aws/rds/cluster/proyecto8/
                                                       │     ├── error     (Retención
                                                       │     └── slowquery   7 días)
                                                       └── [ Automated Backups ] (7 días)
```

---

## 📦 Estructura del Proyecto

```
proyecto8-rds-aurora/
├── providers.tf              # Configuración de AWS Provider
├── variables.tf              # Variables de Terraform
├── main.tf                   # Recursos: VPC, RDS Cluster, Monitoring
├── outputs.tf                # Outputs (endpoints, credentials, etc)
├── terraform.tfvars          # Valores de variables
├── .gitignore                # Archivos a ignorar
└── README.md                 # Este archivo
```

---

## 🚀 Uso Rápido

### Prerequisitos

- **Terraform** 1.0+ ([Descargar](https://www.terraform.io/downloads))
- **AWS CLI** configurado
- **MySQL Client** (opcional, para conectarse: `mysql-client`)

### Instalación y Despliegue

```bash
# 1. Clona el repositorio
git clone https://github.com/Ferdev49/proyecto8-rds-aurora.git
cd proyecto8-rds-aurora

# 2. Inicializa Terraform
terraform init

# 3. Revisa qué se va a crear
terraform plan

# 4. Crea la infraestructura (5-15 minutos)
terraform apply

# 5. Ve los outputs
terraform output

# 6. Obtén credenciales
echo "Usuario: $(terraform output -raw rds_master_username)"
echo "Password: $(terraform output -raw rds_master_password)"
echo "Endpoint: $(terraform output -raw rds_cluster_endpoint)"

# 7. Destruye (para evitar costos)
terraform destroy
```

---

## 📊 Componentes Creados

### VPC y Networking

```
VPC CIDR: 10.0.0.0/16
DB Subnets: 2 (multi-AZ)
  - Subnet 1: 10.0.20.0/24 (us-east-1a)
  - Subnet 2: 10.0.21.0/24 (us-east-1b)
```

**Propósito:** Aislamiento de red, alta disponibilidad en múltiples zonas.

---

### RDS Aurora Cluster

```
Motor: Aurora MySQL 5.7
Instancias: 1 (escalable a más)
Clase: db.t2.small
Puerto: 3306
Base de datos inicial: appdb
```

**Características:**
- ✅ Backups automáticos (7 días)
- ✅ Encriptación en tránsito y reposo
- ✅ Multi-AZ automático
- ✅ Failover automático (< 1 minuto)
- ✅ Read replicas (escalado de lectura)
- ✅ CloudWatch Logs

---

### Security Group

```
Ingress:
  - Puerto 3306 (MySQL)
  - CIDR: 0.0.0.0/0 (desde cualquier lugar)

Egress:
  - Todo permitido
```

**Propósito:** Controlar quién puede conectarse a la BD.

---

### CloudWatch Logs

```
Error Logs: /aws/rds/cluster/proyecto8/error
Slow Query Logs: /aws/rds/cluster/proyecto8/slowquery
Retención: 7 días
```

**Propósito:** Monitoreo y debugging centralizado.

---

## 🔧 Variables Configurables

Edita `terraform.tfvars`:

```hcl
aws_region = "us-east-1"              # Región AWS
environment = "dev"                   # Ambiente
project_name = "proyecto8"            # Nombre proyecto

# Networking
vpc_cidr         = "10.0.0.0/16"
db_subnet_1_cidr = "10.0.20.0/24"
db_subnet_2_cidr = "10.0.21.0/24"

# Database
database_name           = "appdb"              # BD inicial
db_username             = "admin"              # Usuario maestro
db_port                 = 3306                 # Puerto MySQL
instance_class          = "db.t2.small"        # Tamaño instancia
backup_retention_period = 7                    # Días de retención
skip_final_snapshot     = true                 # Skip snapshot al destruir
```

---

## 📤 Outputs

Después de `terraform apply`:

```bash
$ terraform output

rds_cluster_id = "proyecto8-cluster"
rds_cluster_arn = "arn:aws:rds:us-east-1:xxx:cluster:proyecto8-cluster"

rds_cluster_endpoint = "proyecto8-cluster.c9akciq32.us-east-1.rds.amazonaws.com"
rds_cluster_reader_endpoint = "proyecto8-cluster-ro.c9akciq32.us-east-1.rds.amazonaws.com"

rds_instance_id = "proyecto8-instance-1"
rds_instance_arn = "arn:aws:rds:us-east-1:xxx:db:proyecto8-instance-1"

rds_master_username = "admin"
rds_master_password = "xxxxxxxxxxxxxxxxxx"
rds_database_name = "appdb"
rds_database_port = 3306

vpc_id = "vpc-xxxxxx"
security_group_id = "sg-xxxxxx"

rds_summary = {
  "backup_retention" = 7
  "cluster_id" = "proyecto8-cluster"
  "database_name" = "appdb"
  "encryption_enabled" = true
  "instance_class" = "db.t2.small"
  "instance_id" = "proyecto8-instance-1"
  "port" = 3306
  "reader_endpoint" = "proyecto8-cluster-ro.c9akciq32.us-east-1.rds.amazonaws.com"
  "region" = "us-east-1"
  "username" = "admin"
  "writer_endpoint" = "proyecto8-cluster.c9akciq32.us-east-1.rds.amazonaws.com"
}

connection_string = "mysql://admin:PASSWORD@proyecto8-cluster.c9akciq32.us-east-1.rds.amazonaws.com:3306/appdb"
```

---

## 🌐 Conectarse a la Base de Datos

### Desde MySQL Client

```bash
# Instala mysql-client
brew install mysql-client          # macOS
sudo apt install mysql-client      # Ubuntu/Debian

# Conecta
mysql -h proyecto8-cluster.c9akciq32.us-east-1.rds.amazonaws.com \
      -u admin \
      -p \
      -P 3306 \
      appdb

# Ingresa password cuando pida
```

### Desde Python

```python
import mysql.connector

connection = mysql.connector.connect(
    host="proyecto8-cluster.c9akciq32.us-east-1.rds.amazonaws.com",
    user="admin",
    password="your_password",
    database="appdb",
    port=3306
)

cursor = connection.cursor()
cursor.execute("SELECT VERSION()")
version = cursor.fetchone()
print(f"MySQL Version: {version[0]}")

connection.close()
```

### Desde Node.js

```javascript
const mysql = require('mysql2/promise');

const connection = await mysql.createConnection({
  host: 'proyecto8-cluster.c9akciq32.us-east-1.rds.amazonaws.com',
  user: 'admin',
  password: 'your_password',
  database: 'appdb',
  port: 3306
});

const [results] = await connection.execute('SELECT VERSION()');
console.log('MySQL Version:', results);
```

---

## 🔐 Seguridad

### Acceso Remoto

```bash
# Obtén la password
terraform output -raw rds_master_password

# Acceso desde tu IP
aws ec2 authorize-security-group-ingress \
  --group-id sg-xxxxx \
  --protocol tcp \
  --port 3306 \
  --cidr 0.0.0.0/0
```

### Cambiar Password

```sql
-- Desde MySQL
ALTER USER 'admin'@'%' IDENTIFIED BY 'new_password';
FLUSH PRIVILEGES;
```

---

## 📊 Monitoreo

### CloudWatch Metrics

```bash
# Ver métricas de CPU
aws cloudwatch get-metric-statistics \
  --namespace AWS/RDS \
  --metric-name CPUUtilization \
  --dimensions Name=DBClusterIdentifier,Value=proyecto8-cluster \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-02T00:00:00Z \
  --period 300 \
  --statistics Average
```

### CloudWatch Logs

```bash
# Ver error logs
aws logs tail /aws/rds/cluster/proyecto8/error --follow

# Ver slow queries
aws logs tail /aws/rds/cluster/proyecto8/slowquery --follow
```

---

## 💰 Costos Estimados

**Por mes (aprox):**
- RDS db.t2.small: **~$30**
- Data Transfer: **~$0-5**
- Backups (7 días): **Incluido**
- CloudWatch Logs: **~$1**
- **Total: ~$35-40/mes**

**Sin tráfico:** ~$30/mes

**Recomendación:** Destruye después de pruebas.

---

## 🔍 Debugging

### No puedo conectarme

```bash
# 1. Verifica Security Group
aws ec2 describe-security-groups --group-ids sg-xxxxx

# 2. Verifica que el cluster esté disponible
aws rds describe-db-clusters --db-cluster-identifier proyecto8-cluster

# 3. Verifica endpoint
terraform output rds_cluster_endpoint
```

### Base de datos lenta

```sql
-- Desde MySQL, ve queries lentas
SELECT * FROM mysql.slow_log;

-- Revisa índices
SHOW INDEX FROM tu_tabla;

-- Analiza queries
EXPLAIN SELECT * FROM tu_tabla;
```

### Backup falla

```bash
# Verifica estado de backups
aws rds describe-db-clusters \
  --db-cluster-identifier proyecto8-cluster \
  --query 'DBClusters[0].BackupRetentionPeriod'
```

---

## 🚀 Mejoras Futuras

- Agregar Read Replica para escalado de lectura
- Parameter Groups personalizados
- Enhanced Monitoring (roles IAM)
- Secrets Manager para password
- RDS Proxy para connection pooling
- Aurora Global Database (multi-región)

---

## 📚 Recursos Adicionales

- [RDS Aurora Documentation](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Aurora.html)
- [Aurora MySQL Documentation](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/Aurora.AuroraMySQL.html)
- [RDS Best Practices](https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_BestPractices.html)
- [Terraform AWS RDS](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rds_cluster)

---

**Última actualización:** Mayo 24, 2026
**Versión:** 1.0.0
**Estado:** ✅ Completado y Testeado