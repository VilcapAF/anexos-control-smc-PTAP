
%% PARAMETROS DEL SISTEMA DE TANQUES EN SERIE

% Dimensiones fisicas
H = 30;                   % Altura maxima (cm)
D = 4.445;                % Diametro interno (cm)

% Areas transversales
A1 = pi*D^2/4;            % Tanque 1 (cm^2)
A2 = pi*D^2/4;            % Tanque 2 (cm^2)

% Orificios de descarga
d1 = 0.47625;             % Diametro orificio 1 (cm)
d2 = 0.47625;             % Diametro orificio 2 (cm)

a1 = pi*d1^2/4;           % Area de descarga 1 (cm^2)
a2 = pi*d2^2/4;           % Area de descarga 2 (cm^2)

% Parametros del sistema
g = 981;                  % Gravedad (cm/s^2)
k = 3.3;                  % Constante bomba (cm^3/s/V)

% Limites de operacion
Vmin = 0;                 % Voltaje minimo (V)
Vmax = 12;                % Voltaje maximo (V)

% Condiciones iniciales
h10 = 0;                  % Nivel inicial tanque 1 (cm)
h20 = 0;                  % Nivel inicial tanque 2 (cm)

% Funcion descriptiva
j1 =   ((a1)^2)*g/(A1*12*k);              % sub1
j2 =   ((a2)^2)*g/(A2*12*k);              % sub2
r  =   ((a1)^2)*g/(A1*A2*12);              % const
w =  (-(j1+j2)+sqrt((j1+j2)^2+4*j1*j2))/2;
Am = 48*r/(pi*sqrt((w^2+(j1)^2)*((w^2+(j2)^2))));

% Comparacion sin perturbaciones
Vp_nom = 5.45625;

% Coeficientes normalizados de la planta
K1  = k/A1;
c1  = a1*sqrt(2*g)/A1;
c2  = a2*sqrt(2*g)/A2;
c12 = a1*sqrt(2*g)/A2;

% Referencia
Vp_nom = 5.45625;
h2_ref = (K1*c12*Vp_nom/(c1*c2))^2;
h1_ref = (c2/c1)^2*h2_ref;

k_bs = 0.02;  % Ganancia inicial del controlador (1/s)

% Parametros del SMC con integral
lambda_I = 0.1;
Ksw_I = 0.05;
phi_I = 0.02;
h_eps = 1e-6;

% Condiciones iniciales
h10 = 1;
h20 = 1;
z0_I = 0;

% Limites de la bomba
Vmin = 0;
Vmax = 12;

