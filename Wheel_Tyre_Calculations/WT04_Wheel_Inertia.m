
%% WT04 - Wheel Mass and Rotational Inertia
% Warwick Eco Racing | Shell Eco-marathon 2027
% Preliminary energy sensitivity analysis

clear; clc; close all;

%% 1. Competition and vehicle parameters

m_vehicle = 195;          % Combined vehicle and driver mass [kg]
n_wheels = 4;             % Number of wheels [-]
N_events = 11;            % Assumed accelerations from rest [-]

v = 10.0;                 % Target speed [m/s]

% Illustrative assembly masses; not measured component data
m_w = linspace(3,7,101);  % Mass per wheel/tyre assembly [kg]

% Dimensionless rotational inertia factors
k_cases = [0.5 0.7 0.9 1.0]; % [-]
k_ref = 0.7;               % Reference inertia factor [-]

% Reference comparison assembly
m_ref = 3.0;               % Reference mass per assembly [kg]

%% 2. Rotational kinetic energy

% Pure rolling, I = k*m_w*r^2
% E_rot = 0.5*k*m_w*v^2

E_rot_Wh = zeros(numel(m_w),numel(k_cases));

for i = 1:numel(k_cases)

    E_rot_J = 0.5 .* n_wheels .* ...
        k_cases(i) .* m_w .* v^2 .* N_events;

    E_rot_Wh(:,i) = E_rot_J(:) ./ 3600;
end

%% 3. Incremental energy relative to reference mass

% Includes BOTH additional translational and rotational energy.
% Fixed vehicle mass components cancel in this comparison.

Delta_m = m_w - m_ref; % Mass difference per wheel [kg]

Delta_E_trans_J = ...
    0.5 .* n_wheels .* Delta_m .* v^2 .* N_events;

Delta_E_rot_J = ...
    0.5 .* n_wheels .* k_ref .* Delta_m ...
    .* v^2 .* N_events;

Delta_E_total_Wh = ...
    (Delta_E_trans_J + Delta_E_rot_J) ./ 3600;

%% 4. Plot 1 - Rotational energy sensitivity

fig1 = figure('Color','w');

plot(m_w,E_rot_Wh,'LineWidth',1.8);

xlabel('Wheel and Tyre Assembly Mass [kg]');
ylabel('Rotational Kinetic Energy Across Events [Wh]');
title('WT04 - Rotational Energy Sensitivity');

legend(compose('k = %.1f',k_cases), ...
    'Location','northwest');

grid on;

%% 5. Plot 2 - Incremental mass penalty

fig2 = figure('Color','w');

plot(m_w,Delta_E_total_Wh,'LineWidth',2);

xlabel('Wheel and Tyre Assembly Mass [kg]');
ylabel('Additional Kinetic Energy [Wh]');
title('WT04 - Energy Penalty Relative to 3 kg Assembly');

grid on;

%% 6. Tabulated comparison

Mass_kg = (3:7)';

% Total rotational energy for all four wheels and 11 events
Rotational_Wh = ...
    0.5*n_wheels*k_ref.*Mass_kg*v^2*N_events/3600;

% Additional energy relative to 3 kg per wheel
Additional_Wh = ...
    0.5*n_wheels*(1+k_ref).*(Mass_kg-m_ref) ...
    *v^2*N_events/3600;

Results = table(Mass_kg,Rotational_Wh,Additional_Wh);

disp(Results);

%% 7. Export results

writetable(Results,'WT04_Wheel_Inertia.csv');

exportgraphics(fig1,'WT04_Rotational_Energy.png', ...
    'Resolution',300);

exportgraphics(fig2,'WT04_Additional_Energy.png', ...
    'Resolution',300);
