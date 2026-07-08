function results = mechanism_ranking()
    % MECHANISM_RANKING.M
    % Loops through 5 mechanisms, disables them one by one, runs the ODE,
    % measures key metrics (Lifetime, HF, FER, SC), and outputs a Tornado chart.
   

    %% 1. Initialization
    p        = parameters();
    kinetics = kinetic_parameters();
    op       = operating_conditions();

    mechs = {'baseline', 'peroxide', 'fenton', 'sidechain', 'unzipping', 'property'};
    num_runs = length(mechs);

    m_Lifetime = zeros(num_runs, 1);
    m_HF       = zeros(num_runs, 1);
    m_FER      = zeros(num_runs, 1);
    m_SC       = zeros(num_runs, 1);

    options = odeset('RelTol', p.rel_tol, 'AbsTol', p.abs_tol_vec);
    t_span = [0, p.t_final];

    y0 = zeros(18, 1);
    y0(1) = p.Fe2_0;       y0(2) = p.Fe3_0;
    y0(3) = p.OH_0;        y0(4) = p.OOH_0;      y0(5) = p.H_0;
    y0(6) = p.SC_SO3H_0;   y0(7) = p.SC_O_0;     y0(8) = p.BB_O_0;
    y0(9) = p.HF_0;        y0(10) = p.CO2_0;
    y0(11) = p.CF2_7_0;    y0(12) = p.CF2_6_0;   y0(13) = p.CF2_5_0;
    y0(14) = p.CF2_4_0;    y0(15) = p.CF2_3_0;   y0(16) = p.CF2_2_0;
    y0(17) = p.CF2_1_0;    y0(18) = p.HOCF2CF2SO3H_0;

    disp('Starting mechanism ranking loop...');

    %% 2. Loop Through Mechanisms
    for i = 1:num_runs
        current_run = mechs{i};
        fprintf('Running scenario: %s disabled...\n', current_run);

        switches.peroxide  = true;
        switches.fenton    = true;
        switches.sidechain = true;
        switches.unzipping = true;
        switches.property  = true;

        if i > 1
            switches.(current_run) = false;
        end

        [t_out, y_out] = solve_stiff_ode(@(t, y) ode_system(t, y, kinetics, op, switches, p), t_span, y0, options);

        SC_final = y_out(end, 6);
        m_SC(i) = SC_final;

        HF_final = y_out(end, 9);
        m_HF(i) = HF_final;

        SC_threshold = 0.01 * p.SC_SO3H_0;
        idx_fail = find(y_out(:, 6) <= SC_threshold, 1);
        if isempty(idx_fail)
            lifetime_s = t_out(end);
        else
            lifetime_s = t_out(idx_fail);
        end
        m_Lifetime(i) = lifetime_s / 3600; % Convert to hours

        m_FER(i) = HF_final / m_Lifetime(i);
    end

    %% 3. Store Results in Struct
    results.Mechanisms = mechs(2:end);
    results.Baseline.Lifetime = m_Lifetime(1);
    results.Baseline.HF       = m_HF(1);
    results.Baseline.FER      = m_FER(1);
    results.Baseline.SC       = m_SC(1);
    results.All.Mechanisms    = mechs;
    results.All.Lifetime      = m_Lifetime;
    results.All.HF            = m_HF;
    results.All.FER           = m_FER;
    results.All.SC            = m_SC;

    % Calculate % change from baseline for the Tornado chart
    % Guard against a zero baseline (possible if e.g. HF_final(1) == 0)
    % which the original code did not guard against and would emit NaN/Inf.
    if m_HF(1) ~= 0
        pct_change_HF = ((m_HF(2:end) - m_HF(1)) / m_HF(1)) * 100;
    else
        pct_change_HF = zeros(num_runs - 1, 1);
    end
    if m_Lifetime(1) ~= 0
        pct_change_LT = ((m_Lifetime(2:end) - m_Lifetime(1)) / m_Lifetime(1)) * 100;
    else
        pct_change_LT = zeros(num_runs - 1, 1);
    end
    results.pct_change_HF = pct_change_HF;
    results.pct_change_LT = pct_change_LT;

    %% 4. Output Tornado Chart
    figure('Color', 'w', 'Name', 'Mechanism Ranking: Tornado Chart', 'Position', [100, 100, 900, 400]);

    subplot(1, 2, 1);
    [~, sort_idx_hf] = sort(abs(pct_change_HF), 'ascend');
    barh(pct_change_HF(sort_idx_hf), 'FaceColor', [0.8 0.2 0.2]);
    set(gca, 'YTick', 1:5, 'YTickLabel', mechs(sort_idx_hf + 1), 'FontSize', 10);
    xlabel('% Change in Total HF Emission');
    title('Sensitivity: Total HF Accumulation');
    grid on;

    subplot(1, 2, 2);
    [~, sort_idx_lt] = sort(abs(pct_change_LT), 'ascend');
    barh(pct_change_LT(sort_idx_lt), 'FaceColor', [0.2 0.4 0.6]);
    set(gca, 'YTick', 1:5, 'YTickLabel', mechs(sort_idx_lt + 1), 'FontSize', 10);
    xlabel('% Change in Membrane Lifetime (Hours)');
    title('Sensitivity: Membrane Lifetime');
    grid on;

    safe_suptitle('Tornado Chart: Mechanism Impact Analysis');
    disp('Mechanism ranking complete. Tornado chart generated.');
end
