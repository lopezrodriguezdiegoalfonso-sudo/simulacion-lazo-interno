%% Simulación del lazo interno de la persiana acústica
% Reproduce los tiempos de diseño de la tabla 3.7 del escrito
% (0° a 10°: 2.07 s; 0° a 90°: 4.27 s) y la figura 3.26.
%
% Modelo, igual que en el firmware:
%   - ley proporcional sobre la lectura filtrada del encoder: u = Kp*e
%   - filtro exponencial del encoder con beta = 0.2
%   - el motor a pasos integra: recibe velocidad y entrega ángulo
%   - tope de velocidad de 1200 pasos/s y rampa de aceleración de 3000 pasos/s^2
%   - el motor se detiene cuando el error entra en la banda muerta de 1°
%
% Requiere MATLAB R2018b o posterior (usa yline y funciones locales en script).

clear; clc; close all;

%% Parámetros (tabla de parámetros del lazo interno)
Kp   = 20;        % ganancia proporcional [pasos/s por grado]
k    = 1.8/32;    % grados por micropaso: NEMA 17 de 1.8° con micropaso 1/32
vmax = 1200;      % tope de velocidad [pasos/s]
acc  = 3000;      % rampa de aceleración [pasos/s^2]
db   = 1.0;       % banda muerta [°]
beta = 0.2;       % filtro exponencial del encoder
T    = 1e-3;      % paso de simulación [s]; con 0.565 ms, el periodo medido
                  % del lazo, los tiempos cambian menos de 0.01 s
tmax = 8;         % tiempo máximo de simulación [s]

saltos = [10 30 60 90];   % saltos de la figura 3.26 [°]

%% Modelo lineal
tau = 1/(Kp*k);   % constante de tiempo del primer orden, ecuación 3.5
fprintf('Modelo lineal\n');
fprintf('  Kp*k = %.3f 1/s,  tau = 1/(Kp*k) = %.3f s\n', Kp*k, tau);
fprintf('  Asentamiento al 2%% de un primer orden ideal: tau*ln(50) = %.2f s\n', tau*log(50));
fprintf('  (el motor no espera al 2%%: se detiene al entrar en la banda muerta)\n\n');

%% Simulación con las no linealidades (figura 3.26)
res = struct('t',{},'e',{},'w',{},'tfin',{});
for i = 1:numel(saltos)
    [t, e, w, tfin] = simula_salto(saltos(i), Kp, k, vmax, acc, db, beta, T, tmax);
    res(i).t = t; res(i).e = e; res(i).w = w; res(i).tfin = tfin;
end

fprintf('Tiempos simulados (tope de %d pasos/s)\n', vmax);
for i = 1:numel(saltos)
    fprintf('  Salto de %2d grados: %.2f s\n', saltos(i), res(i).tfin);
end
fprintf('\n');

%% Cálculo a mano (comprobación de la simulación)
% Salto de 10°: no satura, porque Kp*10 = 200 pasos/s < 1200
t10_mano = tau*log(10/db);

% Salto de 90°: Kp*90 = 1800 pasos/s > 1200, satura mientras el error > 60°
e_sat   = vmax/Kp;                  % error al que deja de saturar [°]
t_rampa = vmax/acc;                 % tiempo de la rampa hasta el tope [s]
d_rampa = 0.5*acc*t_rampa^2*k;      % grados recorridos en la rampa
d_vmax  = (90 - e_sat) - d_rampa;   % grados recorridos a velocidad máxima
t_vmax  = d_vmax/(vmax*k);          % tiempo a velocidad máxima [s]
t_lin   = tau*log(e_sat/db);        % tramo lineal de 60° a 1° [s]
t90_mano = t_rampa + t_vmax + t_lin;

fprintf('Cálculo a mano\n');
fprintf('  0 a 10 grados: tau*ln(10/1) = %.3f s (más unas centésimas de la rampa)\n', t10_mano);
fprintf('  0 a 90 grados:\n');
fprintf('    satura mientras el error > vmax/Kp = %.0f grados\n', e_sat);
fprintf('    rampa:            %.2f s, recorre %.1f grados\n', t_rampa, d_rampa);
fprintf('    velocidad máxima: %.2f s, recorre %.1f grados a %.1f grados/s\n', t_vmax, d_vmax, vmax*k);
fprintf('    tramo lineal:     tau*ln(60/1) = %.2f s\n', t_lin);
fprintf('    total:            %.2f s\n\n', t90_mano);

%% Comparación con lo medido (tabla 3.7)
% En la práctica el generador de pasos llegó a unos 882 pasos/s (pendiente
% medida de unos 50 grados/s), no a 1200
vmax_real = 882;
[~, ~, ~, t90_real] = simula_salto(90, Kp, k, vmax_real, acc, db, beta, T, tmax);
[~, ~, ~, t10_real] = simula_salto(10, Kp, k, vmax_real, acc, db, beta, T, tmax);

