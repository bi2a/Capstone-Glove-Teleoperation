function [P, T, Ts] = so100_fk(q)
% SO100_FK  Cinematica directa del SO-ARM100, tomada del archivo so100.urdf.
%
%   q : vector 1x6 en radianes, en este orden:
%       [shoulder_pan shoulder_lift elbow_flex wrist_flex wrist_roll gripper]
%   P : matriz 3x7 con la posicion [x;y;z] (en metros) del origen de cada
%       marco: base, shoulder, upper_arm, lower_arm, wrist, gripper, jaw
%   T : matriz 4x4, pose del ultimo marco (jaw) respecto a la base
%   Ts: arreglo 4x4x7 con la pose de cada marco (1 = base, ... , 7 = jaw);
%       sirve para mover las piezas 3D (STL) de cada eslabon
%
% No necesita ningun toolbox. Solo dibuja el "esqueleto" (no las piezas 3D).

% Una fila por articulacion, copiada de los <joint> del URDF:
%    x       y        z      roll     pitch    yaw    eje_x eje_y eje_z
J = [ 0      -0.0452   0.0165  1.57079  0        0      0 1 0;    % shoulder_pan
      0       0.1025   0.0306 -1.8      0        0      1 0 0;    % shoulder_lift
      0       0.11257  0.028   1.57079  0        0      1 0 0;    % elbow_flex
      0       0.0052   0.1349 -1        0        0      1 0 0;    % wrist_flex
      0      -0.0601   0       0        1.57079  0      0 1 0;    % wrist_roll
     -0.0202 -0.0244   0       0        3.14158  0      0 0 1 ];  % gripper

T = eye(4);
P = zeros(3, 7);
Ts = zeros(4, 4, 7);
Ts(:,:,1) = eye(4);
for i = 1:6
    A = eye(4);                                   % posicion fija de la junta
    A(1:3,1:3) = rpy2R(J(i,4), J(i,5), J(i,6));
    A(1:3,4)   = J(i,1:3)';
    B = eye(4);                                   % giro q(i) alrededor de su eje
    B(1:3,1:3) = axang(J(i,7:9), q(i));
    T = T * A * B;
    P(:, i+1) = T(1:3, 4);
    Ts(:,:,i+1) = T;
end
end

function R = rpy2R(r, p, y)
    % Convencion URDF: R = Rz(yaw) * Ry(pitch) * Rx(roll)
    Rx = [1 0 0; 0 cos(r) -sin(r); 0 sin(r) cos(r)];
    Ry = [cos(p) 0 sin(p); 0 1 0; -sin(p) 0 cos(p)];
    Rz = [cos(y) -sin(y) 0; sin(y) cos(y) 0; 0 0 1];
    R = Rz * Ry * Rx;
end

function R = axang(a, th)
    % Rotacion de th radianes alrededor del eje a (formula de Rodrigues)
    a = a(:) / norm(a);
    K = [0 -a(3) a(2); a(3) 0 -a(1); -a(2) a(1) 0];
    R = eye(3) + sin(th)*K + (1 - cos(th))*(K*K);
end
