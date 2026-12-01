% SO100_DEMO  Anima el SO-ARM100 con senales humanas SIMULADAS.
%
% Pone en la misma carpeta so100_fk.m y ejecuta este archivo.
% No necesita el Robotics Toolbox ni archivos STL.
%
% Mapeo (humano -> robot):
%   codo humano (0 = extendido)  -> elbow_flex = -pi + codo
%   flexion de muneca            -> wrist_flex   (signo por confirmar)
%   rotacion del antebrazo       -> wrist_roll
%   cierre de los dedos (0 a 1)  -> gripper      (que extremo es "abierto" por confirmar)
%   shoulder_pan y shoulder_lift quedan fijos (aun no hay sensor para el hombro)

clear; clc; close all;
deg = pi/180;

% Limites del URDF [min max] en radianes, en el orden de q
lim = [-2 2; 0 3.5; -3.14158 0; -2.5 1.2; -3.14158 3.14158; -0.2 2.0];

%% Senales humanas simuladas
fs = 50;
t  = (0:1/fs:20)';
codo   = 65*(1 - cos(2*pi*0.15*t));   % grados: 0 (extendido) a 130 (flexionado)
muneca = 40*sin(2*pi*0.4*t);          % grados
roll   = 60*sin(2*pi*0.1*t);          % grados
dedos  = 0.5*(1 - cos(2*pi*0.3*t));   % 0 abierto, 1 cerrado

%% Figura
figure('Name', 'SO-ARM100 (URDF)', 'Color', 'w');
ax = axes; hold(ax, 'on'); grid(ax, 'on');
axis(ax, [-0.3 0.3  -0.45 0.15  0 0.55]);
daspect(ax, [1 1 1]);
xlabel(ax, 'X [m]'); ylabel(ax, 'Y [m]'); zlabel(ax, 'Z [m]');
view(ax, 60, 20);
h = plot3(ax, 0, 0, 0, '-o', 'LineWidth', 5, 'Color', [0.85 0.4 0.1], ...
          'MarkerSize', 8, 'MarkerFaceColor', 'k');

%% Bucle
for k = 1:numel(t)
    q = zeros(1, 6);
    q(1) = 0;                         % shoulder_pan: centrado
    q(2) = 90*deg;                    % shoulder_lift: brazo superior vertical
    q(3) = -pi + codo(k)*deg;         % elbow_flex: -pi extendido, 0 plegado
    q(4) = muneca(k)*deg;             % wrist_flex
    q(5) = roll(k)*deg;               % wrist_roll
    q(6) = -0.2 + dedos(k)*2.2;       % gripper

    q = min(max(q, lim(:,1)'), lim(:,2)');   % respetar limites del URDF

    P = so100_fk(q);
    set(h, 'XData', P(1,:), 'YData', P(2,:), 'ZData', P(3,:));
    title(ax, sprintf('t = %.2f s | codo = %.0f deg', t(k), codo(k)));
    drawnow;
    pause(0.02);
end
