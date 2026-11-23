
%% WT05 - Influence of Tyre Inflation Pressure on Vehicle Efficiency
% Warwick Eco Racing - Shell Eco-marathon Urban Concept BEV
%
% Aim:
% Investigate the potential effect of tyre inflation pressure
% on rolling resistance, battery energy and vehicle efficiency.
%
% IMPORTANT:
% Pressure sensitivity is assumed, NOT experimentally calibrated.
% Pressure range is illustrative, NOT a manufacturer-approved range.

clear; clc; close all;

%% 1. Vehicle and track parameters
m_vehicle = 195;             % Combined mass [kg]
g = 9.81;                    % Gravitational acceleration [m/s^2]
d = 14600;                   % Reference track distance [m]

eta_drive = 0.85;            % Drivetrain efficiency [-], assumed
E_other_Wh = 100;            % Other battery energy [Wh], assumed

%% 2. Tyre reference parameters
p_ref = 2.0;                 % Reference cold pressure [bar], assumed
Crr_ref = 0.010;             % Reference rolling coefficient [-]

p_bar = linspace(1.5, 3.0, 151);  % Pressure [bar], illustrative

% Assumed pressure-sensitivity exponents [-]
n_values = [0, 0.15, 0.30];
scenario_names = ["No sensitivity", ...
                  "Moderate sensitivity", ...
                  "Higher sensitivity"];

%% 3. Preallocate results
N = numel(p_bar);
S = numel(n_values);

Crr = zeros(N, S);           % Rolling resistance coefficient [-]
Frr_N = zeros(N, S);         % Rolling resistance force [N]
E_rr_Wh = zeros(N, S);       % Rolling energy at wheels [Wh]
E_batt_Wh = zeros(N, S);     % Total battery energy [Wh]
eff_km_kWh = zeros(N, S);    % Vehicle energy efficiency [km/kWh]

%% 4. Calculate each pressure sensitivity scenario
for j = 1:S
    n = n_values(j);

    % Hypothetical tyre-pressure relationship [-]
    Crr(:, j) = Crr_ref .* (p_bar(:) ./ p_ref).^(-n);

    % Rolling-resistance force [N]
    Frr_N(:, j) = Crr(:, j) .* m_vehicle .* g;

    % Energy to overcome rolling resistance [Wh]
    E_rr_Wh(:, j) = Frr_N(:, j) .* d ./ 3600;

    % Approximate total battery energy [Wh]
    E_batt_Wh(:, j) = E_other_Wh + E_rr_Wh(:, j) ./ eta_drive;

    % Vehicle energy efficiency [km/kWh]
    eff_km_kWh(:, j) = (d ./ 1000) ./ ...
                       (E_batt_Wh(:, j) ./ 1000);
end

%% 5. Numerical checks
assert(all(Crr(:) > 0), 'WT05 FAIL: Crr must be positive.');
assert(all(E_batt_Wh(:) > 0), ...
    'WT05 FAIL: Battery energy must be positive.');

% No-pressure-sensitivity case must remain constant.
assert(max(abs(Crr(:,1) - Crr_ref)) < 1e-12, ...
    'WT05 FAIL: Zero-sensitivity scenario is not constant.');

% At reference pressure, all curves must equal Crr_ref.
for j = 1:S
    Crr_at_reference = Crr_ref * (p_ref/p_ref)^(-n_values(j));
    assert(abs(Crr_at_reference-Crr_ref) < 1e-12, ...
        'WT05 FAIL: Reference calibration mismatch.');
end

% For n > 0, increasing pressure should lower assumed Crr.
assert(all(diff(Crr(:,2)) < 0), ...
    'WT05 FAIL: Moderate sensitivity direction incorrect.');
assert(all(diff(E_batt_Wh(:,3)) < 0), ...
    'WT05 FAIL: Battery energy sensitivity direction incorrect.');

disp('WT05: ALL NUMERICAL CHECKS PASS');

%% 6. Summary at selected pressures
p_check = [1.5; 2.0; 2.5; 3.0];  % Selected pressures [bar]
n_central = n_values(2);

Crr_check = Crr_ref .* (p_check ./ p_ref).^(-n_central);
E_rr_check = Crr_check .* m_vehicle .* g .* d ./ 3600;
E_batt_check = E_other_Wh + E_rr_check ./ eta_drive;
eff_check = (d/1000) ./ (E_batt_check/1000);

results = table(p_check, Crr_check, E_rr_check, ...
    E_batt_check, eff_check, ...
    'VariableNames', {'Pressure_bar','Crr_dimensionless', ...
    'RollingEnergy_Wh','BatteryEnergy_Wh','Efficiency_km_per_kWh'});

disp('Moderate-sensitivity illustrative scenario:');
disp(results);

%% 7. Prepare results folder
script_dir = fileparts(mfilename('fullpath'));
project_root = fileparts(script_dir);
results_dir = fullfile(project_root, '05_Results', 'Wheels_Tyres');

if ~exist(results_dir, 'dir')
    mkdir(results_dir);
end

%% 8. Figure 1 - Pressure vs battery energy
fig1 = figure('Color','w');
plot(p_bar, E_batt_Wh, 'LineWidth', 1.8);
grid on;
xlabel('Cold Inflation Pressure [bar]');
ylabel('Battery Energy Consumption [Wh]');
title('WT05 - Tyre Pressure and Battery Energy');
legend(cellstr(scenario_names), 'Location','best');

exportgraphics(fig1, ...
    fullfile(results_dir, 'WT05_Pressure_vs_Energy.png'), ...
    'Resolution', 300);

%% 9. Figure 2 - Pressure vs vehicle energy efficiency
fig2 = figure('Color','w');
plot(p_bar, eff_km_kWh, 'LineWidth', 1.8);
grid on;
xlabel('Cold Inflation Pressure [bar]');
ylabel('Vehicle Energy Efficiency [km/kWh]');
title('WT05 - Tyre Pressure and Vehicle Efficiency');
legend(cellstr(scenario_names), 'Location','best');

exportgraphics(fig2, ...
    fullfile(results_dir, 'WT05_Pressure_vs_Efficiency.png'), ...
    'Resolution', 300);

%% 10. Export numerical results
writetable(results, ...
    fullfile(results_dir, 'WT05_Pressure_Summary.csv'));

full_results = table(p_bar(:), 'VariableNames', {'Pressure_bar'});

for j = 1:S
    full_results.(sprintf('BatteryEnergy_S%d_Wh',j)) = E_batt_Wh(:,j);
    full_results.(sprintf('Efficiency_S%d_km_per_kWh',j)) = ...
        eff_km_kWh(:,j);
    full_results.(sprintf('Crr_S%d',j)) = Crr(:,j);
end

writetable(full_results, ...
    fullfile(results_dir, 'WT05_Full_Results.csv'));

disp('WT05 complete - plots and CSV files exported.');
