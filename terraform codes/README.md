# AUY1103 – Terraform adaptado a instrucciones y rúbrica

## 1. Qué contiene
Este proyecto conserva la arquitectura de la entrega original: VPC, subredes, grupos de seguridad, instancias EC2 mediante módulo local, dos Application Load Balancers, target groups, listener y RDS MySQL. Se mantienen los ambientes `dev`, `qa` y `prod`.

Se corrigieron puntos que podían impedir una ejecución limpia:
- `dev.tfvars` ya no intenta restaurar un snapshot con un identificador fijo que puede no existir.
- Al restaurar un snapshot RDS, `username`, `password` y `db_name` quedan en `null`, porque esos datos se recuperan desde el snapshot.
- El módulo local `modules/servidor` define el bloque `root_block_device` directamente en `aws_instance`, con volumen `gp3` de 8 GiB. No se pasa como objeto a una variable del módulo.
- Se simplificó el mapa `alb_tipos` para que sea más legible.
- Se declara explícitamente el backend local para guardar el estado sin requerir permisos S3 adicionales.

## 2. Compatibilidad con AWS Academy Learner Lab
El proveedor AWS usa la cadena normal de credenciales del entorno. Inicia el Learner Lab y usa la terminal que ya tenga las credenciales temporales del laboratorio. No agregues claves IAM al código.

La infraestructura original crea recursos que pueden estar restringidos por `LabRole` o por las políticas del Learner Lab (por ejemplo, VPC, NAT Gateway, ALB y RDS). El código no puede saltarse esas restricciones. Si AWS devuelve `AccessDenied`, registra el recurso/acción denegada y no reemplaces permisos ni intentes usar credenciales ajenas.

Para controlar costos y evitar despliegues innecesarios:
- Ejecuta primero `dev`.
- No ejecutes `prod` con `apply` para la evaluación; usa `plan` para demostrar el cálculo de configuración.
- NAT Gateway, RDS Multi-AZ y ALB pueden generar costos mientras existan. Destruye los recursos de prueba cuando termines, si tu docente no indica conservarlos.

## 3. Requisitos evaluados y dónde se demuestran

| Indicador de la pauta | Evidencia en el proyecto |
|---|---|
| IL2.1 – comandos y ciclo de vida | `terraform init`, `fmt`, `validate`, `plan`, `apply`, `show`, `output`, `state list`, `destroy` |
| IL2.3 – backend y consistencia del estado | Backend `local` en `terraform.tf`; `terraform plan` posterior a `apply` debe mostrar `No changes`. Para un backend remoto S3 se incluye orientación abajo. |
| IL3.1 – recursos y data sources | `main.tf`, `balanceadores.tf`, `seguridad.tf`, `servidores.tf`, `rds.tf`; data sources de AZ, región, AMI e IP pública |
| IL3.3 – debugging | Validación, plan, mensajes de error y comparación del estado con `terraform state` / `terraform show` |
| IL4.1 – módulos | Módulo público `terraform-aws-modules/vpc/aws` y módulo local `modules/servidor` |
| I5.2 – funciones internas | `locals.tf`: `lookup`, `format`, `trimspace`, `lower`, `replace`, `title`, `join`, `merge`, `min`, `slice`, `cidrsubnet`, `distinct`, `contains`, `length`, `flatten`, `coalesce`, `try`; además `templatefile`, `file`, `upper`, `substr`, `trimsuffix` |

## 4. Mejoras explícitas para explicar en la evaluación
1. **Configuración por ambiente:** `locals.tf` usa un mapa `config` y `lookup()` para calcular cantidad de backends, tipo de instancia, zonas y retención de respaldos. Así no se repiten valores en cada recurso.
2. **Reglas de seguridad condicionales:** `for_each`, `dynamic` y expresiones condicionales agregan SSH solo en `dev`, HTTP según ambiente y reglas MySQL de prueba solo en `dev`.
3. **Nombres y etiquetas normalizados:** `lower()`, `replace()`, `trimspace()`, `format()`, `substr()`, `trimsuffix()` y `merge()` producen nombres consistentes y etiquetas comunes.
4. **Módulos reutilizables:** el módulo local `modules/servidor` permite crear una o varias EC2 con la misma definición; el módulo público VPC abstrae la creación de red.
5. **Datos existentes:** los data sources consultan zonas de disponibilidad, región, AMI Ubuntu e IP pública en vez de codificar esos datos manualmente.

## 5. Ejecución paso a paso
Desde la carpeta raíz del proyecto:

```bash
terraform fmt -recursive
terraform init
terraform validate
terraform plan -var-file="dev.tfvars" -out="dev.tfplan"
terraform show dev.tfplan
terraform apply "dev.tfplan"
terraform output
terraform state list
terraform plan -var-file="dev.tfvars"
```

La última ejecución de `plan` permite comprobar la idempotencia. Si todo está sincronizado debe indicar `No changes`.

Para revisar un recurso concreto:
```bash
terraform state show 'module.servidor_estatico.aws_instance.servidor[0]'
terraform show
```

Para comprobar los otros ambientes sin desplegarlos:
```bash
terraform plan -var-file="qa.tfvars"
terraform plan -var-file="prod.tfvars"
```

Para eliminar el ambiente de pruebas, solo si corresponde:
```bash
terraform destroy -var-file="dev.tfvars"
```

## 6. Backend remoto S3 (opcional)
El backend incluido es `local`, que funciona sin permisos S3 y mantiene el archivo `terraform.tfstate` en el directorio del proyecto. Esto permite demostrar almacenamiento y consistencia del estado en un entorno restringido.

Si el docente exige backend remoto, primero debe existir un bucket S3 autorizado para tu cuenta y tu rol debe tener permisos de lectura/escritura sobre él. En ese caso, reemplaza el bloque `backend "local"` de `terraform.tf` por:

```hcl
backend "s3" {
  bucket       = "NOMBRE-REAL-DEL-BUCKET"
  key          = "auy1103/terraform.tfstate"
  region       = "us-east-1"
  encrypt      = true
  use_lockfile = true
}
```

Luego ejecuta `terraform init -migrate-state`. No uses un nombre de bucket inventado ni configures este backend si el rol no tiene permisos. No subas el archivo de estado a GitHub: puede contener datos sensibles.

## 7. Evidencias recomendadas para la evaluación
1. `terraform version` y carpeta del proyecto.
2. `terraform fmt -recursive` y `terraform validate`.
3. `terraform init` mostrando la inicialización del backend y módulos/proveedores.
4. `terraform plan -var-file="dev.tfvars"` mostrando recursos propuestos.
5. `terraform apply` exitoso o, si hay `AccessDenied`, captura del error con explicación de la restricción del laboratorio.
6. Consola AWS mostrando los recursos que sí se pudieron crear.
7. `terraform output` y `terraform state list`.
8. Segundo `terraform plan` con `No changes`.
9. Código de `locals.tf`, `modules/servidor` y `main.tf` para demostrar funciones, módulo y data sources.
10. `terraform plan` de `qa` y `prod` sin aplicar esos ambientes.

## 8. Importante antes de ejecutar
- Revisa `region` en `variables.tf`.
- Los nombres `empresa` y `plataforma` son valores de ejemplo; puedes cambiarlos manteniendo las validaciones.
- `snapshot_restauracion` debe quedar `null` salvo que tengas un snapshot real y accesible.
- No compartas `terraform.tfstate`, contraseñas ni salidas sensibles.
- La ejecución real depende de los permisos disponibles en tu Learner Lab.
