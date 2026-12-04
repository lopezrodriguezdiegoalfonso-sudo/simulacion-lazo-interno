# simulacion-lazo-interno
# Persiana acústica con control automático del ángulo

Firmware del ESP32-S3 para una persiana de lamas que se monta por fuera de la ventana y ajusta su ángulo según el ruido exterior medido, para acercar el nivel interior al objetivo del perfil elegido.

Proyecto curricular para obtener el título de Ingeniero en Comunicaciones y Electrónica, ESIME Zacatenco, Instituto Politécnico Nacional, 2026.

Autores: Andrés Hernández Ortiz, Diego Alfonso López Rodríguez y Carol Camila López Pérez.
Asesores: Dra. Jesica Azucena Escobar Medina y Dr. Marcial Margarito Sánchez Sánchez.

## Qué hace

El programa corre en tres tareas de FreeRTOS:

- **Lazo interno (núcleo 1):** lleva las lamas al ángulo pedido. Lee el encoder AS5600, filtra la lectura y mueve el motor a pasos con control proporcional, tope de velocidad y rampa.
- **Lazo externo (núcleo 0):** mide el ruido con el micrófono INMP441 en bloques de 125 ms con ponderación A, calcula el nivel equivalente cada 10 s y la impulsividad K_I (ISO/PAS 1996-3), y un controlador difuso tipo Mamdani decide la atenuación y el ángulo.
- **Comunicaciones:** publica las mediciones y recibe órdenes por MQTT con TLS (HiveMQ Cloud), para el dashboard de Node-RED.

## Hardware

| Componente | Conexión |
|---|---|
| ESP32-S3-DevKitC-1 (N16R8) | alimentado por USB-C |
| Micrófono INMP441 (I2S) | SCK GPIO 4, WS GPIO 5, SD GPIO 6, L/R a tierra |
| Encoder AS5600 (I2C) | SDA GPIO 8, SCL GPIO 9 |
| Driver DRV8825 | STEP GPIO 12, DIR GPIO 14, ENABLE GPIO 15, micropaso 1/32 |
| Motor NEMA 17 | salidas A1, A2, B1 y B2 del driver |
| Fuente | 12 V, 5 A al driver (VMOT, con 100 µF) |

## Cómo compilarlo

1. Arduino IDE con el soporte de placas **esp32 de Espressif, versión 3.x** (usa `driver/i2s_std.h`).
2. Placa: ESP32S3 Dev Module.
3. Librerías: **PubSubClient** y **AccelStepper**.
4. En `persiana_acustica.ino`, poner los datos propios en estas líneas:

```cpp
const char* ssid = "TU_RED_WIFI";
const char* password = "TU_CONTRASENA_WIFI";
const char* mqtt_server = "TU_CLUSTER.s1.eu.hivemq.cloud";
const char* mqtt_user = "TU_USUARIO_MQTT";
const char* mqtt_pass = "TU_CONTRASENA_MQTT";
```

El monitor serie trabaja a 115200 baudios.

## Simulación del lazo interno

La carpeta `simulacion` tiene `simulacion_lazo_interno.m`, la simulación en MATLAB de la Figura 3.26 del escrito. Simula el lazo interno con los parámetros del firmware (ganancia proporcional, tope de velocidad, rampa de aceleración, filtro del encoder y banda muerta) para saltos de 10°, 30°, 60° y 90°, y da los tiempos de diseño de la Tabla 3.7. Requiere MATLAB R2018b o posterior.
