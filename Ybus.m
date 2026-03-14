% Ybus.m
function Y_bus = Ybus(datos)
    idx_bus_on = strcmp(strtrim(upper(datos.bus(:, 1))), 'ON');
    num_barras = sum(idx_bus_on);
    Y_bus = zeros(num_barras, num_barras);

    for k = 1:size(datos.lines, 1)
        if strcmp(strtrim(upper(datos.lines{k, 1})), 'ON')
            i = cell2mat(datos.lines(k, 3)); j = cell2mat(datos.lines(k, 4));
            Y_bus(i, i) = Y_bus(i, i) + (1 / (cell2mat(datos.lines(k, 5)) + 1i * cell2mat(datos.lines(k, 6)))) + (1i * cell2mat(datos.lines(k, 7)) / 2);
            Y_bus(j, j) = Y_bus(j, j) + (1 / (cell2mat(datos.lines(k, 5)) + 1i * cell2mat(datos.lines(k, 6)))) + (1i * cell2mat(datos.lines(k, 7)) / 2);
            Y_bus(i, j) = Y_bus(i, j) - (1 / (cell2mat(datos.lines(k, 5)) + 1i * cell2mat(datos.lines(k, 6))));
            Y_bus(j, i) = Y_bus(j, i) - (1 / (cell2mat(datos.lines(k, 5)) + 1i * cell2mat(datos.lines(k, 6))));
        end
    end

    for k = 1:size(datos.trx, 1)
        if strcmp(strtrim(upper(datos.trx{k, 1})), 'ON')
            i = cell2mat(datos.trx(k, 3)); j = cell2mat(datos.trx(k, 4));
            Y_bus(i, i) = Y_bus(i, i) + ((1 / (1i * cell2mat(datos.trx(k, 5)))) / (cell2mat(datos.trx(k, 6))^2));
            Y_bus(j, j) = Y_bus(j, j) + (1 / (1i * cell2mat(datos.trx(k, 5))));
            Y_bus(i, j) = Y_bus(i, j) - ((1 / (1i * cell2mat(datos.trx(k, 5)))) / cell2mat(datos.trx(k, 6)));
            Y_bus(j, i) = Y_bus(j, i) - ((1 / (1i * cell2mat(datos.trx(k, 5)))) / cell2mat(datos.trx(k, 6)));
        end
    end

    for k = 1:size(datos.shunt, 1)
        if strcmp(strtrim(upper(datos.shunt{k, 1})), 'ON')
            i = cell2mat(datos.shunt(k, 3));
            Y_bus(i, i) = Y_bus(i, i) + (1 / (cell2mat(datos.shunt(k, 4)) + 1i * cell2mat(datos.shunt(k, 5))));
        end
    end
end
