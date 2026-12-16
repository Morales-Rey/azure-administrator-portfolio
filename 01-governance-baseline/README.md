# Azure Governance Baseline

## Descripción

Este proyecto implementa controles básicos de gobernanza en una
suscripción de Microsoft Azure.

El escenario representa una organización que necesita separar sus
entornos de desarrollo y producción, clasificar sus recursos mediante
etiquetas, evitar eliminaciones accidentales y exigir estándares
mínimos mediante Azure Policy.

## Objetivos

- Separar los entornos de desarrollo y producción.
- Aplicar una convención de etiquetas.
- Evitar la eliminación accidental de producción.
- Exigir la etiqueta `Environment` en los grupos de recursos.
- Supervisar costos mediante un presupuesto.
- Validar el funcionamiento de los controles.

## Arquitectura

```mermaid
flowchart TD
    A[Suscripción Azure] --> B[Presupuesto y alertas]
    A --> C[Azure Policy]
    A --> D[rg-az104-governance-dev]
    A --> E[rg-az104-governance-prod]
    C --> F[Exigir etiqueta Environment]
    E --> G[Bloqueo CanNotDelete]
```

## Recursos configurados

| Recurso | Nombre | Finalidad |
|---|---|---|
| Grupo de recursos | `rg-az104-governance-dev` | Entorno de desarrollo |
| Grupo de recursos | `rg-az104-governance-prod` | Entorno de producción |
| Bloqueo | `lock-prevent-accidental-deletion` | Impedir eliminación accidental |
| Policy Assignment | `pa-require-environment-tag-rg` | Exigir etiqueta `Environment` |
| Presupuesto | `budget-az104-labs` | Supervisar costos del laboratorio |

## Estrategia de etiquetas

| Etiqueta | Ejemplo | Finalidad |
|---|---|---|
| `Environment` | `Production` | Identificar el entorno |
| `Project` | `AZ104-Portfolio` | Relacionar recursos con el proyecto |
| `ManagedBy` | `Nombre` | Identificar al responsable |

## Implementación

### 1. Separación de entornos

Se crearon grupos de recursos independientes para desarrollo y
producción.

![Grupos de recursos](./02-resource-groups.png)

### 2. Etiquetado

Se agregaron etiquetas para identificar el entorno, el proyecto y el
responsable.

![Etiquetas](./03-resource-group-tags.png)

### 3. Protección de producción

Se configuró un bloqueo `CanNotDelete` sobre el grupo de producción.

![Bloqueo](./04-production-lock.png)

Al intentar eliminar el grupo, Azure rechazó la operación.

![Prueba del bloqueo](./05-lock-test-denied.png)

### 4. Aplicación de Azure Policy

Se asignó una directiva integrada para exigir la etiqueta
`Environment` en todos los grupos de recursos.

Una creación sin la etiqueta fue rechazada:

![Policy deniega recurso](./06-policy-deny-no-tag.png)

Una creación con la etiqueta fue aceptada:

![Policy acepta recurso](./07-policy-allows-tagged-rg.png)

### 5. Control de costos

Se configuró un presupuesto mensual con alertas de costo.

![Presupuesto](./01-budget.png)

> Un presupuesto genera notificaciones, pero no detiene automáticamente
> el consumo ni elimina los recursos.

## Pruebas realizadas

| Prueba | Resultado esperado | Resultado |
|---|---|---|
| Crear un grupo sin `Environment` | Operación denegada | Correcto |
| Crear un grupo con `Environment` | Operación permitida | Correcto |
| Eliminar producción con bloqueo | Operación denegada | Correcto |
| Consultar cumplimiento de Policy | Mostrar estado de cumplimiento | Correcto |

## Problemas encontrados

La asignación de Azure Policy no se aplicó inmediatamente. Fue necesario
esperar a que Azure propagara y evaluara la asignación antes de repetir
la prueba.

## Decisiones de diseño

- Se separaron desarrollo y producción para administrar cada entorno de forma independiente.
- Se utilizó Azure Policy para que el etiquetado no dependiera solamente de procesos manuales.
- Se aplicó un bloqueo a producción para reducir el riesgo de eliminación accidental.
- Se configuró un presupuesto antes de realizar laboratorios adicionales.

## Seguridad

Este repositorio no contiene:

- Credenciales.
- Contraseñas.
- Claves de acceso.
- Tokens.
- Identificadores completos de suscripción.
- Información de facturación.

## Costos

Los controles de gobernanza utilizados en este laboratorio no requieren
máquinas virtuales. El presupuesto solo genera alertas y no detiene
automáticamente los gastos.

## Habilidades demostradas

- Azure Resource Groups
- Azure Tags
- Azure Policy
- Resource Locks
- Cost Management
- Gobernanza de Azure
- Pruebas de cumplimiento
- Documentación técnica

## Referencias

- [Azure Policy](https://learn.microsoft.com/azure/governance/policy/)
- [Bloqueos de recursos](https://learn.microsoft.com/azure/azure-resource-manager/management/lock-resources)
- [Etiquetas de Azure](https://learn.microsoft.com/azure/azure-resource-manager/management/tag-resources)
- [Presupuestos de Azure](https://learn.microsoft.com/azure/cost-management-billing/costs/tutorial-acm-create-budgets)

## Aviso

Este es un proyecto educativo independiente. No es un producto oficial
de Microsoft ni contiene preguntas o materiales confidenciales de
certificación.
