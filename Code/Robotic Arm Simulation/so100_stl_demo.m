% SO100_STL_DEMO  Anima el SO-ARM100 mostrando las piezas 3D (archivos STL).
%
% Preparacion:
%   1. Pon en una misma carpeta: so100_fk.m, este archivo, y una subcarpeta
%      llamada "assets" con los 13 archivos .stl del repositorio.
%   2. Ejecuta este archivo.
%
% Requiere MATLAB R2018b o mas nuevo (por la funcion stlread).
% No necesita el Robotics Toolbox.

clear; clc; close all;
deg = pi/180;

carpeta = fullfile(fileparts(mfilename('fullpath')), 'assets');

% Piezas de cada eslabon, en el orden de so100_fk:
% base, shoulder, upper_arm, lower_arm, wrist, gripper, jaw
% La primera es la pieza impresa y la segunda (si existe) es el motor.
archivos = { {'Base.stl',              'Base_Motor.stl'}; ...
             {'Rotation_Pitch.stl',    'Rotation_Pitch_Motor.stl'}; ...
             {'Upper_Arm.stl',         'Upper_Arm_Motor.stl'}; ...
             {'Lower_Arm.stl',         'Lower_Arm_Motor.stl'}; ...
             {'Wrist_Pitch_Roll.stl',  'Wrist_Pitch_Roll_Motor.stl'}; ...
             {'Fixed_Jaw.stl',         'Fixed_Jaw_Motor.stl'}; ...
             {'Moving_Jaw.stl'} };

color_pieza = [0.55 0.85 0.15];   % piezas impresas
color_motor = [0.12 0.12 0.12];   % servos

% Limites del URDF [min max] en radianes, en el orden de q
lim = [-2 2; 0 3.5; -3.14158 0; -2.5 1.2; -3.14158 3.14158; -0.2 2.0];

%% Figura y piezas
figure('Name', 'SO-ARM100 con piezas 3D', 'Color', 'w');
ax = axes; hold(ax, 'on');
axis(ax, [-0.3 0.3  -0.45 0.2  -0.05 0.55]);
daspect(ax, [1 1 1]); grid(ax, 'on');
xlabel(ax, 'X [m]'); ylabel(ax, 'Y [m]'); zlabel(ax, 'Z [m]');
view(ax, 60, 20);

hT = gobjects(1, 7);                    % un "grupo movil" por eslabon
for i = 1:7
    hT(i) = hgtransform('Parent', ax);
    for j = 1:numel(archivos{i})
        f = fullfile(carpeta, archivos{i}{j});
        if ~isfile(f)
            error('No encuentro %s. Copia la carpeta "assets" junto a este script.', f);
        end
        tr = stlread(f);
        V  = tr.Points;
        F  = tr.ConnectivityList;
        if max(abs(V(:))) > 5          % si el STL esta en mm, pasar a metros
            V = V * 0.001;
        end
        if j == 1, col = color_pieza; else, col = color_motor; end
        patch('Parent', hT(i), 'Faces', F, 'Vertices', V, ...
              'FaceColor', col, 'EdgeColor', 'none');
    end
end
camlight('headlight'); lighting gouraud; material dull;

%% Senales humanas simuladas
fs = 50;
t  = (0:1/fs:20)';
codo   = 65*(1 - cos(2*pi*0.15*t));   % grados: 0 (extendido) a 130
muneca = 40*sin(2*pi*0.4*t);
roll   = 60*sin(2*pi*0.1*t);
dedos  = 0.5*(1 - cos(2*pi*0.3*t));   % 0 abierto, 1 cerrado

%% Bucle
for k = 1:numel(t)
    q = zeros(1, 6);
    q(1) = 0;                          % shoulder_pan
    q(2) = 90*deg;                     % shoulder_lift
    q(3) = -pi + codo(k)*deg;          % elbow_flex
    q(4) = muneca(k)*deg;              % wrist_flex
    q(5) = roll(k)*deg;                % wrist_roll
    q(6) = -0.2 + dedos(k)*2.2;        % gripper
    q = min(max(q, lim(:,1)'), lim(:,2)');

    [~, ~, Ts] = so100_fk(q);
    for i = 1:7
        set(hT(i), 'Matrix', Ts(:,:,i));
    end
    title(ax, sprintf('t = %.2f s | codo = %.0f deg', t(k), codo(k)));
    drawnow;
    pause(0.02);
end
