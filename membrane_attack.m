function d_mech2 = membrane_attack(rates)
    % MEMBRANE_ATTACK.M
    % Mechanism 2: Initial membrane attack and side-chain cleavage[cite: 5].
    % Uses ONLY reaction rates R14, R15, and R16.
    % Outputs the partial derivatives for the side chain (SC), 
    % side chain radical (SCO), and backbone radical (BBO).

    %% Membrane Degradation (Side-chain and Backbone Cleavage)[cite: 5]
    d_mech2.SC  = -rates.R14;
    d_mech2.SCO =  rates.R14 - rates.R15;
    d_mech2.BBO =  rates.R15 - rates.R16;
end