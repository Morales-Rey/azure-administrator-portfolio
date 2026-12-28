# Red hub-and-spoke en Azure con NVA en Linux

Red segmentada en Azure donde todo el tráfico entre áreas pasa por un equipo
central que enruta, filtra y da salida a internet. Incluye el diagnóstico de
una falla que no era visible en Terraform ni en el portal.

> Laboratorio personal en una suscripción propia de Azure. El código base se
> preparó con apoyo de IA; el despliegue, las pruebas y el diagnóstico son míos.

## Resultados

- 3 redes virtuales y 36 recursos desplegados y destruidos con Terraform.
- Una sola IP pública. Las máquinas de los spokes solo se alcanzan por la NVA.
- `app` llega a `datos` únicamente por TCP 8080. Lo demás se registra y se
  descarta.
- Falla de conectividad diagnosticada con evidencia (INC-0201).

## Arquitectura

```mermaid
flowchart TD
    A[Mi equipo] -->|SSH desde una sola IP| N
    I[Internet] <-->|HTTP y HTTPS con NAT| N
    subgraph HUB[vnet-hub 10.20.0.0/24]
        N[vm-nva 10.20.0.4]
    end
    subgraph APP[vnet-app 10.21.0.0/24]
        P[vm-app 10.21.0.4]
    end
    subgraph DATOS[vnet-datos 10.22.0.0/24]
        D[vm-datos 10.22.0.4]
    end
    P -->|ruta 0.0.0.0/0| N
    N -->|solo TCP 8080| D
```

## Relación con mi experiencia

En mi trabajo administro una red con 5 VLANs y un MikroTik que enruta y filtra el tráfico entre ellas. Este laboratorio aplica el mismo principio en Azure: la NVA cumple la función del MikroTik y cada red virtual, la de una VLAN.

## Código

| Archivo | Contenido |
|---|---|
| `hub.tf` | Grupo de recursos, Network Watcher y red central |
| `nva.tf` | IP pública, NSG y máquina que enruta |
| `spokes.tf` | Redes `app` y `datos`, y la regla entre ellas |
| `modules/spoke` | Plantilla reutilizable de una red spoke |
| `cloud-init/` | Configuración inicial de la NVA y del servicio de datos |

## Pruebas

| Prueba | Esperado |
|---|---|
| `app` a `datos` por TCP 8080 | Permitido |
| `app` a `datos` por TCP 22 | Descartado por la NVA |
| `datos` a `app` por TCP 8080 | Descartado por la NVA |
| `app` a internet por HTTPS | Sale con la IP pública de la NVA |

![Plan de Terraform](./capturas/01-plan.png)

![Política de red](./capturas/02-politica-de-red.png)

![Topología](./capturas/03-topologia.png)

## INC-0201: la aplicación no alcanza los datos (simulado)

| Punto | Detalle |
|---|---|
| Síntoma | La aplicación en `vm-app` no podía consultar el servicio de `vm-datos` en el puerto 8080: tiempo de espera agotado |
| Descartado | `terraform plan` no mostró cambios. La ruta efectiva apuntaba a la NVA y el NSG permitía la conexión |
| Causa raíz | El reenvío de IP estaba desactivado dentro de Linux en la NVA (`ip_forward = 0`). En `tcpdump` los paquetes entraban a la NVA, pero no salían |
| Solución | Ejecuté `sudo sysctl --system` para volver a cargar la configuración permanente, que tenía el valor correcto |
| Verificación | `ip_forward` regresó a `1` y `curl` volvió a recibir respuesta de `vm-datos` |
| Prevención | Probar de forma continua la conexión de `vm-app` a `vm-datos` por el puerto 8080, con una alerta y un grupo de acción si falla |

El servicio no respondía y Terraform no encontraba cambios.

![Síntoma sin cambios en Terraform](./capturas/04-sintoma-sin-cambios.png)

Las rutas y el NSG estaban correctos.

![Rutas y NSG correctos](./capturas/05-rutas-y-nsg-correctos.png)

Los paquetes llegaban a la NVA, pero no salían.

![Causa raíz](./capturas/06-causa-raiz.png)

![Servicio restablecido](./capturas/07-servicio-restablecido.png)

## Decisiones

- **NVA en Linux en vez de Azure Firewall:** cuesta menos para un laboratorio y me obligó a configurar el enrutamiento, el filtrado y el NAT. A cambio, yo soy responsable de mantenerla y no tiene redundancia.
- **Filtrar en la NVA y en el NSG:** son dos capas. Si me equivoco en una regla de la NVA, el NSG de `datos` sigue aceptando solo el puerto 8080 desde `app`.
- **Un módulo para los spokes:** evita repetir el código. Las dos redes usan la misma plantilla y solo cambian los datos.

## Costo

El laboratorio cuesta alrededor de 0.20 USD por hora y se destruye al terminar.

![Recursos destruidos](./capturas/08-destruido.png)

## Limitaciones

- La NVA es un punto único de falla. En producción se usaría Azure Firewall o
  dos NVA con balanceador.
- La NVA también sirve como acceso SSH. En producción se usaría Azure Bastion.
- El estado de Terraform es local.
