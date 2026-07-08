function rates = reaction_rates(species, T, kinetics, op)
    % REACTION_RATES.M
   

    R_gas = 8.314462618; % Gas constant (J/mol/K)

    %% 1. Calculate Arrhenius Rate Constants (k)
    k1  = kinetics.R1.A  * exp(-kinetics.R1.Ea / (R_gas * T));
    k2  = kinetics.R2.A  * exp(-kinetics.R2.Ea / (R_gas * T));
    k3  = kinetics.R3.A  * exp(-kinetics.R3.Ea / (R_gas * T));
    k4  = kinetics.R4.A  * exp(-kinetics.R4.Ea / (R_gas * T));
    k5  = kinetics.R5.A  * exp(-kinetics.R5.Ea / (R_gas * T));
    k6  = kinetics.R6.A  * exp(-kinetics.R6.Ea / (R_gas * T));
    k7  = kinetics.R7.A  * exp(-kinetics.R7.Ea / (R_gas * T));
    k8  = kinetics.R8.A  * exp(-kinetics.R8.Ea / (R_gas * T));
    k9  = kinetics.R9.A  * exp(-kinetics.R9.Ea / (R_gas * T));
    k10 = kinetics.R10.A * exp(-kinetics.R10.Ea / (R_gas * T));
    k11 = kinetics.R11.A * exp(-kinetics.R11.Ea / (R_gas * T));
    k12 = kinetics.R12.A * exp(-kinetics.R12.Ea / (R_gas * T));
    k13 = kinetics.R13.A * exp(-kinetics.R13.Ea / (R_gas * T));
    k14 = kinetics.R14.A * exp(-kinetics.R14.Ea / (R_gas * T));
    k15 = kinetics.R15.A * exp(-kinetics.R15.Ea / (R_gas * T));
    k16 = kinetics.R16.A * exp(-kinetics.R16.Ea / (R_gas * T));
    k17_23 = kinetics.R17_23.A * exp(-kinetics.R17_23.Ea / (R_gas * T));

    %% 2. Calculate Reaction Rates (R1 to R23)[cite: 5]
    
    % Iron Reactions
    rates.R1  = k1 * species.Fe2 * species.H2O2;
    rates.R2  = k2 * species.Fe3 * species.H2O2;
    rates.R3  = k3 * species.Fe2 * species.OH;
    rates.R4  = k4 * species.Fe2 * species.OOH;
    rates.R5  = k5 * species.Fe3 * species.OOH;

    % H2O2 Decomposition
    rates.R6  = k6 * species.H2O2;

    % Radical Reactions
    rates.R7  = k7 * species.OH * species.H2O2;
    rates.R8  = k8 * species.OOH * species.H2O2;
    rates.R9  = k9 * (species.OOH)^2;
    rates.R10 = k10 * (species.OH)^2;
    rates.R11 = k11 * species.OOH * species.OH;
    rates.R12 = k12 * species.OH * op.H2;
    rates.R13 = k13 * species.H * op.O2;

    % Membrane Degradation (Side-chain and Backbone Cleavage)
    rates.R14 = k14 * species.SC_SO3H * species.OH;
    rates.R15 = k15 * species.SC_O * species.OH;
    rates.R16 = k16 * species.BB_O * species.OH;

    % Backbone Unzipping Sequence (n = 7 down to 1)
    rates.R17 = k17_23 * species.CF2_7 * species.OH;
    rates.R18 = k17_23 * species.CF2_6 * species.OH;
    rates.R19 = k17_23 * species.CF2_5 * species.OH;
    rates.R20 = k17_23 * species.CF2_4 * species.OH;
    rates.R21 = k17_23 * species.CF2_3 * species.OH;
    rates.R22 = k17_23 * species.CF2_2 * species.OH;
    rates.R23 = k17_23 * species.CF2_1 * species.OH;
end