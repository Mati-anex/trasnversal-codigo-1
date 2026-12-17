# AUY1103 - EP3 adaptado a AWS Academy Learner Lab

Proyecto Terraform ajustado para un entorno de estudiante que utiliza credenciales temporales de AWS Academy y el rol LabRole.

## Consideraciones de Learner Lab

- No crea roles IAM ni políticas IAM.
- No crea NAT Gateway: evita un costo por hora.
- Usa instancias EC2 pequeñas y una sola instancia en `dev`.
- RDS está desactivado por defecto (`crear_rds = false`).
- El ALB es opcional. Si el laboratorio deniega permisos de Elastic Load Balancing, cambia `crear_alb = false`.
- No se puede garantizar que todos los servicios estén habilitados en todas las cuentas Learner Lab. La autorización final depende de las políticas activas del laboratorio y sus cuotas.

## Requisitos

- Terraform 1.10 o superior.
- AWS CLI configurado con las credenciales temporales vigentes de Learner Lab.
- Región habilitada en AWS Academy.

## 1. Preparar variables

Edita `env/dev.tfvars`:
- Reemplaza `REEMPLAZA TU NOMBRE`.
- Reemplaza `REEMPLAZA_TU_IP/32` por tu IP pública con `/32`.
- Comprueba la región habilitada en tu Learner Lab.

No guardes credenciales dentro de los archivos `.tf`.

## 2. Inicializar y validar

```bash
terraform init
terraform fmt -recursive
terraform validate
terraform plan -var-file="env/dev.tfvars"
```

## 3. Desplegar

```bash
terraform apply -var-file="env/dev.tfvars"
```

Confirma con `yes` cuando hayas revisado el plan.

Al finalizar, revisa `url_aplicacion`, `vpc_id` e `instancias_ec2`.

## 4. Si LabRole deniega el ALB

En `env/dev.tfvars`, cambia:

```hcl
crear_alb = false
```

Luego ejecuta:

```bash
terraform plan -var-file="env/dev.tfvars"
terraform apply -var-file="env/dev.tfvars"
```

La aplicación se publicará directamente mediante la IP pública de EC2. Esto permite demostrar EC2, VPC, subredes, Security Groups, data sources y módulo local, aunque no se podrá evidenciar el balanceador.

## 5. Backend remoto S3 (indicador IL2.3)

El backend S3 requiere un bucket creado previamente y permisos S3 compatibles con LabRole.

1. Crea un bucket S3 único desde la consola AWS, en la misma región del proyecto.
2. Activa el versionado y el cifrado predeterminado.
3. Copia `backend/backend.tf.example` a la raíz del proyecto con el nombre `backend.tf`.
4. Sustituye el nombre del bucket y la región.
5. Ejecuta `terraform init -migrate-state` para migrar el estado local.

El backend usa `use_lockfile = true` para bloqueo nativo de estado. Requiere Terraform 1.10 o superior. Si LabRole deniega las operaciones S3 necesarias, no podrás completar este indicador en esa cuenta: documenta el error y solicita al docente un bucket/rol autorizado. No simules que el backend remoto está funcionando.

## 6. Pruebas de ciclo de vida y debugging

```bash
terraform plan -var-file="env/dev.tfvars"
terraform apply -var-file="env/dev.tfvars"
terraform state list
terraform state show module.servidor.aws_instance.this[0]
terraform plan -refresh-only -var-file="env/dev.tfvars"
terraform destroy -var-file="env/dev.tfvars"
```

Para depurar:

```bash
terraform validate
terraform plan -var-file="env/dev.tfvars"
TF_LOG=ERROR terraform plan -var-file="env/dev.tfvars"
```

No publiques archivos `terraform.tfstate`, `.terraform/`, credenciales ni archivos `.tfvars` con datos sensibles.

## 7. Evidencias recomendadas para la pauta

| Indicador | Evidencia |
|---|---|
| IL2.1 | Capturas de `init`, `validate`, `plan`, `apply`, `state list` y `destroy`. |
| IL2.3 | Configuración del backend S3, versionado del bucket y estado remoto. |
| IL3.1 | VPC, subredes, EC2, Security Groups y, si está permitido, ALB y RDS. |
| IL3.3 | Error real, diagnóstico, cambio aplicado y nuevo `plan` exitoso. |
| IL4.1 | Módulo `terraform-aws-modules/vpc/aws` del Terraform Registry y módulo local `modules/servidor`. |
| I5.2 | `locals.tf`: lookup, format, replace, join, title, cidrsubnet, slice, min y templatefile. |

## 8. Costos y limpieza

El ALB, EC2, EBS, direcciones IPv4 públicas y RDS pueden generar cargos o consumir créditos del laboratorio. RDS está desactivado por defecto. Destruye los recursos al terminar:

```bash
terraform destroy -var-file="env/dev.tfvars"
```

El bucket del backend no se elimina con este comando. Verifica que el estado remoto siga disponible antes de eliminarlo.
