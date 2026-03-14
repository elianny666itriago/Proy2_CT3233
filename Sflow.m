% Sflow.m
function flujos = Sflow(resultados, Y_bus, datos)
    V = resultados.V_mag .* exp(1i * deg2rad(resultados.V_ang));

    idx_lines_on = strcmp(datos.lines(:, 1), 'ON');
    lines_on = datos.lines(idx_lines_on, :);
    num_lines = size(lines_on, 1);

    flujos.line_id = lines_on(:, 2);
    flujos.line_i = cell2mat(lines_on(:, 3));
    flujos.line_j = cell2mat(lines_on(:, 4));

    flujos.line_Pij = zeros(num_lines, 1); flujos.line_Qij = zeros(num_lines, 1);
    flujos.line_Pji = zeros(num_lines, 1); flujos.line_Qji = zeros(num_lines, 1);

    for k = 1:num_lines
        i = flujos.line_i(k); j = flujos.line_j(k);
        flujos.line_Pij(k) = real(V(i) * conj((1 / (cell2mat(lines_on(k, 5)) + 1i * cell2mat(lines_on(k, 6)))) * (V(i) - V(j)) + (1i * cell2mat(lines_on(k, 7)) / 2) * V(i)));
        flujos.line_Qij(k) = imag(V(i) * conj((1 / (cell2mat(lines_on(k, 5)) + 1i * cell2mat(lines_on(k, 6)))) * (V(i) - V(j)) + (1i * cell2mat(lines_on(k, 7)) / 2) * V(i)));
        flujos.line_Pji(k) = real(V(j) * conj((1 / (cell2mat(lines_on(k, 5)) + 1i * cell2mat(lines_on(k, 6)))) * (V(j) - V(i)) + (1i * cell2mat(lines_on(k, 7)) / 2) * V(j)));
        flujos.line_Qji(k) = imag(V(j) * conj((1 / (cell2mat(lines_on(k, 5)) + 1i * cell2mat(lines_on(k, 6)))) * (V(j) - V(i)) + (1i * cell2mat(lines_on(k, 7)) / 2) * V(j)));
    end

    flujos.line_Ploss = flujos.line_Pij + flujos.line_Pji;
    flujos.line_Qloss = flujos.line_Qij + flujos.line_Qji;

    idx_trx_on = strcmp(datos.trx(:, 1), 'ON');
    trx_on = datos.trx(idx_trx_on, :);
    num_trx = size(trx_on, 1);

    flujos.trx_id = trx_on(:, 2);

    if num_trx > 0
        flujos.trx_i = cell2mat(trx_on(:, 3));
        flujos.trx_j = cell2mat(trx_on(:, 4));
        flujos.trx_Pij = zeros(num_trx, 1); flujos.trx_Qij = zeros(num_trx, 1);
        flujos.trx_Pji = zeros(num_trx, 1); flujos.trx_Qji = zeros(num_trx, 1);

        for k = 1:num_trx
            i = flujos.trx_i(k); j = flujos.trx_j(k);
            flujos.trx_Pij(k) = real(V(i) * conj(((1 / (1i * cell2mat(trx_on(k, 5)))) / (cell2mat(trx_on(k, 6))^2)) * V(i) - ((1 / (1i * cell2mat(trx_on(k, 5)))) / cell2mat(trx_on(k, 6))) * V(j)));
            flujos.trx_Qij(k) = imag(V(i) * conj(((1 / (1i * cell2mat(trx_on(k, 5)))) / (cell2mat(trx_on(k, 6))^2)) * V(i) - ((1 / (1i * cell2mat(trx_on(k, 5)))) / cell2mat(trx_on(k, 6))) * V(j)));
            flujos.trx_Pji(k) = real(V(j) * conj(-((1 / (1i * cell2mat(trx_on(k, 5)))) / cell2mat(trx_on(k, 6))) * V(i) + (1 / (1i * cell2mat(trx_on(k, 5)))) * V(j)));
            flujos.trx_Qji(k) = imag(V(j) * conj(-((1 / (1i * cell2mat(trx_on(k, 5)))) / cell2mat(trx_on(k, 6))) * V(i) + (1 / (1i * cell2mat(trx_on(k, 5)))) * V(j)));
        end

        flujos.trx_Ploss = flujos.trx_Pij + flujos.trx_Pji;
        flujos.trx_Qloss = flujos.trx_Qij + flujos.trx_Qji;
    else
        flujos.trx_i = []; flujos.trx_j = [];
        flujos.trx_Pij = []; flujos.trx_Qij = []; flujos.trx_Pji = []; flujos.trx_Qji = [];
        flujos.trx_Ploss = []; flujos.trx_Qloss = [];
    end
end
