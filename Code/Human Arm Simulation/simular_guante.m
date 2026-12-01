function [t, datos] = simular_guante()
% SIMULAR_GUANTE  Genera senales falsas que imitan el guante.
%
%   t     : vector de tiempo (N x 1), 50 Hz, 20 segundos
%   datos : struct con
%             .codo    (N x 1)  angulo de codo [rad]
%             .roll    (N x 1)  rotacion del antebrazo [rad] (0 = palma arriba, pi = palma abajo)
%             .muneca  (N x 1)  angulo de muneca [rad]
%             .dedos   (N x 6)  [d1j1 d1j2 d2j1 d2j2 d3j1 d3j2] [rad]

deg = pi/180;
fs  = 50;                      % frecuencia de muestreo [Hz]
t   = (0:1/fs:20)';
N   = numel(t);

ruido_deg = 0.5;               % desviacion estandar del ruido [grados]

% Codo: 0 a 130 grados
codo   = 65*(1 - cos(2*pi*0.15*t));
% Rotacion del antebrazo: 0 a 180 grados (palma arriba -> palma abajo)
roll   = 90*(1 - cos(2*pi*0.1*t));
% Muneca: oscila +-40 grados
muneca = 40*sin(2*pi*0.4*t);

% Dedos: cada dedo cierra y abre, con un pequeno desfase entre ellos
dedos = zeros(N, 6);
for i = 1:3
    f = 0.5*(1 - cos(2*pi*0.3*t - (i-1)*0.4));   % 0 (abierto) a 1 (cerrado)
    dedos(:, 2*i-1) = 80*f;
    dedos(:, 2*i)   = 90*f;
end

% Agregar ruido de sensor
codo   = codo   + ruido_deg*randn(N,1);
roll   = roll   + ruido_deg*randn(N,1);
muneca = muneca + ruido_deg*randn(N,1);
dedos  = dedos  + ruido_deg*randn(N,6);

% Respetar limites fisicos y pasar a radianes
datos.codo   = min(max(codo,   0),  145) * deg;
datos.roll   = min(max(roll,   0),  180) * deg;
datos.muneca = min(max(muneca, -70), 80) * deg;
datos.dedos  = min(max(dedos,  0),  100) * deg;
end
