% readdata.m
function datos = readdata(archivo)
    [~, ~, raw_config] = xlsread(archivo, 'CONFIG');
    [~, ~, raw_bus]    = xlsread(archivo, 'BUS');
    [~, ~, raw_lines]  = xlsread(archivo, 'LINES');
    [~, ~, raw_trx]    = xlsread(archivo, 'TRX');
    [~, ~, raw_shunt]  = xlsread(archivo, 'SHUNT_ELEMENTS');

    datos.config = raw_config;
    datos.bus    = raw_bus(2:end, :);
    datos.lines  = raw_lines(2:end, :);
    datos.trx    = raw_trx(2:end, :);
    datos.shunt  = raw_shunt(2:end, :);

    metodos = {'GS', 'NR', 'FD', 'DC'};
    flags = {raw_config{2:5, 2}};
    idx_metodo = find(strcmp(flags, 'Y'), 1);

    if isempty(idx_metodo)
        datos.metodo_activo = 'Ninguno';
    else
        datos.metodo_activo = metodos{idx_metodo};
    end

    datos.tol = cell2mat(raw_config(7, 2));
    datos.max_iter = cell2mat(raw_config(8, 2));
end
