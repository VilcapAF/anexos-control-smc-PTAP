
%% PRUEBA 1: MATLAB - PLC SCHNEIDER M340

% Direccion IP de la maquina virtual
ip = '192.168.74.128';
puerto = 502;

% Cerrar una conexion anterior si existe
clear m

% Crear conexion Modbus TCP
m = modbus('tcpip', ip, puerto);

% Verificar estado
disp('Estado de la conexion:');
disp(m.Status);

% Leer tres registros consecutivos
datos = read(m, 'holdingregs', 101, 3, 'int16');

% Mostrar los resultados
fprintf('\n--- VARIABLES DEL PLC ---\n');
fprintf('Nivel:      %d cm\n', datos(1));
fprintf('Referencia: %d cm\n', datos(2));
fprintf('Control:    %d %%\n', datos(3));
