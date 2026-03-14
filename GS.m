% GS.m
function resultados = GS(datos, Y_bus)
    idx_on = strcmp(strtrim(upper(datos.bus(:, 1))), 'ON');
    bus_data = datos.bus(idx_on, :);
    num_barras = sum(idx_on);

    V_mag = cell2mat(bus_data(:, 5)); V_mag = V_mag(:);
    V_ang = cell2mat(bus_data(:, 6)); V_ang = V_ang(:);
    P_gen = cell2mat(bus_data(:, 7)); P_gen = P_gen(:);
    Q_gen = cell2mat(bus_data(:, 8)); Q_gen = Q_gen(:);
    Q_min = cell2mat(bus_data(:, 9)); Q_min = Q_min(:);
    Q_max = cell2mat(bus_data(:, 10)); Q_max = Q_max(:);
    P_load = cell2mat(bus_data(:, 11)); P_load = P_load(:);
    Q_load = cell2mat(bus_data(:, 12)); Q_load = Q_load(:);

    V = V_mag .* exp(1i * deg2rad(V_ang));
    P_esp = P_gen - P_load;
    Q_esp = Q_gen - Q_load;

    iter = 0; error_max = datos.tol + 1;

    while (error_max > datos.tol) && (iter < datos.max_iter)
        iter = iter + 1; error_max = 0;
        for i = 1:num_barras
            tipo = strtrim(upper(bus_data{i, 4}));
            if strcmp(tipo, 'SL'), continue; end

            if strcmp(tipo, 'PQ')
                V_new = (1 / Y_bus(i, i)) * ((P_esp(i) - 1i * Q_esp(i)) / conj(V(i)) - (Y_bus(i, :) * V - Y_bus(i, i) * V(i)));
                if abs(V_new - V(i)) > error_max, error_max = abs(V_new - V(i)); end
                V(i) = V_new;
            elseif strcmp(tipo, 'PV')
                Q_calc = -imag(conj(V(i)) * (Y_bus(i, :) * V));
                if (Q_calc + Q_load(i)) > Q_max(i), Q_esp(i) = Q_max(i) - Q_load(i); elseif (Q_calc + Q_load(i)) < Q_min(i), Q_esp(i) = Q_min(i) - Q_load(i); else, Q_esp(i) = Q_calc; end

                V_new = V_mag(i) * (((1 / Y_bus(i, i)) * ((P_esp(i) - 1i * Q_esp(i)) / conj(V(i)) - (Y_bus(i, :) * V - Y_bus(i, i) * V(i)))) / abs(((1 / Y_bus(i, i)) * ((P_esp(i) - 1i * Q_esp(i)) / conj(V(i)) - (Y_bus(i, :) * V - Y_bus(i, i) * V(i))))));
                if abs(V_new - V(i)) > error_max, error_max = abs(V_new - V(i)); end
                V(i) = V_new;
            end
        end
    end

    S_calc = V .* conj(Y_bus * V);

    resultados.metodo = 'GS'; resultados.iteraciones = iter; resultados.error_max = error_max;
    resultados.num_barras = num_barras; resultados.V_mag = abs(V); resultados.V_ang = rad2deg(angle(V));
    resultados.Pi = real(S_calc); resultados.Qi = imag(S_calc);
    resultados.Pgen = real(S_calc) + P_load; resultados.Qgen = imag(S_calc) + Q_load;
    resultados.Pload = P_load; resultados.Qload = Q_load;
end
