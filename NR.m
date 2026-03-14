% NR.m
function resultados = NR(datos, Y_bus)
    num_barras = sum(strcmp(datos.bus(:, 1), 'ON'));
    V_mag_esp = cell2mat(datos.bus(:, 5));
    ang_rad_esp = deg2rad(cell2mat(datos.bus(:, 6)));
    V_inicial = V_mag_esp .* exp(1i * ang_rad_esp);

    P_esp = cell2mat(datos.bus(:, 7)) - cell2mat(datos.bus(:, 11));
    Q_esp = cell2mat(datos.bus(:, 8)) - cell2mat(datos.bus(:, 12));
    tipo_bus = datos.bus(:, 4);

    % Vector de estado inicial x0 = [angulos; magnitudes]
    x0 = [angle(V_inicial); abs(V_inicial)];

    % Configuración de tolerancias e iteraciones para fsolve
    opciones = optimset('Display', 'off', 'TolX', datos.tol, 'TolFun', datos.tol, 'MaxIter', datos.max_iter);

    % Llamada a fsolve con función anónima
    [x_sol, fval, info, output] = fsolve(@(x) ecuaciones_NR(x, Y_bus, P_esp, Q_esp, tipo_bus, num_barras, V_mag_esp, ang_rad_esp), x0, opciones);

    % Reconstrucción de voltajes y potencias calculadas
    angulos_sol = x_sol(1:num_barras);
    mag_sol = x_sol(num_barras+1:end);
    V = mag_sol .* exp(1i * angulos_sol);
    S_calc = V .* conj(Y_bus * V);

    % Empaquetado de resultados
    resultados.metodo = 'NR';
    resultados.iteraciones = output.iterations;
    resultados.error_max = max(abs(fval));
    resultados.num_barras = num_barras;
    resultados.V_mag = abs(V);
    resultados.V_ang = rad2deg(angle(V));
    resultados.Pi = real(S_calc);
    resultados.Qi = imag(S_calc);
    resultados.Pgen = real(S_calc) + cell2mat(datos.bus(:, 11));
    resultados.Qgen = imag(S_calc) + cell2mat(datos.bus(:, 12));
    resultados.Pload = cell2mat(datos.bus(:, 11));
    resultados.Qload = cell2mat(datos.bus(:, 12));
end

% Subfunción con las ecuaciones de desajuste (Mismatch) para fsolve
function F = ecuaciones_NR(x, Y_bus, P_esp, Q_esp, tipo_bus, num_barras, V_mag_esp, ang_rad_esp)
    angulos = x(1:num_barras);
    magnitudes = x(num_barras+1:end);
    V = magnitudes .* exp(1i * angulos);

    S_calc = V .* conj(Y_bus * V);
    P_calc = real(S_calc);
    Q_calc = imag(S_calc);

    F = zeros(2 * num_barras, 1);

    for i = 1:num_barras
        if strcmp(tipo_bus{i}, 'SL')
            % Nodo Slack: Ángulo y Magnitud fijos
            F(i) = angulos(i) - ang_rad_esp(i);
            F(i + num_barras) = magnitudes(i) - V_mag_esp(i);
        elseif strcmp(tipo_bus{i}, 'PV')
            % Nodo PV: Potencia activa y Magnitud fijas
            F(i) = P_esp(i) - P_calc(i);
            F(i + num_barras) = magnitudes(i) - V_mag_esp(i);
        elseif strcmp(tipo_bus{i}, 'PQ')
            % Nodo PQ: Potencia activa y reactiva fijas
            F(i) = P_esp(i) - P_calc(i);
            F(i + num_barras) = Q_esp(i) - Q_calc(i);
        end
    end
end
