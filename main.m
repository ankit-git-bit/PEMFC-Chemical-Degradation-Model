function main()
    % MAIN.M
    % Single entry point for the PEMFC chemical degradation project.
   

    fprintf('=====================================================\n');
    fprintf(' PEMFC Chemical Degradation Model — Full Run\n');
    fprintf('=====================================================\n\n');

    t_start = tic;
    generate_presentation_data();
    fprintf('\nPipeline finished in %.1f s\n\n', toc(t_start));

    %% Physical-realism checks on the lifetime simulation output
    fprintf('--- Physical realism checks (lifetime_simulation output) ---\n');
    d = load('presentation_exports/data/3_Lifetime_Data.mat');
    history = d.history;

    any_nan = any(isnan(history.species(:)));
    any_inf = any(isinf(history.species(:)));
    any_neg = any(history.species(:) < -1e-9);
    sc = history.species(:, 6);
    hf = history.species(:, 9);
    co2 = history.species(:, 10);

    sc_monotonic_nonincreasing = all(diff(sc) <= 1e-6 * max(sc(1),1));
    hf_monotonic_nondecreasing = all(diff(hf) >= -1e-9);
    co2_monotonic_nondecreasing = all(diff(co2) >= -1e-9);

    fprintf('  NaN present:                  %s\n', fail_if_true(any_nan));
    fprintf('  Inf present:                  %s\n', fail_if_true(any_inf));
    fprintf('  Negative concentration:       %s\n', fail_if_true(any_neg));
    fprintf('  SC_SO3H monotonically decays:  %s (%.4f -> %.4f mol/m3)\n', ...
        ok_if_true(sc_monotonic_nonincreasing), sc(1), sc(end));
    fprintf('  HF monotonically accumulates:  %s (%.6e -> %.6e mol/m3)\n', ...
        ok_if_true(hf_monotonic_nondecreasing), hf(1), hf(end));
    fprintf('  CO2 monotonically accumulates: %s (%.6e -> %.6e mol/m3)\n', ...
        ok_if_true(co2_monotonic_nondecreasing), co2(1), co2(end));

    all_pass = ~any_nan && ~any_inf && ~any_neg && sc_monotonic_nonincreasing ...
        && hf_monotonic_nondecreasing && co2_monotonic_nondecreasing;

    fprintf('\n');
    if all_pass
        fprintf('RESULT: model produces physically plausible degradation over the simulated window.\n');
    else
        fprintf('RESULT: one or more physical-realism checks FAILED. Do not treat downstream figures/tables as validated.\n');
    end
    fprintf('=====================================================\n');
end

function s = fail_if_true(bad_condition_present)
    if bad_condition_present; s = 'FAIL'; else; s = 'ok'; end
end

function s = ok_if_true(good_condition_true)
    if good_condition_true; s = 'ok'; else; s = 'FAIL'; end
end
