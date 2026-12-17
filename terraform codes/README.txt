PROYECTO TERRAFORM - AWS ACADEMY LEARNER LAB / LabRole
=====================================================

OBJETIVO
Crear una instancia EC2 pequeña con una página HTTP de prueba, usando
recursos que normalmente están disponibles en Learner Lab y evitando
crear roles IAM, buckets S3, NAT Gateway, Elastic IP o una VPC nueva.

IMPORTANTE SOBRE LabRole
- Inicia el Learner Lab y espera a que indique que está activo.
- Usa las credenciales temporales entregadas por AWS Academy (AWS CLI).
- No crees un usuario IAM ni claves permanentes.
- Terraform utiliza las credenciales temporales de la sesión. No se configura
  un bloque assume_role ni se intenta crear/asignar un rol.
- Las políticas exactas varían según el curso/laboratorio. Si una acción está
  bloqueada por LabRole, no se puede resolver desde Terraform: se debe adaptar
  el recurso o solicitar autorización al docente.

REQUISITOS
- Terraform CLI instalado.
- AWS CLI instalado.
- Learner Lab activo.
- Región habilitada en el laboratorio.
- Credenciales temporales de Learner Lab cargadas en AWS CLI.

PREPARACIÓN
1. Descomprime el ZIP en una carpeta, por ejemplo terraform-eft.
2. Abre esa carpeta en VS Code.
3. Copia terraform.tfvars.example a terraform.tfvars.
4. Revisa aws_region. Debe ser una región habilitada en tu Learner Lab.
5. Cambia allowed_ssh_cidr por tu IP pública con /32. Para una prueba rápida
   se deja 0.0.0.0/0, pero es menos seguro; cámbialo antes de entregar.

CARGAR CREDENCIALES
En AWS Academy, abre AWS Details / AWS CLI y copia las credenciales temporales
en la terminal de tu entorno, siguiendo el formato entregado por el laboratorio.
No compartas Access Key, Secret Key ni Session Token.

En Windows PowerShell, si el laboratorio entrega los tres valores por separado:
$env:AWS_ACCESS_KEY_ID="VALOR_TEMPORAL"
$env:AWS_SECRET_ACCESS_KEY="VALOR_TEMPORAL"
$env:AWS_SESSION_TOKEN="TOKEN_TEMPORAL"
$env:AWS_DEFAULT_REGION="us-east-1"

No escribas las credenciales en archivos .tf ni las subas a GitHub.
Comprueba la sesión con:
aws sts get-caller-identity

EJECUCIÓN
Ejecuta desde la carpeta del proyecto:

terraform fmt -recursive
terraform init
terraform validate
terraform plan
terraform apply

Escribe yes cuando Terraform solicite confirmación.

VERIFICACIÓN
- En la terminal: terraform output
- Abre el valor website_url en el navegador.
- Debe aparecer el texto configurado en web_page_text.
- En AWS Console > EC2 > Instances, comprueba que la instancia esté Running.
- En EC2 > Security Groups, comprueba las reglas HTTP 80 y SSH 22.
- Guarda capturas de terraform validate, terraform plan, terraform apply,
  terraform output, la página web y la instancia EC2 en estado Running.

MEJORAS / FUNCIONES DE TERRAFORM INCLUIDAS
1. data.aws_ami + most_recent: selecciona automáticamente la AMI más reciente
   que cumple los filtros, sin escribir un ID fijo.
2. sort(data.aws_subnets.default.ids)[0]: ordena las subredes y selecciona
   una de forma determinista.
3. Variables y validation: permiten cambiar región, tipo de instancia,
   texto web y CIDR SSH validando el formato.
4. Módulo público terraform-aws-modules/ec2-instance/aws: reutiliza código
   publicado en Terraform Registry para la creación de EC2.
5. Backend local: guarda el estado en terraform.tfstate sin requerir S3.

CICLO DE VIDA Y ESTADO
- terraform plan: revisa cambios antes de aplicarlos.
- terraform apply: crea o actualiza los recursos.
- terraform state list: muestra recursos administrados.
- terraform state show DIRECCION: inspecciona un recurso.
- terraform plan -refresh-only: detecta diferencias con AWS.
- terraform apply -refresh-only: actualiza el estado según lo observado.
- terraform destroy: elimina los recursos creados por este proyecto.

BACKEND
Se utiliza backend local de forma intencional. Un backend S3 remoto puede
requerir permisos para crear/configurar buckets, cifrado, versionado y bloqueo
de estado que una cuenta Learner Lab puede no conceder. El backend local
permite demostrar la configuración y el uso del estado sin pedir esos permisos.
No es un backend compartido para trabajo en equipo.

LIMITACIONES / POSIBLES ERRORES
- No existe VPC por defecto: el data source aws_vpc.default fallará. Confirma
  en la consola que la región tenga una VPC por defecto; no se crea una nueva
  automáticamente para evitar permisos adicionales.
- No hay subred por defecto: confirma que exista al menos una subred en la VPC.
- UnauthorizedOperation / AccessDenied: la política de LabRole bloquea esa
  acción. Copia el mensaje exacto y consulta al docente; no intentes crear
  permisos IAM.
- InsufficientInstanceCapacity: prueba otro tipo de instancia pequeño permitido
  por el laboratorio.
- InvalidAMIID.NotFound: revisa región y filtros de AMI.
- HTTP no carga inmediatamente: espera 2-3 minutos a que termine user_data.
  Verifica que la instancia tenga IP pública y que el grupo permita TCP/80.
- Si el módulo 5.8.0 no está disponible o la versión de Terraform es antigua,
  consulta el registro público y ajusta la versión compatible.

LIMPIEZA
Cuando termines y hayas tomado las capturas:
terraform destroy
Confirma con yes. Esto evita dejar recursos facturables activos.

RELACIÓN CON LA PAUTA
- IL2.1: init, validate, plan, apply, state, refresh-only y destroy.
- IL2.3: backend local, plan y refresh-only para revisar el estado.
- IL3.1: provider AWS, VPC/subnet/AMI mediante data sources, Security Group y EC2.
- IL3.3: validate/plan y diagnóstico de errores.
- IL4.1: módulo público del Terraform Registry.
- I5.2: variables, validación, data sources, sort y selección automática de AMI.
- Ítem II: se parametrizan región, tipo de instancia, CIDR y contenido web.

NOTA
La pauta indica demostrar el proyecto Terraform del semestre. Este ejemplo es
una base de demostración compatible con restricciones habituales de Learner
Lab; si el docente exige recursos específicos de tu proyecto original, deben
incorporarse respetando los permisos reales de LabRole.
