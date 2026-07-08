function history = lifetime_simulation()
    % LIFETIME_SIMULATION.M
    % Simulates the PEMFC chemical degradation over 5000 hours and tracks
    % the coupled evolution of chemistry + macroscopic membrane properties.
   

    %% 1. Initialization
    p        = parameters();
    kinetics = kinetic_parameters();
    op       = operating_conditions();
    switches = mechanism_switch();

    t_total_hours = 5000;
    t_final_s = t_total_hours * 3600;

    y0 = zeros(18, 1);
    y0(1) = p.Fe2_0;       y0(2) = p.Fe3_0;
    y0(3) = p.OH_0;        y0(4) = p.OOH_0;      y0(5) = p.H_0;
    y0(6) = p.SC_SO3H_0;   y0(7) = p.SC_O_0;     y0(8) = p.BB_O_0;
    y0(9) = p.HF_0;        y0(10) = p.CO2_0;
    y0(11) = p.CF2_7_0;    y0(12) = p.CF2_6_0;   y0(13) = p.CF2_5_0;
    y0(14) = p.CF2_4_0;    y0(15) = p.CF2_3_0;   y0(16) = p.CF2_2_0;
    y0(17) = p.CF2_1_0;    y0(18) = p.HOCF2CF2SO3H_0;

    options = odeset('RelTol', p.rel_tol, 'AbsTol', p.abs_tol_vec);

    fprintf('Starting lifetime simulation for %d hours (single continuous integration)...\n', t_total_hours);
    ode_func = @(t, y) ode_system(t, y, kinetics, op, switches, p);
    [t_out, y_out] = solve_stiff_ode(ode_func, [0, t_final_s], y0, options);
    fprintf('Integration complete (%d solver output points). Resampling to hourly grid...\n', numel(t_out));

    %% 2. Resample onto an hourly grid for the reported history table
    t_hourly_s = (1:t_total_hours)' * 3600;
    y_hourly = interp1(t_out, y_out, t_hourly_s, 'pchip');

    %% 3. Track macroscopic membrane properties on the hourly grid
    props_0.sigma_0 = 10.0; % Base conductivity (S/m)
    L_mem   = zeros(t_total_hours, 1);
    sigma   = zeros(t_total_hours, 1);
    crossover_H2 = zeros(t_total_hours, 1);

    for i = 1:t_total_hours
        cs.SC_SO3H = y_hourly(i, 6);
        cs.CF2_7 = y_hourly(i, 11); cs.CF2_6 = y_hourly(i, 12); cs.CF2_5 = y_hourly(i, 13);
        cs.CF2_4 = y_hourly(i, 14); cs.CF2_3 = y_hourly(i, 15); cs.CF2_2 = y_hourly(i, 16);
        cs.CF2_1 = y_hourly(i, 17);
        props_i = membrane_properties(cs, p, op, props_0);
        L_mem(i) = props_i.L_mem;
        sigma(i) = props_i.sigma;
        crossover_H2(i) = props_i.crossover_H2;
    end

    %% 4. Store History
    history.time_hr = (1:t_total_hours)';
    history.species = y_hourly;
    history.L_mem   = L_mem;
    history.sigma   = sigma;
    history.crossover_H2 = crossover_H2;

    fprintf('Simulation complete.\n');
end
