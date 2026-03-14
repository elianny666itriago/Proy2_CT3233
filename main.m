% main.m
clear all; clc;
pkg load io;

archivo_entrada = 'data_io.xlsx';
archivo_salida = 'case_1.xlsx'; % Según celda B12 de CONFIG
copyfile(archivo_entrada, archivo_salida);

fprintf('Iniciando simulación en: %s\n', archivo_salida);

datos = readdata(archivo_salida);
Y_bus = Ybus(datos);

tic;
switch datos.metodo_activo
    case 'GS'
        resultados = GS(datos, Y_bus);
    case 'NR'
        resultados = NR(datos, Y_bus);
    case 'FD'
        resultados = FD(datos, Y_bus);
    case 'DC'
        resultados = DC(datos, Y_bus);
    otherwise
        error('No hay métodos activos en la configuración.');
end
tiempo_computo = toc;

flujos = Sflow(resultados, Y_bus, datos);
balance = Sgbal(resultados, flujos);

writedata(archivo_salida, resultados, flujos, balance, tiempo_computo);

plot_profiles(resultados);

fprintf('Proceso Finalizado.\n');
