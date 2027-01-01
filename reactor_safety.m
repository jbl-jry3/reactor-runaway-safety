% Reactor runaway safety study
% Finds the hottest coolant that keeps an exothermic batch reactor below its
% temperature limit, then how long operators have if the cooling fails.
clear; clc; close all

UA = 2000;            % cooling strength, W/m3K
limit = 120;          % safety limit, °C
fail_time = 3600;     % cooling stops after 1 hour, s

if ~isfolder('figures'), mkdir('figures'); end

%% 1. Hottest safe coolant temperature
coolant = 55:80;                  % °C
peaks = zeros(size(coolant));
for i = 1:length(coolant)
    [~, T] = simulate_reactor(coolant(i), UA, Inf);
    peaks(i) = max(T);
end
max_safe = max(coolant(peaks < limit));
jump = peaks(coolant == max_safe + 1) - peaks(coolant == max_safe);

fprintf('Hottest safe coolant: %d °C (peak %.1f °C)\n', max_safe, peaks(coolant == max_safe))
fprintf('One degree hotter raises the peak by %.1f °C\n\n', jump)

fig = figure;
plot(coolant, peaks, '-o', 'LineWidth', 1.5)
yline(limit, 'r--', 'Safety limit', 'LabelHorizontalAlignment', 'left')
xlabel('Coolant temperature (°C)')
xlim([55 80])
ylabel('Peak reactor temperature (°C)')
title('One degree of coolant separates safe from runaway')
grid on
pause(3)    % let MATLAB finish the layout before saving
exportgraphics(fig, 'figures/peak_temperature.png', 'Resolution', 200)

%% 2. What the reactor does on each side of the limit
fig = figure;
hold on
for Tc = [65 max_safe max_safe+1]
    [t, T] = simulate_reactor(Tc, UA, Inf);
    plot(t/3600, T, 'LineWidth', 1.5, 'DisplayName', sprintf('%d °C coolant', Tc))
end
yline(limit, 'r--', 'Safety limit', 'HandleVisibility', 'off')
xlim([0 4])
ylim([50 200])
xlabel('Time (hours)')
ylabel('Reactor temperature (°C)')
title('Reactor temperature with the cooling working')
legend('Location', 'northeast')
grid on
pause(3)    % let MATLAB finish the layout before saving
exportgraphics(fig, 'figures/temperature_profiles.png', 'Resolution', 200)

%% 3. Cooling failure after 1 hour
fig = figure;
hold on
fprintf('Coolant  Peak, normal  90%% converted  Peak, failure  Time to limit\n')
for Tc = [60 65 70]
    [t, T, C] = simulate_reactor(Tc, UA, Inf);
    [t_f, T_f] = simulate_reactor(Tc, UA, fail_time);
    t90 = t(find(C <= 0.1*C(1), 1)) / 3600;                  % hours
    response = (t_f(find(T_f >= limit, 1)) - fail_time) / 60;  % minutes
    fprintf('%4d °C %10.1f °C %11.1f h %11.1f °C %10.1f min\n', ...
        Tc, max(T), t90, max(T_f), response)
    plot(t_f/3600, T_f, 'LineWidth', 1.5, 'DisplayName', sprintf('%d °C coolant', Tc))
end
yline(limit, 'r--', 'Safety limit', 'HandleVisibility', 'off')
xline(fail_time/3600, 'k:', 'Cooling fails', 'HandleVisibility', 'off')
xlim([0 4])
ylim([50 250])
xlabel('Time (hours)')
ylabel('Reactor temperature (°C)')
title('Cooler coolant gives operators longer to react')
legend('Location', 'southeast')
grid on
pause(3)    % let MATLAB finish the layout before saving
exportgraphics(fig, 'figures/cooling_failure.png', 'Resolution', 200)
