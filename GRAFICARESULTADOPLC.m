
%% EXPORTACION DE RESULTADOS SMC - PLC SCHNEIDER

% Recuperar los datos de To Workspace
if exist('out', 'var') && isa(out, 'Simulink.SimulationOutput')
    ts = get(out, 'REGISTER_SMC');
else
    ts = registro_SMC;
end

% Extraer tiempo y senales
t = double(ts.Time(:));
X = squeeze(ts.Data);

% Comprobar orientacion
if size(X,1) ~= numel(t)
    X = X.';
end

assert(size(X,2) == 5, ...
    'El Mux de registro debe tener 5 senales.');

h1 = X(:,1);
h2 = X(:,2);
vp = X(:,3);
vp_ref = X(:,4);
sample_seq = X(:,5);

% Referencia de altura correspondiente a Vp_ref
K1  = 0.212657414;
c1  = 0.508482427;
c2  = 0.508482427;
c12 = 0.508482427;

href = (K1*c12.*vp_ref./(c1*c2)).^2;

% Error del tanque 2
error_h2 = h2 - href;

% Construir tabla
T = table(t, h1, h2, href, vp, vp_ref, ...
          error_h2, sample_seq, ...
    'VariableNames', {'tiempo_sim_s', 'h1_cm', ...
    'h2_cm', 'href_cm', 'vp_V', 'vp_ref_V', ...
    'error_cm', 'sample_seq'});

% Exportar datos
writetable(T, 'resultados_SMC_PLC.csv');

% Conservar datos originales de MATLAB
save('resultados_SMC_PLC.mat', 'ts', 'T');

%% GRAFICA 1: NIVELES Y REFERENCIA

figure('Name','Niveles de los tanques');

plot(t,h1,'LineWidth',1.4);
hold on;
plot(t,h2,'LineWidth',1.4);
plot(t,href,'--','LineWidth',1.5);

grid on;
xlabel('Tiempo simulado (s)');
ylabel('Altura (cm)');
legend('h_1','h_2','Referencia h_2', ...
       'Location','best');
title('Control SMC ejecutado en PLC Schneider M340');

exportgraphics(gcf,'niveles_SMC_PLC.png',...
               'Resolution',300);

%% GRAFICA 2: VOLTAJE DEL PLC

figure('Name','Voltaje de control');

plot(t,vp,'LineWidth',1.3);
hold on;
yline(12,'--');
yline(0,'--');

grid on;
xlabel('Tiempo simulado (s)');
ylabel('Voltaje (V)');
title('Accion de control del PLC - SMC');

exportgraphics(gcf,'voltaje_SMC_PLC.png',...
               'Resolution',300);

disp('Archivos exportados correctamente');
