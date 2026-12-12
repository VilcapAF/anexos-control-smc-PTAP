%% EXPORTAR SMC-PLC: planta y diagnostico del controlador
% Modelo: SMC_PLC / Control Expert M340 / MATLAB R2025b
%
% Requisitos:
%  - To Workspace 'REGISTER_SMC' (o 'registro_SMC') con Mux de 5 señales:
%      [h1_cm, h2_cm, vp_aplicado_V, vp_ref_V, sample_seq_tx]
%  - To Workspace 'registro_PLC' con Mux de 13 señales:
%      [DBG_E, DBG_S, DBG_Z, DBG_HREF, DBG_NU, DBG_VP,
%       DBG_SIGN, DBG_SAMPLE_SEQ, DBG_LAST_SEQ, DBG_NO_DATA,
%       DBG_ENABLE, DBG_NEW_SAMPLE, DBG_RESET]
%  - Ambos bloques con Save format = Timeseries.
%  - Ejecutar DESPUES de completar la simulacion.
%
% Si la opcion Single simulation output esta activa, las dos series
% se encuentran normalmente en el objeto 'out'.

% El nombre del bloque To Workspace depende del que uses en Simulink.
% En este proyecto la captura muestra REGISTER_SMC y registro_PLC.
% Se admiten tambien otros nombres usados en las pruebas anteriores.
nombresPlanta = {'REGISTER_SMC','registro_SMC','REGISTRER_SMC', ...
                 'REGISTRO_SMC','REGISTR0_SMC'};
nombresPLC = {'registro_PLC','REGISTRO_PLC'};

tsPlanta = [];
tsPLC = [];
if exist('out','var') && isa(out,'Simulink.SimulationOutput')
    nombresOut = who(out);
    for k = 1:numel(nombresPlanta)
        if ismember(nombresPlanta{k},nombresOut)
            tsPlanta = get(out,nombresPlanta{k});
            break
        end
    end
    for k = 1:numel(nombresPLC)
        if ismember(nombresPLC{k},nombresOut)
            tsPLC = get(out,nombresPLC{k});
            break
        end
    end
end
if isempty(tsPlanta)
    for k = 1:numel(nombresPlanta)
        if exist(nombresPlanta{k},'var') == 1
            tsPlanta = eval(nombresPlanta{k});
            break
        end
    end
end
if isempty(tsPLC)
    for k = 1:numel(nombresPLC)
        if exist(nombresPLC{k},'var') == 1
            tsPLC = eval(nombresPLC{k});
            break
        end
    end
end
assert(~isempty(tsPlanta), ...
    'Falta la serie de planta: revisa el To Workspace REGISTER_SMC.');
assert(~isempty(tsPLC), ...
    'Falta registro_PLC: revisa el segundo To Workspace.');

assert(isa(tsPlanta,'timeseries') && isa(tsPLC,'timeseries'), ...
    'Los dos bloques To Workspace deben guardar formato Timeseries.');

[t, planta] = extraerSerie(tsPlanta,5,'registro_SMC');
[tPLC, diagnostico] = extraerSerie(tsPLC,13,'registro_PLC');

% Resuelve instantes repetidos conservando la ultima muestra registrada.
[tPLC,idx] = unique(tPLC,'last');
diagnostico = diagnostico(idx,:);

% Alineacion en el tiempo simulado: retencion de la ultima muestra PLC.
% NO equivale a sincronizacion real de los relojes PLC/Simulink.
if numel(tPLC)==1
    diagAlineado = repmat(diagnostico, numel(t),1);
else
    diagAlineado = interp1(tPLC,diagnostico,t,'previous',NaN);
end

nombresColumnas = { ...
    'tiempo_sim_s', 'h1_cm', 'h2_cm', 'vp_aplicado_V', ...
    'vp_ref_V', 'sample_seq_tx', ...
    'e_plc_cm', 's_plc', 'z_plc', 'href_plc_cm', ...
    'nu_plc_cm_s', 'vp_plc_V', 'sign_plc', ...
    'sample_seq_plc', 'last_seq_plc', 'no_data_scans', ...
    'enable_plc', 'new_sample_plc', 'reset_plc'};

T = array2table([t,planta,diagAlineado], ...
    'VariableNames',nombresColumnas);

% Columnas derivadas para la auditoria. Las diferencias pueden incluir
% desfase de muestreo y latencia de las lecturas Modbus.
T.error_modelo_cm = T.h2_cm - T.href_plc_cm;
T.diferencia_error_cm = T.e_plc_cm - T.error_modelo_cm;
T.diferencia_vp_V = T.vp_plc_V - T.vp_aplicado_V;

% Carpeta de evidencia dentro del directorio actual de MATLAB.
carpeta = fullfile(pwd,'evidencia_SMC_PLC');
if ~isfolder(carpeta), mkdir(carpeta); end

writetable(T,fullfile(carpeta,'registro_completo_SMC_PLC.csv'));
save(fullfile(carpeta,'registro_completo_SMC_PLC.mat'), ...
     'T','tsPlanta','tsPLC');

