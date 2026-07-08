function op = operating_conditions()
    % OPERATING_CONDITIONS.M
  

    op.Temperature = 363.15;   % Temperature (K)
    op.RH          = 0.30;     % Relative Humidity (fraction)
    op.H2          = 0.010;    % Hydrogen concentration (mol/m³)
    op.O2          = 0.0075;   % Oxygen concentration (mol/m³)
    op.Voltage     = 1.0;      % Cell voltage (V)
    op.Pressure    = 2.3;      % Gas pressure (bar)

 
    op.H2O2        = 0.001;    % mol/m^3, assumed steady-state peroxide pool
end