i10 = find(saltos == 10); i90 = find(saltos == 90);
fprintf('Diseño contra medido\n');
fprintf('  %-14s %8s %8s %10s %16s\n', 'Salto', 'A mano', 'Diseño', 'Tope 882', 'Medido');
fprintf('  %-14s %8.2f %8.2f %10.2f %16s\n', '0 a 10 grados', t10_mano, res(i10).tfin, t10_real, '2.09 / 2.10');
fprintf('  %-14s %8.2f %8.2f %10.2f %16s\n', '0 a 90 grados', t90_mano, res(i90).tfin, t90_real, '4.77 / 5.25');
fprintf('  (medido: abriendo / cerrando; el resto de la diferencia está en los\n');
fprintf('   últimos 15 grados del cierre, más lentos junto al sello)\n');

%% Figura 1: reproduce la figura 3.26
colores = lines(numel(saltos));
gr = char(176);   % símbolo de grado

figure('Name', 'Lazo interno: respuesta con no linealidades', 'Color', 'w');
subplot(2,1,1); hold on; grid on;
for i = numel(saltos):-1:1
    plot(res(i).t, res(i).e, 'LineWidth', 1.3, 'Color', colores(i,:), ...
        'DisplayName', sprintf('%d%s (%.2f s)', saltos(i), gr, res(i).tfin));
end
yline(e_sat, '--', sprintf('saturación de velocidad (error > %.0f%s)', e_sat, gr), ...
    'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');
yline( db, ':', sprintf('banda muerta %s1%s', char(177), gr), ...
    'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');
yline(-db, ':', 'Color', [0.5 0.5 0.5], 'HandleVisibility', 'off');
ylabel(['error [' gr ']']); xlim([0 6]);
legend('Location', 'east'); title('Error del lazo interno');

subplot(2,1,2); hold on; grid on;
for i = numel(saltos):-1:1
    plot(res(i).t, res(i).w, 'LineWidth', 1.3, 'Color', colores(i,:));
end
yline(vmax*k, '--', sprintf('tope %.1f %s/s', vmax*k, gr), 'Color', [0.5 0.5 0.5]);
xlabel('tiempo [s]'); ylabel(['velocidad [' gr '/s]']); xlim([0 6]);
title('Velocidad ordenada al motor');

%% Figura 2: salto de 90°, diseño contra tope real y tiempos medidos
[t1, e1] = simula_salto(90, Kp, k, vmax,      acc, db, beta, T, tmax);
[t2, e2] = simula_salto(90, Kp, k, vmax_real, acc, db, beta, T, tmax);

figure('Name', 'Salto de 90: diseño contra medido', 'Color', 'w');
hold on; grid on;
plot(t1, 90 - e1, 'LineWidth', 1.5, 'DisplayName', sprintf('diseño, %d pasos/s (%.2f s)', vmax, t1(end)));
plot(t2, 90 - e2, 'LineWidth', 1.5, 'DisplayName', sprintf('tope real, %d pasos/s (%.2f s)', vmax_real, t2(end)));
xline(4.77, '--', 'medido abriendo 4.77 s', 'HandleVisibility', 'off');
xline(5.25, '--', 'medido cerrando 5.25 s', 'HandleVisibility', 'off');
xlabel('tiempo [s]'); ylabel(['ángulo [' gr ']']); xlim([0 6]); ylim([0 95]);
legend('Location', 'southeast'); title(['Salto de 0' gr ' a 90' gr]);

%% Función local: simula un salto de referencia
function [t, e, w, tfin] = simula_salto(ref, Kp, k, vmax, acc, db, beta, T, tmax)
    % ref: salto de referencia [°]
    % t: tiempo [s], e: error filtrado [°], w: velocidad del motor [°/s]
    % tfin: tiempo en que el error entra en la banda muerta [s]
    N = round(tmax/T);
    t = zeros(N,1); e = zeros(N,1); w = zeros(N,1);
    th  = 0;    % ángulo real [°]
    thf = 0;    % ángulo filtrado que lee el control [°]
    v   = 0;    % velocidad del motor [pasos/s]
    tfin = NaN;
    for n = 1:N
        thf = (1 - beta)*thf + beta*th;     % filtro del encoder (ecuación 3.2)
        err = ref - thf;                    % error (ecuación 3.1)
        t(n) = (n-1)*T; e(n) = err; w(n) = v*k;
        if abs(err) <= db                   % banda muerta: el motor se detiene
            tfin = t(n);
            t = t(1:n); e = e(1:n); w = w(1:n);
            w(end) = 0;
            return
        end
        u  = max(-vmax, min(vmax, Kp*err));     % ley P con tope de velocidad
        dv = max(-acc*T, min(acc*T, u - v));    % rampa de aceleración
        v  = v + dv;
        th = th + v*k*T;                        % el motor integra la velocidad
    end
    warning('El salto de %g grados no llegó a la banda muerta en %g s', ref, tmax);
end
