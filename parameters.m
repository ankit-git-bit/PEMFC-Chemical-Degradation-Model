function p = parameters()

    %% 1. PHYSICAL CONSTANTS
    p.R = 8.314462618;             % Gas constant (J/mol/K)
    p.F = 96485.33212;             % Faraday constant (C/mol)
    p.Na = 6.02214076e23;          % Avogadro's number (1/mol)
    p.kB = 1.380649e-23;           % Boltzmann constant (J/K)

    %% 2. OPERATING CONDITIONS
    p.T = 363.15;                  % Temperature (K)
    p.RH = 0.30;                   % Relative Humidity (fraction)
    p.pressure = 2.3;              % Pressure (bar)
    p.voltage = 1.0;               % Cell voltage (V)

    %% 3. MEMBRANE PROPERTIES
    p.EW = 1100;                   % Equivalent weight (g/mol)
    p.rho_dry = 1980;              % Dry density (kg/m³)
    p.delta_membrane_0 = 50e-6;    % Initial thickness (m)
    p.A_membrane = 25e-4;          % Active area (m²)

    %% 4. FIXED CHARGE & CF2 GROUPS
    p.nu = 1800;                   % mol/m³ (rho_dry/EW)
    p.SC_SO3H_0 = 1800;            % Initial side chain sulfonic acid (mol/m³)
    p.CF2_groups_per_SC = 13;      % Groups per side chain
    p.CF2_total_0 = 23400;         % Total CF2 groups (mol/m³)
    p.CF2_7_0 = 1800;              % Unzipping position 7 (mol/m³)
    p.CF2_6_0 = 1800;              % Unzipping position 6 (mol/m³)
    p.CF2_5_0 = 1800;              % Unzipping position 5 (mol/m³)
    p.CF2_4_0 = 1800;              % Unzipping position 4 (mol/m³)
    p.CF2_3_0 = 1800;              % Unzipping position 3 (mol/m³)
    p.CF2_2_0 = 1800;              % Unzipping position 2 (mol/m³)
    p.CF2_1_0 = 1800;              % Unzipping position 1 (mol/m³)
    p.CF2_backbone_0 = 10800;      % Positions 8-13 (mol/m³)

    %% 5. WEAK END GROUPS
    p.carboxyl_0 = 1170;           % Initial carboxyl groups (mol/m³)
    p.wpe_0 = 1170;                % Initial weak polymer end groups (mol/m³)

    %% 6. INITIAL SPECIES CONCENTRATIONS
    p.ppm_to_mol_m3 = 17.9;        % Conversion factor
    p.Fe2_0 = 89.5;                % Initial Fe2+ concentration at 5 ppm (mol/m³)
    p.Fe3_0 = 0;                   % Initial Fe3+ (mol/m³)
    p.OH_0 = 1e-18;                % Initial OH radical (mol/m³)
    p.OOH_0 = 1e-18;               % Initial OOH radical (mol/m³)
    p.H_0 = 1e-18;                 % Initial H radical (mol/m³)
    p.HF_0 = 0;                    % Initial HF (mol/m³)
    p.CO2_0 = 0;                   % Initial CO2 (mol/m³)
    p.HOCF2CF2SO3H_0 = 0;          % Initial fragmented side chain (mol/m³)
    p.SC_O_0 = 0;                  % Initial side chain radical (mol/m³)
    p.BB_O_0 = 0;                  % Initial backbone radical (mol/m³)

    %% 7. HENRY CONSTANTS
    p.Henry_H2 = 1.21e8;           % Henry constant for H2 (Pa)
    p.Henry_O2 = 5.14e8;           % Henry constant for O2 (Pa)
    p.Henry_N2 = 5.14e8;           % Henry constant for N2 (Pa)

    %% 8. GAS DIFFUSION COEFFICIENTS
    p.D_H2 = 2.09e-10;             % Diffusion coeff H2 (m²/s)
    p.D_O2 = 9.73e-11;             % Diffusion coeff O2 (m²/s)
    p.D_N2 = 9.73e-11;             % Diffusion coeff N2 (m²/s)

    %% 9. REACTION RATE CONSTANTS (Pre-exponential factors & Activation Energies)
    p.k_R1_A = 105000;             % m³/mol/s
    p.k_R1_Ea = 35400;             % J/mol
    p.k_R2_A = 8.43e15;
    p.k_R2_Ea = 126000;
    p.k_R3_A = 13700000;
    p.k_R3_Ea = 19000;
    p.k_R4_A = 2.74e10;
    p.k_R4_Ea = 42000;
    p.k_R5_A = 49000000;
    p.k_R5_Ea = 33000;
    p.k_R6_A = 1.0e13;             % s^-1
    p.k_R6_Ea = 201000;
    p.k_R7_A = 8430000;
    p.k_R7_Ea = 14000;
    p.k_R8_A = 2710;
    p.k_R8_Ea = 33500;
    p.k_R9_A = 3700000;
    p.k_R9_Ea = 20600;
    p.k_R10_A = 13300000;
    p.k_R10_Ea = 8000;
    p.k_R11_A = 3.39e9;
    p.k_R11_Ea = 14200;
    p.k_R12_A = 91400000;
    p.k_R12_Ea = 19200;
    p.k_R13_A = 1.37e9;
    p.k_R13_Ea = 10300;
    p.k_R14_A = 6.8e15;
    p.k_R14_Ea = 70000;
    p.k_R15_A = 5.51e16;
    p.k_R15_Ea = 70000;
    p.k_R16_A = 1.56e17;
    p.k_R16_Ea = 70000;
    p.k_R17_23_A = 1.84e15;
    p.k_R17_23_Ea = 70000;

    %% 10. CROSSOVER PERMEABILITY
    p.permeability_H2 = 1.0e-12;   % mol/(m·s·Pa)
    p.permeability_O2 = 5.0e-13;   % mol/(m·s·Pa)

    %% 11. SOLVER SETTINGS
    p.rel_tol = 1e-6;
    p.abs_tol = 1e-14;             % retained for reference / legacy calls only
    
    p.abs_tol_vec = [1e-6; 1e-6; 1e-12; 1e-12; 1e-12; ...
                      1e-6; 1e-12; 1e-12; 1e-12; 1e-12; ...
                      1e-6; 1e-6; 1e-6; 1e-6; 1e-6; 1e-6; 1e-6; ...
                      1e-12];
    p.max_step = 3600;             % Maximum time step (s)
    p.n_points = 10000;            % Target data points
    p.t_final = 2592000;           % 30 days in seconds
end