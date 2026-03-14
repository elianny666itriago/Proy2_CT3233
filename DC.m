% DC.m
function resultados = DC(datos, Y_bus)
    idx_on = strcmp(strtrim(upper(datos.bus(:, 1))), 'ON');
    bus_data = datos.bus(idx_on, :);
    num_barras = sum(idx_on);
    tipo_bus = strtrim(upper(bus_data(:, 4)));

    P_load = cell2mat(bus_data(:, 11)); P_load = P_load(:);
    P_esp = cell2mat(bus_data(:, 7))(:) - P_load;

    Bdc = zeros(num_barras, num_barras);

    idx_lines_on = strcmp(strtrim(upper(datos.lines(:, 1))), 'ON');
    lines_on = datos.lines(idx_lines_on, :);
    for k = 1:size(lines_on, 1)
        i = cell2mat(lines_on(k, 3)); j = cell2mat(lines_on(k, 4));
        x_line = cell2mat(lines_on(k, 6));
        Bdc(i, j) = Bdc(i, j) - (1 / x_line); Bdc(j, i) = Bdc(j, i) - (1 / x_line);
        Bdc(i, i) = Bdc(i, i) + (1 / x_line); Bdc(j, j) = Bdc(j, j) + (1 / x_line);
    end

    idx_trx_on = strcmp(strtrim(upper(datos.trx(:, 1))), 'ON');
    trx_on = datos.trx(idx_trx_on, :);
    for k = 1:size(trx_on, 1)
        i = cell2mat(trx_on(k, 3)); j = cell2mat(trx_on(k, 4));
        x_trx = cell2mat(trx_on(k, 5));
        Bdc(i, j) = Bdc(i, j) - (1 / x_trx); Bdc(j, i) = Bdc(j, i) - (1 / x_trx);
        Bdc(i, i) = Bdc(i, i) + (1 / x_trx); Bdc(j, j) = Bdc(j, j) + (1 / x_trx);
    end

    idx_calc = find(~strcmp(tipo_bus, 'SL'));
    Bdc_red = Bdc(idx_calc, idx_calc);
    P_red = P_esp(idx_calc);

    angulos = zeros(num_barras, 1);
    angulos(idx_calc) = Bdc_red \ P_red;

    resultados.metodo = 'DC'; resultados.iteraciones = 1; resultados.error_max = 0;
    resultados.num_barras = num_barras; resultados.V_mag = ones(num_barras, 1); resultados.V_ang = rad2deg(angulos);
    resultados.Pi = Bdc * angulos; resultados.Qi = zeros(num_barras, 1);
    resultados.Pgen = resultados.Pi + P_load; resultados.Qgen = zeros(num_barras, 1);
    resultados.Pload = P_load; resultados.Qload = zeros(num_barras, 1);
end
