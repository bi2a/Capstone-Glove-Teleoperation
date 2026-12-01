% SO100_EN_VIVO  Anima el SO-ARM100 con datos que llegan del ESP32 por USB.
%
% El ESP32 debe enviar una linea por muestra con 4 valores separados por coma:
%     codo(grados), rotacion_antebrazo(grados), muneca(grados), dedos(0 a 1)
%
% Antes de correr:
%   - Cierra el Monitor Serie del Arduino.
%   - Pon en la misma carpeta so100_fk.m y este archivo.
%   - Si ademas hay una subcarpeta "assets" con los STL, se dibujan las
%     piezas 3D; si no existe, se dibuja un esqueleto.
%
% Para terminar: cierra la ventana de la figura.

clear; clc; close all;
delete(serialportfind);                 % libera puertos que hayan quedado abiertos
deg = pi/180;

puerto = "COM3";                        % <-- cambia si tu puerto es otro

%% Piezas 3D (opcional)
carpeta  = fullfile(fileparts(mfilename('fullpath')), 'assets');
usar_stl = isfolder(carpeta);

archivos = { {'Base.stl',              'Base_Motor.stl'}; ...
             {'Rotation_Pitch.stl',    'Rotation_Pitch_Motor.stl'}; ...
             {'Upper_Arm.stl',         'Upper_Arm_Motor.stl'}; ...
             {'Lower_Arm.stl',         'Lower_Arm_Motor.stl'}; ...
             {'Wrist_Pitch_Roll.stl',  'Wrist_Pitch_Roll_Motor.stl'}; ...
             {'Fixed_Jaw.stl',         'Fixed_Jaw_Motor.stl'}; ...
             {'Moving_Jaw.stl'} };
color_pieza = [0.55 0.85 0.15];
color_motor = [0.12 0.12 0.12];

% Limites del URDF [min max] en radianes, en el orden de q
lim = [-2 2; 0 3.5; -3.14158 0; -2.5 1.2; -3.14158 3.14158; -0.2 2.0];

%% Figura
fig = figure('Name', 'SO-ARM100 en vivo', 'Color', 'w');
ax = axes; hold(ax, 'on');
axis(ax, [-0.3 0.3  -0.45 0.2  -0.05 0.55]);
daspect(ax, [1 1 1]); grid(ax, 'on');
xlabel(ax, 'X [m]'); ylabel(ax, 'Y [m]'); zlabel(ax, 'Z [m]');
view(ax, 60, 20);

if usar_stl
    hT = gobjects(1, 7);
    for i = 1:7
        hT(i) = hgtransform('Parent', ax);
        for j = 1:numel(archivos{i})
            f = fullfile(carpeta, archivos{i}{j});
            if ~isfile(f)
                error('No encuentro %s dentro de la carpeta assets.', f);
            end
            tr = stlread(f);
            V  = tr.Points;
            F  = tr.ConnectivityList;
            if max(abs(V(:))) > 5, V = V * 0.001; end   % mm -> m
            if j == 1, col = color_pieza; else, col = color_motor; end
            patch('Parent', hT(i), 'Faces', F, 'Vertices', V, ...
                  'FaceColor', col, 'EdgeColor', 'none');
        end
    end
    camlight('headlight'); lighting gouraud; material dull;
else
    h = plot3(ax, 0, 0, 0, '-o', 'LineWidth', 5, 'Color', [0.85 0.4 0.1], ...
              'MarkerSize', 8, 'MarkerFaceColor', 'k');
end

%% Conexion con el ESP32
s = serialport(puerto, 115200, "Timeout", 2);
configureTerminator(s, "LF");
pause(2);                               % el ESP32 se reinicia al abrir el puerto
flush(s);
limpiar = onCleanup(@() delete(serialportfind));   % cierra el puerto al terminar

vals = [0 0 0 0];                       % [codo roll muneca dedos], ultimo valor valido
disp('Conectado. Mueve los datos en el ESP32. Cierra la figura para terminar.');

%% Bucle en vivo
while ishandle(fig)
    % Leer TODO lo que haya llegado y quedarse con la ultima linea valida,
    % para que el dibujo no se atrase respecto a los datos.
    while s.NumBytesAvailable > 0
        linea = readline(s);
        v = str2double(split(strtrim(linea), ","));
        if numel(v) == 4 && ~any(isnan(v))
            vals = v(:)';
        end
    end

    codo = vals(1); roll = vals(2); muneca = vals(3); dedos = vals(4);

    q = zeros(1, 6);
    q(1) = 0;                           % shoulder_pan
    q(2) = 90*deg;                      % shoulder_lift
    q(3) = -pi + codo*deg;              % elbow_flex
    q(4) = muneca*deg;                  % wrist_flex
    q(5) = roll*deg;                    % wrist_roll
    q(6) = -0.2 + dedos*2.2;            % gripper
    q = min(max(q, lim(:,1)'), lim(:,2)');

    [P, ~, Ts] = so100_fk(q);
    if usar_stl
        for i = 1:7
            set(hT(i), 'Matrix', Ts(:,:,i));
        end
    else
        set(h, 'XData', P(1,:), 'YData', P(2,:), 'ZData', P(3,:));
    end
    title(ax, sprintf('codo = %.0f | rot = %.0f | muneca = %.0f | dedos = %.2f', ...
          codo, roll, muneca, dedos));
    drawnow limitrate;
    pause(0.005);
end
