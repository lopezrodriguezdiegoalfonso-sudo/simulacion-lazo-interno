# Simulación del lazo interno de la persiana acústica

Simulación en MATLAB del lazo interno de posicionamiento de las lamas, la del Anexo M del proyecto curricular. Reproduce la Figura 3.26 y los tiempos de diseño de la Tabla 3.7.

## Qué simula

El mismo lazo que corre en el ESP32-S3:

- control proporcional sobre la lectura filtrada del encoder AS5600 (Kp = 20 pasos/s por grado, filtro con β = 0.2);
- el motor a pasos como integrador: recibe velocidad y entrega ángulo (NEMA 17 con micropaso 1/32, 0.05625° por paso);
- tope de velocidad de 1200 pasos/s y rampa de aceleración de 3000 pasos/s²;
- banda muerta de 1°: el motor se detiene cuando el error entra en ella.

## Cómo usarlo

Abrir `simulacion_lazo_interno.m` en MATLAB (R2018b o posterior) y correrlo. El script:

1. imprime la constante de tiempo del modelo, τ = 1/(Kp·k) = 0.889 s;
2. simula saltos de 10°, 30°, 60° y 90° y da 2.07, 3.11, 3.81 y 4.27 s;
3. imprime la comprobación a mano de los saltos de 10° y 90°;
4. compara con lo medido en el prototipo, incluido el caso con el tope real del generador de pasos (882 pasos/s);
5. dibuja la respuesta (como la Figura 3.26) y el salto de 90° contra los tiempos medidos.

El firmware del sistema completo está en https://github.com/lopezrodriguezdiegoalfonso-sudo/persiana-acustica
