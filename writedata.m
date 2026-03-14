% writedata.m
function writedata(archivo, resultados, flujos, balance, tiempo)
    switch resultados.metodo
        case 'GS'
            hoja_res = 'RESULTS GS'; hoja_flujo = 'POWER FLOW GS';
        case 'NR'
            hoja_res = 'RESULTS NR'; hoja_flujo = 'POWER FLOW NR';
        case 'FD'
            hoja_res = 'RESULTS FD'; hoja_flujo = 'POWER FLOW FD';
        case 'DC'
            hoja_res = 'RESULTS DC'; hoja_flujo = '';
    end

    if strcmp(resultados.metodo, 'DC')
        % Formato exclusivo para Flujo DC (Solo 2 columnas a partir de A2)
        datos_dc = [(1:resultados.num_barras)', resultados.V_ang];
        xlswrite(archivo, datos_dc, hoja_res, 'A2');
    else
        % Formato estándar para AC (GS, NR, FD)
        xlswrite(archivo, {resultados.iteraciones}, hoja_res, 'B1');
        xlswrite(archivo, {resultados.error_max}, hoja_res, 'D1');

        datos_nodos = [(1:resultados.num_barras)', resultados.V_mag, resultados.V_ang, resultados.Pi, resultados.Qi, resultados.Pgen, resultados.Qgen, resultados.Pload, resultados.Qload];
        xlswrite(archivo, datos_nodos, hoja_res, 'A3');

        datos_flujos = [flujos.line_id, num2cell([flujos.line_i, flujos.line_j, flujos.line_Pij, flujos.line_Qij, flujos.line_Pji, flujos.line_Qji, flujos.line_Ploss, flujos.line_Qloss])];

        if ~isempty(flujos.trx_id)
            datos_trx = [flujos.trx_id, num2cell([flujos.trx_i, flujos.trx_j, flujos.trx_Pij, flujos.trx_Qij, flujos.trx_Pji, flujos.trx_Qji, flujos.trx_Ploss, flujos.trx_Qloss])];
            datos_flujos = [datos_flujos; datos_trx];
        end

        xlswrite(archivo, datos_flujos, hoja_flujo, 'A2');
    end
end
