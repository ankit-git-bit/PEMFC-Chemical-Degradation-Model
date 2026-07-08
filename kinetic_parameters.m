function kinetics = kinetic_parameters()
    % KINETIC_PARAMETERS.M

    
    %% Iron Reactions (R1 - R5)
    kinetics.R1.A         = 105000;
    kinetics.R1.Ea        = 35400;
    kinetics.R1.units     = 'm^3/(mol s)';
    kinetics.R1.reference = 'Frühwirt et al. (2020), Table 1';

    kinetics.R2.A         = 8.43e15;
    kinetics.R2.Ea        = 126000;
    kinetics.R2.units     = 'm^3/(mol s)';
    kinetics.R2.reference = 'Frühwirt et al. (2020), Table 1';

    kinetics.R3.A         = 13700000;
    kinetics.R3.Ea        = 19000;
    kinetics.R3.units     = 'm^3/(mol s)';
    kinetics.R3.reference = 'Frühwirt et al. (2020), Table 1';

    kinetics.R4.A         = 2.74e10;
    kinetics.R4.Ea        = 42000;
    kinetics.R4.units     = 'm^3/(mol s)';
    kinetics.R4.reference = 'Frühwirt et al. (2020), Table 1';

    kinetics.R5.A         = 49000000;
    kinetics.R5.Ea        = 33000;
    kinetics.R5.units     = 'm^3/(mol s)';
    kinetics.R5.reference = 'Frühwirt et al. (2020), Table 1';

    %% H2O2 Decomposition (R6)
    kinetics.R6.A         = 1.0e13;
    kinetics.R6.Ea        = 201000;
    kinetics.R6.units     = 's^-1';
    kinetics.R6.reference = 'Frühwirt et al. (2020), Table 1';

    %% Radical Reactions (R7 - R13)
    kinetics.R7.A         = 8430000;
    kinetics.R7.Ea        = 14000;
    kinetics.R7.units     = 'm^3/(mol s)';
    kinetics.R7.reference = 'Frühwirt et al. (2020), Table 1';

    kinetics.R8.A         = 2710;
    kinetics.R8.Ea        = 33500;
    kinetics.R8.units     = 'm^3/(mol s)';
    kinetics.R8.reference = 'Frühwirt et al. (2020), Table 1';

    kinetics.R9.A         = 3700000;
    kinetics.R9.Ea        = 20600;
    kinetics.R9.units     = 'm^3/(mol s)';
    kinetics.R9.reference = 'Frühwirt et al. (2020), Table 1';

    kinetics.R10.A        = 13300000;
    kinetics.R10.Ea       = 8000;
    kinetics.R10.units    = 'm^3/(mol s)';
    kinetics.R10.reference= 'Frühwirt et al. (2020), Table 1';

    kinetics.R11.A        = 3.39e9;
    kinetics.R11.Ea       = 14200;
    kinetics.R11.units    = 'm^3/(mol s)';
    kinetics.R11.reference= 'Frühwirt et al. (2020), Table 1';

    kinetics.R12.A        = 91400000;
    kinetics.R12.Ea       = 19200;
    kinetics.R12.units    = 'm^3/(mol s)';
    kinetics.R12.reference= 'Frühwirt et al. (2020), Table 1';

    kinetics.R13.A        = 1.37e9;
    kinetics.R13.Ea       = 10300;
    kinetics.R13.units    = 'm^3/(mol s)';
    kinetics.R13.reference= 'Frühwirt et al. (2020), Table 1';

    %% Membrane Degradation (R14 - R16)
    kinetics.R14.A        = 6.8e15;
    kinetics.R14.Ea       = 70000;
    kinetics.R14.units    = 'm^3/(mol s)';
    kinetics.R14.reference= 'Frühwirt et al. (2020), Table 1';

    kinetics.R15.A        = 5.51e16;
    kinetics.R15.Ea       = 70000;
    kinetics.R15.units    = 'm^3/(mol s)';
    kinetics.R15.reference= 'Frühwirt et al. (2020), Table 1';

    kinetics.R16.A        = 1.56e17;
    kinetics.R16.Ea       = 70000;
    kinetics.R16.units    = 'm^3/(mol s)';
    kinetics.R16.reference= 'Frühwirt et al. (2020), Table 1';

    %% Backbone Unzipping (R17 - R23)
    kinetics.R17_23.A         = 1.84e15;
    kinetics.R17_23.Ea        = 70000;
    kinetics.R17_23.units     = 'm^3/(mol s)';
    kinetics.R17_23.reference = 'Frühwirt et al. (2020), Table 1';
end