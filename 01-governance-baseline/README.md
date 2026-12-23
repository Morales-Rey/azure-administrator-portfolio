# Gobernanza de Azure con Terraform

Adopté con Terraform una configuración de gobernanza que ya existía en
Azure y la protegí contra borrados accidentales. Después resolví un cambio
no autorizado, simulado por mí, usando el código como referencia.

> Laboratorio personal en una suscripción propia de Azure.

## Resultados

- 6 recursos existentes ahora se administran con Terraform.
- Producción protegida con un bloqueo en Azure y `prevent_destroy`.
- Dos directivas activas durante todo el proceso.
- Cambio manual detectado, rastreado y corregido (INC-0101).

## Arquitectura

```mermaid
flowchart TD
    T[Código Terraform] --> S[Suscripción de Azure]
    S --> B[Presupuesto de 5 USD con 3 alertas]
    S --> P[Azure Policy: exige etiqueta Environment]
    S --> U[Azure Policy: limita regiones]
    S --> D[rg-az104-governance-dev]
    S --> R[rg-az104-governance-prod]
    R --> L[Bloqueo CanNotDelete]
```

## Código

| Archivo | Contenido |
|---|---|
| `providers.tf` | Versiones y conexión con Azure |
| `variables.tf` | Datos que cambian por entorno |
| `main.tf` | Grupos de recursos, etiquetas y bloqueo |
| `budget.tf` | Presupuesto y alertas |
| `policy.tf` | Directivas de etiquetas y regiones |
| `imports.tf` | Recursos existentes que se adoptaron |

## Cómo se hizo

### 1. Probar los controles contra Terraform

La directiva rechazó un grupo de recursos sin etiqueta.

![Directiva rechaza el recurso](./capturas/terraform/01-policy-bloquea-terraform.png)

Con la etiqueta, el recurso se creó y después se eliminó.

![Recurso corregido](./capturas/terraform/02-prueba-corregida.png)

### 2. Adoptar los recursos existentes

Declaré cada recurso en el código y lo vinculé con el que ya existía en Azure
mediante bloques `import`. Al terminar, el código y Azure coincidían.

![Código y nube coinciden](./capturas/terraform/05-sin-cambios.png)

## INC-0101: cambio no autorizado (simulado)

| Punto | Detalle |
|---|---|
| Síntoma | El entorno de desarrollo aparecía clasificado como producción y nadie había solicitado el cambio |
| Revisión | `terraform plan` mostró una diferencia entre mi código y lo que había en Azure. El registro de actividad mostró la hora y la cuenta que hizo el cambio |
| Causa raíz | La etiqueta `Environment` de `rg-az104-governance-dev` se cambió a mano en el portal, de `Development` a `Production` |
| Solución | Ejecuté `terraform apply` para regresar la etiqueta al valor definido en el código |
| Verificación | Volví a ejecutar `terraform plan` y respondió `No changes` |
| Prevención | Aplicar mínimo privilegio con RBAC, para que solo ciertas personas puedan modificar etiquetas |

![Diferencia detectada](./capturas/terraform/06-deriva-detectada.png)

![Autor del cambio](./capturas/terraform/07-registro-actividad.png)

![Corrección aplicada](./capturas/terraform/08-deriva-corregida.png)

## Prueba del bloqueo

Intenté eliminar el grupo de producción desde la terminal y Azure lo rechazó.

![Eliminación rechazada](./capturas/terraform/09-bloqueo-cli.png)

## Decisiones

- **Importar en vez de recrear:** no se interrumpe producción para cambiar
  la herramienta que la administra.
- **Inventario antes de escribir código:** el valor de la etiqueta `Project` no coincidía con mi documentación y había una segunda directiva sin
  documentar.
- **`prevent_destroy` en producción:** Terraform rechaza cualquier plan que
  intente borrar el grupo o su bloqueo. No protege contra borrados desde el
  portal; de eso se encarga el bloqueo `CanNotDelete`.
- **Datos privados fuera del repositorio:** `.gitignore` excluye el estado y
  los valores reales. Solo se publica una plantilla con datos falsos.

## Limitaciones

- El estado de Terraform es local. En un equipo de trabajo debe estar en
  un almacenamiento remoto con bloqueo.
- El presupuesto avisa, pero no detiene el gasto.

## Estado inicial

La primera versión se hizo en el portal y está documentada en
[capturas/portal](./capturas/portal/). Después se recreó con Bicep, y esa
versión es la que se adoptó con Terraform.
