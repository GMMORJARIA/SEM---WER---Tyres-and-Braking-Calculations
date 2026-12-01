
function result = braking_sensitivity(vehicle, braking)
% One-factor-at-a-time sensitivity study.
% Level-road, straight-line braking

%% Baseline Parameters

m = vehicle.m_total;              % Total mass [kg]
g = vehicle.g;                    % Gravity [m/s^2]
L = vehicle.L;                    % Wheelbase [m]
h = vehicle.h_CG;                 % CG height [m]
lf = vehicle.l_front;             % Front axle to CG [m]
lr = vehicle.l_rear;              % Rear axle to CG [m]
r = vehicle.r_tyre;               % Tyre radius [m]
I = vehicle.I_wheel;              % Wheel inertia [kg*m^2]

a = braking.a_design;             % Target deceleration [m/s^2]
v0 = braking.v_initial;           % Initial speed [m/s]
beta = braking.beta_front_fixed;  % Front brake bias [-]

mu_dry = braking.mu_dry;          % Dry tyre adhesion [-]
mu_wet = braking.mu_wet;          % Wet tyre adhesion [-]

% Enable/disable wheel rotational inertia
I_active = I*double( ...
    vehicle.include_wheel_inertia);  % [kg*m^2]

%% 10.1 | Vehicle Mass Sensitivity

mass = braking.mass_range(:);     % [kg]

F_mass = mass*a;                  % [N]

T_mass_front = ...
    beta*F_mass*r/2 + I_active*a/r; % [N*m]

T_mass_rear = ...
    (1-beta)*F_mass*r/2 + I_active*a/r; % [N*m]

%% 10.2 | CG Height Sensitivity

CG = braking.CG_height_range(:);  % [m]

% Static axle loads at baseline mass
Fz_front_static = m*g*lr/L;       % [N]
Fz_rear_static = m*g*lf/L;        % [N]

% Longitudinal load transfer at target deceleration
load_transfer = m*a*CG/L;         % [N]

Fz_front = Fz_front_static + load_transfer;
Fz_rear = Fz_rear_static - load_transfer;

% Maximum deceleration with fixed brake bias
a_CG_dry = max_deceleration( ...
    CG,mu_dry,beta,g,L,lf,lr);

a_CG_wet = max_deceleration( ...
    CG,mu_wet,beta,g,L,lf,lr);

%% 10.3 | Tyre Adhesion Sensitivity

mu = braking.mu_tyre_range(:);    % [-]

a_mu = max_deceleration( ...
    h,mu,beta,g,L,lf,lr);         % [m/s^2]

% Adhesion-limited stopping distance
s_mu = v0^2./(2*a_mu);            % [m]

%% 10.4 | Front Brake Bias Sensitivity

bias = braking.bias_range(:);     % [-]

a_bias_dry = max_deceleration( ...
    h,mu_dry,bias,g,L,lf,lr);

a_bias_wet = max_deceleration( ...
    h,mu_wet,bias,g,L,lf,lr);

%% 10.5 | Tyre Rolling Radius Sensitivity

radius = braking.tyre_radius_range(:); % [m]

% Same wheel mass and inertia factor across range
I_radius = double(vehicle.include_wheel_inertia) ...
    * vehicle.k_inertia ...
    * vehicle.m_wheel .* radius.^2; % [kg*m^2]

T_radius_inertia = I_radius*a./radius; % [N*m]

T_radius_front = ...
    beta*m*a.*radius/2 + T_radius_inertia;

T_radius_rear = ...
    (1-beta)*m*a.*radius/2 + T_radius_inertia;

%% Store Results

result.mass_kg = mass;
result.mass_front_torque_Nm = T_mass_front;
result.mass_rear_torque_Nm = T_mass_rear;

result.CG_height_m = CG;
result.CG_front_load_N = Fz_front;
result.CG_rear_load_N = Fz_rear;
result.CG_dry_decel_mps2 = a_CG_dry;
result.CG_wet_decel_mps2 = a_CG_wet;

result.mu_tyre = mu;
result.mu_decel_mps2 = a_mu;
result.mu_stop_distance_m = s_mu;

result.bias = bias;
result.bias_dry_decel_mps2 = a_bias_dry;
result.bias_wet_decel_mps2 = a_bias_wet;

result.radius_m = radius;
result.radius_front_torque_Nm = T_radius_front;
result.radius_rear_torque_Nm = T_radius_rear;

%% Baseline Summary

T_front_base = ...
    beta*m*a*r/2 + I_active*a/r; % [N*m]

T_rear_base = ...
    (1-beta)*m*a*r/2 + I_active*a/r; % [N*m]

a_dry_base = max_deceleration( ...
    h,mu_dry,beta,g,L,lf,lr);

a_wet_base = max_deceleration( ...
    h,mu_wet,beta,g,L,lf,lr);

result.summary = table( ...
    m,h,beta,r,T_front_base,T_rear_base, ...
    a_dry_base,a_wet_base, ...
    'VariableNames',{ ...
    'Vehicle_Mass_kg', ...
    'CG_Height_m', ...
    'Front_Bias', ...
    'Tyre_Radius_m', ...
    'Front_Torque_Nm', ...
    'Rear_Torque_Nm', ...
    'Dry_Max_Decel_mps2', ...
    'Wet_Max_Decel_mps2'});

%% Verification

assert(all(Fz_front>0 & Fz_rear>0), ...
    'Invalid axle loads in CG sensitivity.');

assert(all(a_mu>0), ...
    'Non-positive adhesion-limited deceleration.');

assert(all(diff(T_mass_front)>0), ...
    'Unexpected mass sensitivity trend.');

assert(all(diff(T_radius_front)>0), ...
    'Unexpected tyre radius sensitivity trend.');

end

%% Local Function | Adhesion-Limited Deceleration


function a_max = max_deceleration(h,mu,beta,g,L,lf,lr)
% MAX_DECELERATION
% Maximum longitudinal deceleration [m/s^2]
% accounting for front/rear tyre adhesion.
%
% Inputs:
% h    - CG height [m]
% mu   - Tyre adhesion coefficient [-]
% beta - Front brake bias [-]
% g    - Gravitational acceleration [m/s^2]
% L    - Wheelbase [m]
% lf   - Front axle to CG distance [m]
% lr   - Rear axle to CG distance [m]

% Front and rear adhesion denominators
den_front = beta - mu.*h/L;      % [-]
den_rear = (1-beta) + mu.*h/L;   % [-]

% Front axle adhesion limit
a_front = (mu.*g*lr/L)./den_front; % [m/s^2]

% No finite front limit if denominator <= 0
a_front(den_front<=0) = Inf;

% Rear axle adhesion limit
a_rear = (mu.*g*lf/L)./den_rear;  % [m/s^2]

% Maximum achievable deceleration
a_max = min(a_front,a_rear);      % [m/s^2]

end
