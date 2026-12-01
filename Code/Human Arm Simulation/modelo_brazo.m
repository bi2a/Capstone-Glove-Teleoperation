function [arm, dedos, offset_z] = modelo_brazo()
% MODELO_BRAZO  Crea el modelo cinematico del brazo con Robotics Toolbox.
%
%   arm      : SerialLink de 4 joints:
%                1 = hombro  (flexion/extension)
%                2 = codo    (flexion)
%                3 = rotacion del antebrazo (pronacion/supinacion)
%                4 = muneca  (flexion/extension)
%   dedos    : cell array {1x3}, cada dedo es un SerialLink de 2 joints.
%   offset_z : posicion lateral de cada dedo respecto a la palma [m].
%
% Todas las longitudes estan en metros y son PROVISIONALES.
%
% Convencion de signos:
%   Todos los angulos en 0 -> brazo estirado colgando, palma hacia adelante.
%   Hombro, codo, muneca y dedos: positivo = flexion hacia adelante.
%   Rotacion del antebrazo: 0 = palma arriba cuando el antebrazo esta
%   horizontal (codo en 90 grados); 180 = palma abajo.

deg = pi/180;

%% ---------- Parametros editables ----------
altura_hombro = 0.80;   % altura del hombro respecto al piso
L_brazo       = 0.30;   % hombro -> codo
L_antebrazo   = 0.25;   % codo -> muneca
L_mano        = 0.10;   % muneca -> base de los dedos (palma)
L_falange1    = 0.045;  % dedo, primera falange
L_falange2    = 0.030;  % dedo, segunda falange
sep_dedos     = 0.025;  % separacion entre dedos

%% ---------- Brazo: hombro + codo + rotacion antebrazo + muneca ----------
% Link([theta d a alpha]) en convencion DH estandar (theta = variable).
% La rotacion del antebrazo (joint 3) tiene su eje a lo largo del antebrazo,
% por eso la longitud del antebrazo se pone como "d" de ese eslabon y no
% como "a" del codo. Los offsets (+-90) alinean los ejes con esa idea.
A(1) = Link([0 0 L_brazo      0      ], 'standard');   % hombro
A(2) = Link([0 0 0           -90*deg ], 'standard');   % codo
A(3) = Link([0 L_antebrazo 0  90*deg ], 'standard');   % rotacion antebrazo
A(4) = Link([0 0 L_mano       0      ], 'standard');   % muñeca

A(2).offset = -90*deg;
A(4).offset =  90*deg;

% Limites aproximados de un brazo humano
A(1).qlim = [-60  180]*deg;   % hombro
A(2).qlim = [  0  145]*deg;   % codo
A(3).qlim = [  0  180]*deg;   % rotacion antebrazo: supinacion -> pronacion
A(4).qlim = [-70   80]*deg;   % muneca

arm = SerialLink(A, 'name', 'brazo');

% Base en el hombro, a altura_hombro, con q = 0 el brazo cuelga hacia abajo.
R_base   = [0 1 0; 0 0 -1; -1 0 0];
arm.base = [R_base, [0; 0; altura_hombro]; 0 0 0 1];   % matriz homogenea 4x4

%% ---------- Dedos: 3 dedos x 2 joints ----------
dedos = cell(1, 3);
for i = 1:3
    F(1) = Link([0 0 L_falange1 0], 'standard');
    F(2) = Link([0 0 L_falange2 0], 'standard');

    F(1).qlim = [0  90]*deg;
    F(2).qlim = [0 100]*deg;

    dedos{i} = SerialLink(F, 'name', sprintf('dedo%d', i));
end

offset_z = [-1 0 1] * sep_dedos;
end
