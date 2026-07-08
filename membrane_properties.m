function props = membrane_properties(species, p, op, props_0)
    % MEMBRANE_PROPERTIES.M
    % Mechanism 4: Macroscopic property evolution linking chemical degradation 
    % to physical membrane properties[cite: 1, 2].
    % 
    % Sequence: SC loss -> IEC -> Conductivity -> Hydrogen Crossover.
    % No ODEs are solved in this file.

    %% 1. IEC / Acid Group Concentration[cite: 2]
    % The concentration of acid groups is directly proportional to the remaining 
    % side-chain sulfonic acid groups (SC_SO3H).
    acid_fraction = species.SC_SO3H / p.SC_SO3H_0;
    props.IEC_fraction = acid_fraction;

    %% 2. Proton Conductivity[cite: 2]
    % Based on the percolation theory approach adapted for ion-exchange materials,
    % the relative change in conductivity relates to the acid group concentration.
    % tau is the percolation exponent (typically 1.4 to 1.6)[cite: 2].
    tau = 1.4; 
    props.sigma = props_0.sigma_0 * (acid_fraction)^(1/tau);

    %% 3. Membrane Thinning (Mass Loss)[cite: 1]
    % Membrane thickness decreases as side chains and backbone CF2 groups are lost[cite: 1].
    % We approximate the remaining mass fraction based on the surviving CF2 and SC groups.
    current_CF2_sum = species.CF2_7 + species.CF2_6 + species.CF2_5 + ...
                      species.CF2_4 + species.CF2_3 + species.CF2_2 + species.CF2_1 + ...
                      p.CF2_backbone_0; % Assuming un-tracked deep backbone remains constant
                      
    mass_fraction = (species.SC_SO3H + current_CF2_sum) / (p.SC_SO3H_0 + p.CF2_total_0);
    
    % Prevent unphysical zero or negative thickness
    mass_fraction = max(mass_fraction, 0.1); 
    props.L_mem = p.delta_membrane_0 * mass_fraction;

    %% 4. Hydrogen Crossover[cite: 2]
    % The gas crossover rate depends on temperature, relative humidity, pressure, 
    % and the inverse natural logarithm of the membrane thickness (L_mem in um)[cite: 2].
    
    % Convert thickness to micrometers for the empirical correlation
    L_mem_um = props.L_mem * 1e6; 
    
    % Empirical coefficients for crossover flux from Baik et al. (used in Karpenko-Jereb)[cite: 2]
    a0 = -2.6492;
    a1 = 0.0180;
    a2 = 0.0036;
    a3 = 0.5992;
    a4 = 10.840;
    
    % Temperature in Celsius, RH in %, Pressure in bar[cite: 2]
    T_C = op.Temperature - 273.15;
    RH_pct = op.RH * 100;
    
    % Calculate relative crossover flux J_H2
    % (Outputs a relative modifier or baseline flux; absolute scaling depends on units)
    flux_H2 = a0 + (a1 * T_C) + (a2 * RH_pct) + (a3 * op.Pressure) + (a4 / log(L_mem_um));
    
    % Ensure crossover doesn't drop below baseline due to empirical fit limits
    props.crossover_H2 = max(flux_H2, 0); 
end