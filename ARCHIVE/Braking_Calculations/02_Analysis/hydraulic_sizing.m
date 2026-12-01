
function hydraulic = hydraulic_sizing(braking, disc)
% HYDRAULIC_SIZING
% Section 07 | Hydraulic System and Master Cylinder Sizing
%
% Two independent hydraulic circuits:
% front axle and rear axle.
%
% Calculates required circuit pressure and
% master-cylinder pushrod forces.
%
% Assumptions:
% - Ideal, incompressible hydraulic system
% - No pressure loss or friction
% - Equal left/right calipers on each axle
% - No regenerative braking contribution
% - Reference caliper geometry is provisional

%% Reference Caliper Geometry

idx = ceil(numel(disc.diameter_mm)/2);

r_eff = disc.effective_radius_mm(idx)*1e-3; % [m]
mu = braking.mu_pad_ref;                   % [-]

d_caliper = braking.d_piston_ref;         % [m]
A_caliper = pi*d_caliper^2/4;             % [m^2]

%% Required Circuit Pressures

% Pressure required for the governing wheel torque
P_front = disc.front_torque_Nm / ...
    (2*mu*A_caliper*r_eff);               % [Pa]

P_rear = disc.rear_torque_Nm / ...
    (2*mu*A_caliper*r_eff);               % [Pa]

%% Master Cylinder Force Requirements

d_master = braking.d_master_range(:);     % [m]
A_master = pi*d_master.^2/4;              % [m^2]

% Force at each master-cylinder pushrod
F_front = P_front*A_master;               % [N]
F_rear = P_rear*A_master;                 % [N]

% Combined pushrod force for two cylinders
F_total = F_front+F_rear;                 % [N]

%% Pressure Sensitivity

P_range = braking.P_range(:);             % [Pa]

% Middle bore from exploratory range
idx_master = ceil(numel(d_master)/2);
A_ref = A_master(idx_master);             % [m^2]

% Combined pushrod force if both circuits
% operate at the same exploratory pressure
F_pressure = 2*P_range*A_ref;             % [N]

%% Store Results

hydraulic.bore_mm = d_master*1000;

hydraulic.front_pressure_bar = P_front/1e5;
hydraulic.rear_pressure_bar = P_rear/1e5;

hydraulic.front_force_N = F_front;
hydraulic.rear_force_N = F_rear;
hydraulic.total_force_N = F_total;

hydraulic.pressure_bar = P_range/1e5;
hydraulic.force_pressure_N = F_pressure;

hydraulic.reference_bore_mm = ...
    d_master(idx_master)*1000;

%% Results Table

hydraulic.summary = table( ...
    hydraulic.bore_mm, ...
    F_front, ...
    F_rear, ...
    F_total, ...
    'VariableNames',{ ...
    'Master_Bore_mm', ...
    'Front_Pushrod_Force_N', ...
    'Rear_Pushrod_Force_N', ...
    'Combined_Pushrod_Force_N'});

%% Verification

% Force equilibrium at master cylinders
assert(all(abs(F_total-F_front-F_rear)<1e-8), ...
    'Master cylinder force balance failed.');

% Torque reconstruction from hydraulic pressure
T_front_check = ...
    2*P_front*A_caliper*mu*r_eff;

T_rear_check = ...
    2*P_rear*A_caliper*mu*r_eff;

assert(abs(T_front_check-disc.front_torque_Nm)<1e-8, ...
    'Front hydraulic torque check failed.');

assert(abs(T_rear_check-disc.rear_torque_Nm)<1e-8, ...
    'Rear hydraulic torque check failed.');

end
