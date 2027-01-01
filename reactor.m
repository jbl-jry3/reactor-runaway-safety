function dydt = reactor(~, y, Tc, UA)
% Rate of change of concentration and temperature in a jacketed batch reactor.
%   y(1) = concentration of A, mol/m3      Tc = coolant temperature, K
%   y(2) = reactor temperature, K          UA = cooling strength, W/m3K
    C = y(1);
    T = y(2);

    k0 = 8.7e7;      % rate constant at infinite temperature, 1/s
    Ea = 80000;      % activation energy, J/mol
    R = 8.314;       % gas constant, J/molK
    dH = -100000;    % heat of reaction, J/mol (negative = gives off heat)
    rhocp = 1.8e6;   % heat needed to warm 1 m3 by 1 K, J/m3K

    r = k0 * exp(-Ea/(R*T)) * C;                 % reaction rate, mol/m3s

    dC = -r;                                     % A is used up
    dT = ((-dH)*r - UA*(T - Tc)) / rhocp;        % heat made - heat removed

    dydt = [dC; dT];
end