%% Figura 1: niveles y referencia PLC
f=figure('Name','01 Niveles SMC PLC');
plot(t,T.h1_cm,'LineWidth',1.2); hold on;
plot(t,T.h2_cm,'LineWidth',1.2);
plot(t,T.href_plc_cm,'--','LineWidth',1.3);
grid on; xlabel('Tiempo simulado (s)'); ylabel('Altura (cm)');
legend('h_1','h_2','h_{2,ref} PLC','Location','best');
title('Respuesta de los tanques - SMC ejecutado en M340');
exportgraphics(f,fullfile(carpeta,'01_niveles.png'),'Resolution',300);

%% Figura 2: actuacion PLC versus voltaje aplicado a planta
f=figure('Name','02 Voltaje SMC PLC');
plot(t,T.vp_aplicado_V,'LineWidth',1.1); hold on;
plot(t,T.vp_plc_V,'--','LineWidth',0.9);
yline(0,':'); yline(12,':');
grid on; xlabel('Tiempo simulado (s)'); ylabel('Voltaje (V)');
legend('Aplicado a planta','Diagnostico PLC','Location','best');
title('Accion de control SMC - PLC');
exportgraphics(f,fullfile(carpeta,'02_voltaje.png'),'Resolution',300);

%% Figura 3: error y superficie deslizante (escalas separadas)
f=figure('Name','03 Error y superficie');
tiledlayout(2,1);
nexttile; plot(t,T.e_plc_cm,'LineWidth',1.1); yline(0,':');
grid on; ylabel('e (cm)'); title('Error calculado en el PLC');
nexttile; plot(t,T.s_plc,'LineWidth',1.1); yline(0,':');
grid on; ylabel('s'); xlabel('Tiempo simulado (s)');
title('Superficie deslizante');
exportgraphics(f,fullfile(carpeta,'03_error_superficie.png'),'Resolution',300);

%% Figura 4: integrador y signo de la superficie
f=figure('Name','04 Integral y signo');
tiledlayout(2,1);
nexttile; plot(t,T.z_plc,'LineWidth',1.1);
grid on; ylabel('z'); title('Estado integral del SMC');
nexttile; stairs(t,T.sign_plc,'LineWidth',1.0);
grid on; ylim([-1.2 1.2]); yticks([-1 0 1]);
ylabel('sign(s)'); xlabel('Tiempo simulado (s)');
title('Conmutacion de la funcion signo');
exportgraphics(f,fullfile(carpeta,'04_integrador_signo.png'),'Resolution',300);

%% Figura 5: supervision de comunicacion y habilitacion
f=figure('Name','05 Comunicacion PLC');
tiledlayout(3,1);
nexttile; stairs(t,T.enable_plc,'LineWidth',1.0); hold on;
stairs(t,T.reset_plc,':','LineWidth',1.0);
grid on; ylim([-0.1 1.1]); ylabel('Estado');
legend('ENABLE','RESET','Location','best');
nexttile; stairs(t,T.no_data_scans,'LineWidth',1.0); hold on;
yline(5,'--'); grid on; ylabel('Ciclos sin datos');
nexttile; stairs(t,T.sample_seq_plc,'LineWidth',1.0); hold on;
stairs(t,T.last_seq_plc,'--','LineWidth',1.0);
grid on; ylabel('Secuencia'); xlabel('Tiempo simulado (s)');
legend('Recibida','Reconocida','Location','best');
exportgraphics(f,fullfile(carpeta,'05_comunicacion.png'),'Resolution',300);

%% Indicadores de seguimiento (tiempo SIMULADO)
validos = isfinite(T.h2_cm) & isfinite(T.href_plc_cm);
if nnz(validos)>1
    tv = T.tiempo_sim_s(validos);
    ev = T.h2_cm(validos)-T.href_plc_cm(validos);
    RMSE_cm = sqrt(mean(ev.^2));
    IAE_cm_s = trapz(tv,abs(ev));
    error_final_cm = ev(end);
    href_final_cm = T.href_plc_cm(find(validos,1,'last'));
    max_h2_cm = max(T.h2_cm(validos));
    sobre_ref_pct = 100*max(0,max_h2_cm-href_final_cm) / ...
        max(abs(href_final_cm),eps);

    metricas = table(RMSE_cm,IAE_cm_s,error_final_cm, ...
        max_h2_cm,sobre_ref_pct);
    writetable(metricas,fullfile(carpeta,'metricas_SMC_PLC.csv'));
    disp(metricas)
else
    warning('Datos insuficientes para calcular metricas.');
end

fprintf('Archivos guardados en: %s\n',carpeta);

%% Funcion auxiliar de este script (MATLAB R2025b)
function [t,X] = extraerSerie(ts,nCanales,nombre)
    t = double(ts.Time(:));
    X = double(squeeze(ts.Data));
    if size(X,1)~=numel(t) && size(X,2)==numel(t)
        X = X.';
    end
    assert(size(X,1)==numel(t) && size(X,2)==nCanales, ...
        '%s: se esperaban %d columnas y una fila por instante.', ...
        nombre,nCanales);
end
