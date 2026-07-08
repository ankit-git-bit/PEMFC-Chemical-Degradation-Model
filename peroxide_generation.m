function d_mech1 = peroxide_generation(rates)
    % PEROXIDE_GENERATION.M
    % Mechanism 1: Radical and peroxide generation via Fenton chemistry 
    % and related radical recombination/propagation reactions[cite: 5].
    % Uses ONLY reaction rates R1 to R13.
    % Outputs the partial derivatives for OH, OOH, H, Fe2+, and Fe3+.

    %% 1. Iron Redox Cycle[cite: 5]
    d_mech1.Fe2 = -rates.R1 + rates.R2 - rates.R3 - rates.R4 + rates.R5;
    d_mech1.Fe3 =  rates.R1 - rates.R2 + rates.R3 + rates.R4 - rates.R5;

    %% 2. Radical Generation and Consumption (Mechanism 1 contributions only)[cite: 5]
    d_mech1.OH  =  rates.R1 + 2*rates.R6 - rates.R3 - rates.R7 + rates.R8 ...
                  - 2*rates.R10 - rates.R11 - rates.R12;

    d_mech1.OOH =  rates.R2 - rates.R4 - rates.R5 + rates.R7 - rates.R8 ...
                  - 2*rates.R9 - rates.R11 + rates.R13;

    d_mech1.H   =  rates.R12 - rates.R13;
end