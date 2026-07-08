function generate_presentation_data()
    % GENERATE_PRESENTATION_DATA.M
    % Runs every analysis script, exports figures (PNG) and the underlying
    % numerical data (CSV/MAT) that produced them. No manually-typed values.
    %
   

    outdir = 'presentation_exports';
    datadir = fullfile(outdir, 'data');
    if ~exist(outdir, 'dir'); mkdir(outdir); end
    if ~exist(datadir, 'dir'); mkdir(datadir); end

    set(0, 'DefaultFigureVisible', 'off');

    %% 1. Species Evolution
    [t_hr_evo, y_evo] = species_evolution();
    exportgraphics_safe(gcf, fullfile(outdir, '1_Species_Evolution.png'));
    write_species_csv(fullfile(datadir, '1_species_evolution.csv'), t_hr_evo, y_evo);

    %% 2. Time-scale / Mechanism Contribution
    [t_ts, contributions] = time_scale_analysis();
    exportgraphics_safe(gcf, fullfile(outdir, '2_Mechanism_Contribution.png'));
    write_contributions_csv(fullfile(datadir, '2_time_scale_contributions.csv'), t_ts, contributions);

    %% 3. Lifetime Simulation
    history = lifetime_simulation();
    save(fullfile(datadir, '3_Lifetime_Data.mat'), 'history');
    write_lifetime_csv(fullfile(datadir, '3_lifetime_history.csv'), history);

    %% 4. Parameter Sensitivity
    sens = parameter_sensitivity();
    fig4 = figure('Color', 'w', 'Visible', 'off');
    plot_sensitivity_summary(sens);
    exportgraphics_safe(fig4, fullfile(outdir, '4_Sensitivity.png'));
    save(fullfile(datadir, '4_sensitivity_results.mat'), 'sens');

    %% 5. Mechanism Ranking (produces its own tornado figure)
    results = mechanism_ranking();
    exportgraphics_safe(gcf, fullfile(outdir, '5_Mechanism_Ranking.png'));
    write_ranking_csv(fullfile(datadir, '5_mechanism_ranking.csv'), results);

    %% 6. Interaction Network
    try
        interaction_analysis();
        exportgraphics_safe(gcf, fullfile(outdir, '6_Interaction_Network.png'));
    catch e
        warning('interaction_analysis() failed (%s) -- skipping figure 6. This is a static concept diagram, not simulation-derived data, so it does not block the rest of the pipeline.', e.message);
    end

    %% 7. Timeline (HF accumulation)
    fig7 = figure('Color', 'w', 'Visible', 'off');
    timeline(history);
    exportgraphics_safe(fig7, fullfile(outdir, '7_Timeline.png'));

    %% 8. Mechanism Impact Bar Chart (was: broken waterfall() misuse)
    fig8 = figure('Color', 'w', 'Visible', 'off');
    mechanism_impact_bar(results);
    exportgraphics_safe(fig8, fullfile(outdir, '8_Mechanism_Impact.png'));

    %% 9. Heatmap (was: dimension-mismatched 1D vectors)
    fig9 = figure('Color', 'w', 'Visible', 'off');
    heatmap_analysis(sens);
    exportgraphics_safe(fig9, fullfile(outdir, '9_Heatmap.png'));
    write_heatmap_csv(fullfile(datadir, '9_heatmap_T_Fe_HF.csv'), sens);

    %% 10. Tornado Chart (duplicate export of figure 5's data, standalone copy)
    copyfile(fullfile(outdir, '5_Mechanism_Ranking.png'), fullfile(outdir, '10_Tornado.png'));

    close all;
    disp('All visual outputs and underlying data exported to presentation_exports/');
end

function timeline(history)
    plot(history.time_hr, history.species(:, 9), 'LineWidth', 2);
    title('Degradation Timeline: HF Accumulation', 'FontWeight', 'bold');
    ylabel('HF [mol/m^3]'); xlabel('Operational Time (Hours)');
    grid on;
end

function mechanism_impact_bar(results)
    % Real, simulation-derived per-mechanism impact (% change in final HF
    % relative to the fully-enabled baseline when that mechanism is disabled).
    barh(results.pct_change_HF, 'FaceColor', [0.3 0.5 0.7]);
    set(gca, 'YTick', 1:numel(results.Mechanisms), 'YTickLabel', results.Mechanisms);
    xlabel('% Change in Total HF Emission when Mechanism Disabled');
    title('Mechanism Impact on Cumulative Fluoride Emission', 'FontWeight', 'bold');
    grid on;
end

function heatmap_analysis(sens)
    if ~isfield(sens, 'Grid')
        text(0.5, 0.5, 'No grid data available', 'HorizontalAlignment', 'center');
        return;
    end
    imagesc(sens.Grid.Fe_range, sens.Grid.T_range, sens.Grid.HF_final);
    set(gca, 'YDir', 'normal');
    colorbar;
    xlabel('Fe^{2+} Contamination (ppm)');
    ylabel('Temperature (\circC)');
    title('Sensitivity Heatmap: Final [HF] vs. Temperature and Fe Contamination', 'FontWeight', 'bold');
end

function plot_sensitivity_summary(sens)
    % Final-HF vs. each 1D swept parameter, one subplot per parameter.
    subplot(2,2,1);
    plot([sens.Temperature.Value], cellfun(@(s) s(end,9), {sens.Temperature.State}), '-o');
    xlabel('Temperature (\circC)'); ylabel('Final HF (mol/m^3)'); grid on; title('T Sensitivity');

    subplot(2,2,2);
    plot([sens.Fe.Value], cellfun(@(s) s(end,9), {sens.Fe.State}), '-o');
    xlabel('Fe^{2+} (ppm)'); ylabel('Final HF (mol/m^3)'); grid on; title('Fe Sensitivity');

    subplot(2,2,3);
    plot([sens.H2O2.Value], cellfun(@(s) s(end,9), {sens.H2O2.State}), '-o');
    xlabel('H_2O_2 (mM)'); ylabel('Final HF (mol/m^3)'); grid on; title('H_2O_2 Sensitivity');

    subplot(2,2,4);
    plot([sens.H2_Crossover.Value], cellfun(@(s) s(end,9), {sens.H2_Crossover.State}), '-o');
    xlabel('H_2 Crossover (%)'); ylabel('Final HF (mol/m^3)'); grid on; title('H_2 Crossover Sensitivity');

    safe_suptitle('Parameter Sensitivity: Final HF Concentration');
end

%% ---------- Data export helpers (CSV) ----------

function write_species_csv(path, t_hr, y)
    names = {'Fe2','Fe3','OH','OOH','H','SC_SO3H','SC_O','BB_O','HF','CO2', ...
              'CF2_7','CF2_6','CF2_5','CF2_4','CF2_3','CF2_2','CF2_1','HOCF2CF2SO3H'};
    fid = fopen(path, 'w');
    fprintf(fid, 'time_hr');
    for k = 1:numel(names); fprintf(fid, ',%s', names{k}); end
    fprintf(fid, '\n');
    for i = 1:numel(t_hr)
        fprintf(fid, '%.6f', t_hr(i));
        fprintf(fid, ',%.10e', y(i,:));
        fprintf(fid, '\n');
    end
    fclose(fid);
end

function write_contributions_csv(path, t_out, contributions)
    fid = fopen(path, 'w');
    fprintf(fid, 'time_hr');
    for k = 1:23; fprintf(fid, ',R%d', k); end
    fprintf(fid, '\n');
    t_hr = t_out / 3600;
    for i = 1:numel(t_hr)
        fprintf(fid, '%.6f', t_hr(i));
        fprintf(fid, ',%.6f', contributions(i,:));
        fprintf(fid, '\n');
    end
    fclose(fid);
end

function write_lifetime_csv(path, history)
    fid = fopen(path, 'w');
    fprintf(fid, 'time_hr,L_mem_m,sigma_S_per_m,crossover_H2,HF_mol_m3,SC_SO3H_mol_m3\n');
    for i = 1:numel(history.time_hr)
        fprintf(fid, '%d,%.10e,%.10e,%.10e,%.10e,%.10e\n', history.time_hr(i), ...
            history.L_mem(i), history.sigma(i), history.crossover_H2(i), ...
            history.species(i,9), history.species(i,6));
    end
    fclose(fid);
end

function write_ranking_csv(path, results)
    fid = fopen(path, 'w');
    fprintf(fid, 'scenario,Lifetime_hr,HF_final_mol_m3,FER,SC_final_mol_m3\n');
    for i = 1:numel(results.All.Mechanisms)
        fprintf(fid, '%s,%.6f,%.10e,%.10e,%.10e\n', results.All.Mechanisms{i}, ...
            results.All.Lifetime(i), results.All.HF(i), results.All.FER(i), results.All.SC(i));
    end
    fclose(fid);
end

function write_heatmap_csv(path, sens)
    if ~isfield(sens, 'Grid'); return; end
    fid = fopen(path, 'w');
    fprintf(fid, 'Temperature_C');
    for k = 1:numel(sens.Grid.Fe_range)
        fprintf(fid, ',Fe_%dppm', sens.Grid.Fe_range(k));
    end
    fprintf(fid, '\n');
    for iT = 1:numel(sens.Grid.T_range)
        fprintf(fid, '%d', sens.Grid.T_range(iT));
        fprintf(fid, ',%.10e', sens.Grid.HF_final(iT, :));
        fprintf(fid, '\n');
    end
    fclose(fid);
end

function exportgraphics_safe(fig, path)
    % exportgraphics is MATLAB R2020a+; saveas(...,'png') works on both
    % MATLAB and Octave, so use that as the portable path and rely on the
    % figure's own resolution/renderer settings.
    try
        set(fig, 'PaperPositionMode', 'auto');
        saveas(fig, path);
    catch e
        warning('Failed to save %s: %s', path, e.message);
    end
end
