function [t_out, y_out] = solve_stiff_ode(odefun, tspan, y0, options)
    % SOLVE_STIFF_ODE.M
    

    is_octave = (exist('OCTAVE_VERSION', 'builtin') ~= 0);

    try
        [t_out, y_out] = ode15s(odefun, tspan, y0, options);
        return;
    catch e
        if ~is_octave
            rethrow(e); % on real MATLAB, do not silently mask a solver failure
        end
        warning('solve_stiff_ode:ode15sFailed', ...
            'ode15s failed under Octave (%s); falling back to lsode for this call.', e.message);
    end

    % ---- lsode fallback (Octave only) ----
    if numel(tspan) <= 2
        t_end = tspan(end);
        if t_end <= 0
            t_out = tspan(:);
            y_out = y0(:)';
            return;
        end
        % Log-spaced points capture the fast initial transient and the slow
        % long-term drift without needing an enormous uniform grid.
        n_pts = 300;
        t_late = logspace(log10(max(t_end * 1e-9, 1e-6)), log10(t_end), n_pts - 1);
        t_req = unique([0, t_late, t_end]);
    else
        t_req = tspan(:)';
        if t_req(1) ~= 0 && tspan(1) == 0
            t_req = [0, t_req];
        end
    end

    lsode_fcn = @(y, t) odefun(t, y);

    lsode_options('absolute tolerance', 1e-9);
    lsode_options('relative tolerance', 1e-6);

    y_out = lsode(lsode_fcn, y0(:), t_req(:));
    t_out = t_req(:);
end
