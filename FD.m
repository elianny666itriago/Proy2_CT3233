% FD.m
function resultados = FD(datos, Y_bus)
    idx_on = strcmp(strtrim(upper(datos.bus(:, 1))), 'ON');
    bus_data = datos.bus(idx_on, :);
    num_barras = sum(idx_on);

    tipo_bus = strtrim(upper(bus_data(:, 4)));
    V_mag_esp = cell2mat(bus_data(:, 5)); V_mag_esp = V_mag_esp(:);
    ang_rad_esp = deg2rad(cell2mat(bus_data(:, 6))); ang_rad_esp = ang_rad_esp(:);

    V = V_mag_esp .* exp(1i * ang_rad_esp);

    P_gen = cell2mat(bus_data(:, 7)); P_gen = P_gen(:);
    Q_gen = cell2mat(bus_data(:, 8)); Q_gen = Q_gen(:);
    P_load = cell2mat(bus_data(:, 11)); P_load = P_load(:);
    Q_load = cell2mat(bus_data(:, 12)); Q_load = Q_load(:);

    P_esp = P_gen - P_load;
    Q_esp = Q_gen - Q_load;

    B_mat = imag(Y_bus);

    pq_pv = find(~strcmp(tipo_bus, 'SL'));
    pq = find(strcmp(tipo_bus, 'PQ'));

    Bp = -B_mat(pq_pv, pq_pv);
    Bpp = -B_mat(pq, pq);

    inv_Bp = inv(Bp);
    inv_Bpp = inv(Bpp);

    iter = 0; error_max = datos.tol + 1;

    while (error_max > datos.tol) && (iter < datos.max_iter)
        iter = iter + 1;

        S_calc = V .* conj(Y_bus * V);
        dP = P_esp - real(S_calc);
        dQ = Q_esp - imag(S_calc);

        dP_V = dP(pq_pv) ./ abs(V(pq_pv));
        dQ_V = dQ(pq) ./ abs(V(pq));

        d_ang = inv_Bp * dP_V;
        d_mag = inv_Bpp * dQ_V;

        ang_rad_esp(pq_pv) = ang_rad_esp(pq_pv) + d_ang;
        V_mag_esp(pq) = V_mag_esp(pq) + d_mag;

        V = V_mag_esp .* exp(1i * ang_rad_esp);
        error_max = max([abs(dP(pq_pv)); abs(dQ(pq))]);
    end

    S_calc = V .* conj(Y_bus * V);

    resultados.metodo = 'FD'; resultados.iteraciones = iter; resultados.error_max = error_max;
    resultados.num_barras = num_barras; resultados.V_mag = abs(V); resultados.V_ang = rad2deg(angle(V));
    resultados.Pi = real(S_calc); resultados.Qi = imag(S_calc);
    resultados.Pgen = real(S_calc) + P_load; resultados.Qgen = imag(S_calc) + Q_load;
    resultados.Pload = P_load; resultados.Qload = Q_load;
end
