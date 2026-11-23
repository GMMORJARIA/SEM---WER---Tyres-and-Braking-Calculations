
%% WT01 - Rolling Resistance Sensitivity
% Warwick Eco Racing | Shell Eco-marathon 2027
% All values in SI units unless stated.

clear; clc; close all;

%% 1. Parameters

m = 195;          % Combined vehicle + driver mass [kg]
g = 9.81;         % Gravitational acceleration [m/s^2]
%% Poland 2026 reference competition parameters
race.laps = 11;                % [-]
race.distance_m = 14.60e3;     % [m]
race.max_time_s = 2100;        % [s]
race.stops = 11;               % [-]
race.max_attempts = 6;        % [-]

race.min_avg_speed_kmh = ...
    race.distance_m / race.max_time_s * 3.6;

d = race.distance_m;           % [m]

% Assumed sensitivity range, NOT tyre-specific data
Crr = linspace(0.005, 0.020, 100); % [-]

%% 2. Rolling resistance calculations

Frr = Crr .* m .* g;      % Rolling force [N]

Err_J = Frr .* d;          % Energy loss [J]
Err_Wh = Err_J ./ 3600;   % Energy loss [Wh]

%% 3. Plot results

figure('Color','w');
plot(Crr, Err_Wh, 'LineWidth', 2);

xlabel('Rolling Resistance Coefficient, C_{rr} [-]');
ylabel('Rolling Resistance Energy [Wh]');
title('Sensitivity of Energy Consumption to Rolling Resistance');
grid on;

%% 4. Tabulated cases

Crr_cases = [0.005; 0.010; 0.015; 0.020];

Force_N = Crr_cases .* m .* g;
Energy_Wh = Force_N .* d ./ 3600;

Results = table(Crr_cases, Force_N, Energy_Wh, ...
    'VariableNames', {'Crr','Force_N','Energy_Wh'});

disp(Results);

%% 5. Save results

writetable(Results,'WT01_Rolling_Resistance.csv');


% Export figures as high-resolution PNG images
exportgraphics(figure, 'WT01_Rolling_Resistnace.png', ...
    'Resolution', 300);
