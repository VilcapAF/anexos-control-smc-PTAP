
%% PRUEBA 2: ESCRITURA DESDE MATLAB

% Nivel actual = 30 cm
% Referencia deseada = 20 cm
write(m, 'holdingregs', 101, [90 100], 'int16');

pause(0.3);

% Leer la respuesta del controlador
datos = read(m, 'holdingregs', 101, 3, 'int16');

disp('Resultados:');
disp(datos);
