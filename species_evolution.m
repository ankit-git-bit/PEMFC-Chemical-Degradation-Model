function [t_hr, y_out] = species_evolution()
    % SPECIES_EVOLUTION.M
   

    %% 1. Initialization
    p        = parameters();
    kinetics = kinetic_parameters();
    op       = operating_conditions();
    switches = mechanism_switch();

    % Initial State Vector
    y0 = zeros(18, 1);
    y0(1) = p.Fe2_0;       y0(2) = p.Fe3_0;
    y0(3) = p.OH_0;        y0(4) = p.OOH_0;      y0(5) = p.H_0;
    y0(6) = p.SC_SO3H_0;   y0(7) = p.SC_O_0;     y0(8) = p.BB_O_0;
    y0(9) = p.HF_0;        y0(10) = p.CO2_0;
    y0(11) = p.CF2_7_0;    y0(12) = p.CF2_6_0;   y0(13) = p.CF2_5_0;
    y0(14) = p.CF2_4_0;    y0(15) = p.CF2_3_0;   y0(16) = p.CF2_2_0;
    y0(17) = p.CF2_1_0;    y0(18) = p.HOCF2CF2SO3H_0;

    % Run ODE Solver (property feedback off for this isolated species-evolution
    % view, matching original file's behavior: no props/L_mem update here)
    options = odeset('RelTol', p.rel_tol, 'AbsTol', p.abs_tol_vec);
    t_span = [0, p.t_final];
    disp('Running simulation for species evolution plot...');
    [t_out, y_out] = solve_stiff_ode(@(t, y) ode_system(t, y, kinetics, op, switches, p), t_span, y0, options);

    % Convert time to hours for plotting
    t_hr = t_out / 3600;

    %% 2. Plotting Species Evolution
    figure('Color', 'w', 'Name', 'Species Evolution Dynamics', 'Position', [100, 100, 1000, 700]);

    subplot(2, 2, 1);
    plot(t_hr, y_out(:, 1), 'b', 'LineWidth', 2); hold on;
    plot(t_hr, y_out(:, 2), 'r', 'LineWidth', 2);
    title('Iron Redox Cycle', 'FontWeight', 'bold');
    xlabel('Time (Hours)'); ylabel('Concentration (mol/m^3)');
    legend('Fe^{2+}', 'Fe^{3+}', 'Location', 'best');
    grid on;

    subplot(2, 2, 2);
    semilogy(t_hr, max(y_out(:, 3), 1e-30), 'k', 'LineWidth', 2); hold on;
    semilogy(t_hr, max(y_out(:, 4), 1e-30), 'm', 'LineWidth', 2);
    semilogy(t_hr, max(y_out(:, 5), 1e-30), 'g', 'LineWidth', 2);
    title('Radical Species', 'FontWeight', 'bold');
    xlabel('Time (Hours)'); ylabel('Concentration (mol/m^3) [Log Scale]');
    legend('OH^{\bullet}', 'OOH^{\bullet}', 'H^{\bullet}', 'Location', 'best');
    grid on;

    subplot(2, 2, 3);
    plot(t_hr, y_out(:, 6), 'LineWidth', 2, 'Color', [0 0.5 0]); hold on;
    plot(t_hr, y_out(:, 7), 'LineWidth', 2, 'Color', [0.8 0.4 0]);
    plot(t_hr, y_out(:, 8), 'LineWidth', 2, 'Color', [0.4 0.2 0.6]);
    title('Ionomer Degradation Intermediates', 'FontWeight', 'bold');
    xlabel('Time (Hours)'); ylabel('Concentration (mol/m^3)');
    legend('SC-SO_3H', 'SC-O^{\bullet}', 'BB-O^{\bullet}', 'Location', 'best');
    grid on;

    subplot(2, 2, 4);
    plot(t_hr, y_out(:, 9), 'c', 'LineWidth', 2); hold on;
    plot(t_hr, y_out(:, 10), 'Color', [0.5 0.5 0.5], 'LineWidth', 2);
    title('Degradation Products', 'FontWeight', 'bold');
    xlabel('Time (Hours)'); ylabel('Concentration (mol/m^3)');
    legend('HF', 'CO_2', 'Location', 'best');
    grid on;

    safe_suptitle('PEMFC Chemical Degradation: Species Evolution');
    disp('Species evolution plot generated.');
end
