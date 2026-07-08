function switches = mechanism_switch()
    % MECHANISM_SWITCH.M
    % Master control file to toggle individual degradation mechanisms.
    % This enables instantaneous isolation of specific pathways and sensitivity analysis.

    %% Mechanism Toggles
    switches.peroxide  = true;   % Mechanism 1: Peroxide & radical generation
    switches.sidechain = true;   % Mechanism 2: Side-chain attack and shedding
    switches.unzipping = true;   % Mechanism 3: Polymer backbone unzipping
    switches.property  = true;   % Mechanism 4: Macroscopic property evolution

    %% Targeted Disable

    switches.fenton    = true;
end