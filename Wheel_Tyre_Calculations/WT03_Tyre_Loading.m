
%% WT03 - Tyre Loading Analysis
% Warwick Eco Racing | Shell Eco-marathon 2027

clear; clc; close all;

%% 1. Vehicle parameters

m = 195;                 % Vehicle + driver mass [kg]
g = 9.81;                % Gravitational acceleration [m/s^2]

lambda_f = 0.50;         % Front static weight fraction [-]

% Provisional braking deceleration range
a = linspace(0, 5, 101); % [m/s^2]

% CG height-to-wheelbase sensitivity
h_L = [0.15, 0.20, 0.25, 0.30]; % [-]

%% 2. Static wheel loads

Fz_front_static = m*g*lambda_f/2;      % [N]
Fz_rear_static = m*g*(1-lambda_f)/2;   % [N]

fprintf('Static front wheel load: %.2f N\n', ...
    Fz_front_static);

fprintf('Static rear wheel load: %.2f N\n', ...
    Fz_rear_static);

%% 3. Dynamic load transfer

FrontLoad_N = zeros(length(a), length(h_L));
RearLoad_N = zeros(length(a), length(h_L));

for i = 1:length(h_L)

    DeltaFz = m .* a .* h_L(i); % Axle transfer [N]

    FrontLoad_N(:,i) = ...
        (m*g*lambda_f + DeltaFz)'/2;

    RearLoad_N(:,i) = ...
        (m*g*(1-lambda_f) - DeltaFz)'/2;

end

%% 4. Front wheel load comparison

figure('Color','w');

plot(a, FrontLoad_N, 'LineWidth', 1.8);

xlabel('Braking Deceleration [m/s^2]');
ylabel('Front Wheel Vertical Load [N]');
title('Front Tyre Loading Under Braking');

legend(compose('h/L = %.2f',h_L), ...
    'Location','northwest');

grid on;

%% 5. Tabulated design case

a_design = 4.0;     % Provisional design deceleration [m/s^2]
h_L_design = 0.25;  % Provisional CG ratio [-]

DeltaFz_design = m*a_design*h_L_design;

F_front_N = ...
    (m*g*lambda_f + DeltaFz_design)/2;

F_rear_N = ...
    (m*g*(1-lambda_f) - DeltaFz_design)/2;

Results = table( ...
    F_front_N, F_rear_N, ...
    F_front_N/g, F_rear_N/g, ...
    'VariableNames', { ...
    'Front_Load_N','Rear_Load_N', ...
    'Front_Equivalent_kg','Rear_Equivalent_kg'});

disp(Results);

%% 6. Save results

writetable(Results,'WT03_Tyre_Loading.csv');

exportgraphics(gcf,'WT03_Front_Tyre_Loading.png', ...
    'Resolution',300);
