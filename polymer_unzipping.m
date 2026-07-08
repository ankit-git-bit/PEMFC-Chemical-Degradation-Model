function d_mech3 = polymer_unzipping(rates)
    % POLYMER_UNZIPPING.M
    % Mechanism 3: Backbone unzipping sequence[cite: 5].
    % Uses ONLY reaction rates R17 to R23.
    % Outputs the partial derivatives for HF, CO2, and the CF2 chain sequence.

    %% 1. Cumulative Degradation Products (Mechanism 3 contributions only)[cite: 5]
    % Note: HF and CO2 are also produced in Mechanism 2 (R15, R16)
    d_mech3.HF  = 2 * (rates.R17 + rates.R18 + rates.R19 + rates.R20 ...
                     + rates.R21 + rates.R22 + rates.R23);
                 
    d_mech3.CO2 = rates.R17 + rates.R18 + rates.R19 + rates.R20 ...
                + rates.R21 + rates.R22 + rates.R23;

    %% 2. CF2 Chain Unzipping Cascade[cite: 5]
    % Note: CF2_7 formation from R16 is handled in Mechanism 2.
    % This section maps the consumption and propagation down the chain.
    d_mech3.CF2_7 = -rates.R17;
    d_mech3.CF2_6 =  rates.R17 - rates.R18;
    d_mech3.CF2_5 =  rates.R18 - rates.R19;
    d_mech3.CF2_4 =  rates.R19 - rates.R20;
    d_mech3.CF2_3 =  rates.R20 - rates.R21;
    d_mech3.CF2_2 =  rates.R21 - rates.R22;
    d_mech3.CF2_1 =  rates.R22 - rates.R23;
end