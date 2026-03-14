% Sgbal.m
function balance = Sgbal(resultados, flujos)
    balance.P_gen_total = sum(resultados.Pgen);
    balance.Q_gen_total = sum(resultados.Qgen);
    balance.P_load_total = sum(resultados.Pload);
    balance.P_loss_total = sum(flujos.line_Ploss);

    balance.valido = abs(balance.P_gen_total - (balance.P_load_total + balance.P_loss_total)) < 1e-4;
end
