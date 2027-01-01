function [t, T, C] = simulate_reactor(coolant, UA, fail_time)
% Run one 24 hour batch, starting at the coolant temperature.
%   coolant   = coolant temperature, °C
%   UA        = cooling strength, W/m3K
%   fail_time = time the cooling stops, s (Inf = it never fails)
% Returns time (s), reactor temperature (°C) and concentration (mol/m3).
    C0 = 3000;                % starting concentration, mol/m3
    t_end = 24*3600;
    Tc = coolant + 273.15;
    opts = odeset('RelTol', 1e-8, 'AbsTol', 1e-8);

    [t, y] = ode45(@(t,y) reactor(t, y, Tc, UA), ...
        [0 min(fail_time, t_end)], [C0; Tc], opts);

    if fail_time < t_end
        % Restart from the moment of failure with no cooling
        [t2, y2] = ode45(@(t,y) reactor(t, y, Tc, 0), ...
            [fail_time t_end], y(end,:)', opts);
        t = [t; t2(2:end)];
        y = [y; y2(2:end,:)];
    end

    C = y(:,1);
    T = y(:,2) - 273.15;
end
