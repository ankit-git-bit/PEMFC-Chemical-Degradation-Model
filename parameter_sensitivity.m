function sensitivity_results = parameter_sensitivity()
    % PARAMETER_SENSITIVITY.M
    % Performs a 1D (One-At-A-Time) parameter sensitivity study, plus a
    % combined 2D Temperature x Fe grid for heatmap visualization.
    

    %% 1. Initialization
    p        = parameters();
    kinetics = kinetic_parameters();
    op_base  = operating_conditions();
    switches = mechanism_switch();

    base_T    = op_base.Temperature;
    base_Fe2  = p.Fe2_0;
    base_H2   = op_base.H2;

    % Parameter Ranges to Test
    T_range       = 60:10:100;                           % Celsius
    Fe_range      = [1, 5, 10, 20, 50, 100];             % ppm
    H2O2_range    = [1, 2, 5, 10, 20] * 1e-3;            % mM to mol/m3
    H2_cross_pct  = [0, 25, 50, 75, 100] / 100;          % % to fraction

    options = odeset('RelTol', p.rel_tol, 'AbsTol', p.abs_tol_vec);
    t_span = [0, p.t_final];

    y0_base = zeros(18, 1);
    y0_base(1) = base_Fe2; y0_base(2) = p.Fe3_0;
    y0_base(3) = p.OH_0;   y0_base(4) = p.OOH_0;      y0_base(5) = p.H_0;
    y0_base(6) = p.SC_SO3H_0; y0_base(7) = p.SC_O_0;  y0_base(8) = p.BB_O_0;
    y0_base(9) = p.HF_0;   y0_base(10) = p.CO2_0;
    y0_base(11) = p.CF2_7_0; y0_base(12) = p.CF2_6_0; y0_base(13) = p.CF2_5_0;
    y0_base(14) = p.CF2_4_0; y0_base(15) = p.CF2_3_0; y0_base(16) = p.CF2_2_0;
    y0_base(17) = p.CF2_1_0; y0_base(18) = p.HOCF2CF2SO3H_0;

    sensitivity_results = struct();

    %% 2. Temperature Sensitivity Loop
    disp('Running Temperature Sensitivity...');
    for i = 1:length(T_range)
        op = op_base;
        y0 = y0_base;
        op.Temperature = T_range(i) + 273.15;

        [t_out, y_out] = solve_stiff_ode(@(t, y) ode_system(t, y, kinetics, op, switches, p), t_span, y0, options);

        sensitivity_results.Temperature(i).Value   = T_range(i);
        sensitivity_results.Temperature(i).Time_hr = t_out / 3600;
        sensitivity_results.Temperature(i).State   = y_out;
        fprintf('  Finished T = %d C\n', T_range(i));
    end

    %% 3. Iron (Fe2+) Concentration Sensitivity Loop
    disp('Running Iron (Fe) Sensitivity...');
    for i = 1:length(Fe_range)
        op = op_base;
        y0 = y0_base;
        y0(1) = Fe_range(i) * p.ppm_to_mol_m3;

        [t_out, y_out] = solve_stiff_ode(@(t, y) ode_system(t, y, kinetics, op, switches, p), t_span, y0, options);

        sensitivity_results.Fe(i).Value   = Fe_range(i);
        sensitivity_results.Fe(i).Time_hr = t_out / 3600;
        sensitivity_results.Fe(i).State   = y_out;
        fprintf('  Finished Fe = %d ppm\n', Fe_range(i));
    end

    %% 4. H2O2 Concentration Sensitivity Loop
    disp('Running H2O2 Sensitivity...');
    for i = 1:length(H2O2_range)
        op = op_base;
        y0 = y0_base;
        op.H2O2 = H2O2_range(i);

        [t_out, y_out] = solve_stiff_ode(@(t, y) ode_system(t, y, kinetics, op, switches, p), t_span, y0, options);

        sensitivity_results.H2O2(i).Value   = H2O2_range(i) * 1000; % Store as mM
        sensitivity_results.H2O2(i).Time_hr = t_out / 3600;
        sensitivity_results.H2O2(i).State   = y_out;
        fprintf('  Finished H2O2 = %d mM\n', H2O2_range(i) * 1000);
    end

    %% 5. Hydrogen Crossover Sensitivity Loop
    disp('Running Hydrogen Crossover Sensitivity...');
    for i = 1:length(H2_cross_pct)
        op = op_base;
        y0 = y0_base;
        op.H2 = base_H2 * H2_cross_pct(i);

        [t_out, y_out] = solve_stiff_ode(@(t, y) ode_system(t, y, kinetics, op, switches, p), t_span, y0, options);

        sensitivity_results.H2_Crossover(i).Value   = H2_cross_pct(i) * 100;
        sensitivity_results.H2_Crossover(i).Time_hr = t_out / 3600;
        sensitivity_results.H2_Crossover(i).State   = y_out;
        fprintf('  Finished Crossover = %d %%\n', H2_cross_pct(i) * 100);
    end

    %% 6. Combined Temperature x Fe Grid (for heatmap; see audit note above)
    disp('Running combined Temperature x Fe grid for heatmap...');
    HF_grid = zeros(length(T_range), length(Fe_range));
    for iT = 1:length(T_range)
        for iFe = 1:length(Fe_range)
            op = op_base;
            y0 = y0_base;
            op.Temperature = T_range(iT) + 273.15;
            y0(1) = Fe_range(iFe) * p.ppm_to_mol_m3;

            [~, y_out] = solve_stiff_ode(@(t, y) ode_system(t, y, kinetics, op, switches, p), t_span, y0, options);
            HF_grid(iT, iFe) = y_out(end, 9); % final HF concentration
        end
    end
    sensitivity_results.Grid.T_range  = T_range;
    sensitivity_results.Grid.Fe_range = Fe_range;
    sensitivity_results.Grid.HF_final = HF_grid;
    fprintf('  Finished %dx%d Temperature-Fe grid\n', length(T_range), length(Fe_range));

    disp('Sensitivity loops complete. Results saved in structure.');
end
