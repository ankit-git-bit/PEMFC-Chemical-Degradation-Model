function dydt = ode_system(t, y, kinetics, op, switches, p)
    % ODE_SYSTEM.M
    % Canonical system of ODEs for the PEMFC chemical degradation model.
    % Maps pre-calculated reaction rates (reaction_rates.m) to state
    % derivatives. Never calculates Arrhenius constants itself.
   

    %% 1. Unpack State Vector (y) into Species Struct
    species.Fe2          = y(1);
    species.Fe3          = y(2);
    species.OH           = y(3);
    species.OOH          = y(4);
    species.H            = y(5);
    species.SC_SO3H      = y(6);
    species.SC_O         = y(7);
    species.BB_O         = y(8);
    species.HF           = y(9);
    species.CO2          = y(10);
    species.CF2_7        = y(11);
    species.CF2_6        = y(12);
    species.CF2_5        = y(13);
    species.CF2_4        = y(14);
    species.CF2_3        = y(15);
    species.CF2_2        = y(16);
    species.CF2_1        = y(17);
    species.HOCF2CF2SO3H = y(18);

    
    species.H2O2 = op.H2O2;

    %% 2. Apply macroscopic property -> crossover feedback (Mechanism 4)
    
    if nargin >= 6 && isfield(switches, 'property') && switches.property && ~isempty(p)
        props_0.sigma_0 = 10.0; % Base conductivity (S/m), matches original file

        % Baseline (t=0) properties, purely a function of p -- cheap, no
        % state dependency, safe to recompute every call.
        species_0.SC_SO3H = p.SC_SO3H_0;
        species_0.CF2_7 = p.CF2_7_0; species_0.CF2_6 = p.CF2_6_0; species_0.CF2_5 = p.CF2_5_0;
        species_0.CF2_4 = p.CF2_4_0; species_0.CF2_3 = p.CF2_3_0; species_0.CF2_2 = p.CF2_2_0;
        species_0.CF2_1 = p.CF2_1_0;
        props_baseline = membrane_properties(species_0, p, op, props_0);

        % Current-state properties
        props_current = membrane_properties(species, p, op, props_0);

        if props_baseline.crossover_H2 > 0
            crossover_ratio = props_current.crossover_H2 / props_baseline.crossover_H2;
            op.H2 = op.H2 * crossover_ratio;
        end
    end

    %% 3. Fetch Reaction Rates
    % All Arrhenius and kinetic calculations are strictly isolated in reaction_rates.m
    rates = reaction_rates(species, op.Temperature, kinetics, op);

    %% 4. Apply Mechanism Switches
    if isfield(switches, 'peroxide') && ~switches.peroxide
        % Disable radical propagation/recombination network (R6-R13)
        rates.R6 = 0; rates.R7 = 0; rates.R8 = 0; rates.R9 = 0;
        rates.R10 = 0; rates.R11 = 0; rates.R12 = 0; rates.R13 = 0;
    end
    if isfield(switches, 'fenton') && ~switches.fenton
        % Disable Fenton catalysis (R1 to R5)
        rates.R1 = 0; rates.R2 = 0; rates.R3 = 0; rates.R4 = 0; rates.R5 = 0;
    end
    if isfield(switches, 'sidechain') && ~switches.sidechain
        rates.R14 = 0; rates.R15 = 0; rates.R16 = 0;
    end
    if isfield(switches, 'unzipping') && ~switches.unzipping
        rates.R17 = 0; rates.R18 = 0; rates.R19 = 0; rates.R20 = 0;
        rates.R21 = 0; rates.R22 = 0; rates.R23 = 0;
    end

    %% 5. Construct ODE System (dydt) using ONLY Reaction Rates
    dydt = zeros(18, 1);

    % Iron Redox Cycle
    dydt(1)  = -rates.R1 + rates.R2 - rates.R3 - rates.R4 + rates.R5;              % d[Fe2+]/dt
    dydt(2)  =  rates.R1 - rates.R2 + rates.R3 + rates.R4 - rates.R5;              % d[Fe3+]/dt

    % Radicals
    dydt(3)  =  rates.R1 + 2*rates.R6 - rates.R3 - rates.R7 + rates.R8 ...
               - 2*rates.R10 - rates.R11 - rates.R12 - rates.R14 - 3*rates.R15 ...
               - rates.R16 - 2*(rates.R17 + rates.R18 + rates.R19 + rates.R20 ...
               + rates.R21 + rates.R22 + rates.R23);                               % d[OH]/dt
    dydt(4)  =  rates.R2 - rates.R4 - rates.R5 + rates.R7 - rates.R8 ...
               - 2*rates.R9 - rates.R11 + rates.R13;                               % d[OOH]/dt
    dydt(5)  =  rates.R12 - rates.R13;                                             % d[H]/dt

    % Ionomer Side-Chain Degradation
    dydt(6)  = -rates.R14;                                                         % d[SC-SO3H]/dt
    dydt(7)  =  rates.R14 - rates.R15;                                             % d[SC-O]/dt
    dydt(8)  =  rates.R15 - rates.R16;                                             % d[BB-O]/dt

    % Cumulative Degradation Products
    dydt(9)  =  6*rates.R15 + 3*rates.R16 + 2*(rates.R17 + rates.R18 ...
               + rates.R19 + rates.R20 + rates.R21 + rates.R22 + rates.R23);       % d[HF]/dt
    dydt(10) =  3*rates.R15 + rates.R17 + rates.R18 + rates.R19 ...
               + rates.R20 + rates.R21 + rates.R22 + rates.R23;                    % d[CO2]/dt
    dydt(18) =  rates.R14;                                                         % d[HOCF2CF2SO3H]/dt

    % Backbone Unzipping Cascade
    dydt(11) =  2*rates.R16 - rates.R17;                                           % d[CF2_7]/dt
    dydt(12) =  rates.R17 - rates.R18;                                             % d[CF2_6]/dt
    dydt(13) =  rates.R18 - rates.R19;                                             % d[CF2_5]/dt
    dydt(14) =  rates.R19 - rates.R20;                                             % d[CF2_4]/dt
    dydt(15) =  rates.R20 - rates.R21;                                             % d[CF2_3]/dt
    dydt(16) =  rates.R21 - rates.R22;                                             % d[CF2_2]/dt
    dydt(17) =  rates.R22 - rates.R23;                                             % d[CF2_1]/dt
end
