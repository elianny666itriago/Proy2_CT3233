% plot_profiles.m
function plot_profiles(resultados)
    nodos = 1:resultados.num_barras;
    V_mag = resultados.V_mag;
    V_ang = resultados.V_ang;

    figure('Name', sprintf('Resultados de Flujo de Potencia - %s', resultados.metodo), 'NumberTitle', 'off');

    subplot(2, 1, 1);
    plot(nodos, V_mag, '-o', 'LineWidth', 2, 'MarkerSize', 6, 'MarkerFaceColor', 'b');
    title(sprintf('Perfil de Magnitud de Voltaje (%s)', resultados.metodo));
    xlabel('Número de Barra');
    ylabel('Magnitud |V| (pu)');
    grid on;
    xlim([1, resultados.num_barras]);

    % Reemplazo compatible con Octave para dibujar la línea de referencia
    hold on;
    plot([1, resultados.num_barras], [1.0, 1.0], '--k', 'LineWidth', 1.5);
    text(1.1, 1.02, 'V_{nominal}');
    hold off;

    subplot(2, 1, 2);
    plot(nodos, V_ang, '-s', 'LineWidth', 2, 'MarkerSize', 6, 'MarkerFaceColor', 'r', 'Color', 'r');
    title(sprintf('Perfil de Ángulo de Voltaje (%s)', resultados.metodo));
    xlabel('Número de Barra');
    ylabel('Ángulo (grados)');
    grid on;
    xlim([1, resultados.num_barras]);
end
