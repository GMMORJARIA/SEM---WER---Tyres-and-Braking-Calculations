
function disc = disc_caliper_sizing(braking, wheel)
% DISC_CALIPER_SIZING
% Section 06 | Brake Disc and Caliper Sizing
%
% Parametric investigation; no hardware selected.
% Wheel torque includes rotational inertia.
%
% Assumptions:
% - Uniform-wear effective friction radius
% - Equal friction on both disc faces
% - Ideal hydraulic caliper
% - No regenerative braking

%% Parameters

D = braking.D_disc_range(:);    % Disc OD [m]
w = braking.w_pad_swept;        % Swept width [m]
e = braking.disc_edge_margin;   % Outer margin [m]

mu = braking.mu_pad_ref;        % Reference pad friction [-]
P = braking.P_ref;              % Reference pressure [Pa]

% Maximum requested brake torque per wheel
T_front = max(wheel.front_Nm);   % [N*m]
T_rear = max(wheel.rear_Nm);     % [N*m]

%% Disc Effective Radius

r_outer = D/2 - e;             % [m]
r_inner = r_outer - w;         % [m]

% Uniform-wear approximation
r_eff = (r_outer+r_inner)/2;   % [m]

assert(all(r_inner>0), ...
    'Invalid disc swept geometry.');

%% Required Caliper Clamping Force

F_front = T_front./(mu*r_eff); % [N]
F_rear = T_rear./(mu*r_eff);   % [N]

%% Required Hydraulic Piston Area

% Effective piston area on one side of the disc
A_front = F_front/(2*P);       % [m^2]
A_rear = F_rear/(2*P);         % [m^2]

% Equivalent single-piston diameters
d_front = sqrt(4*A_front/pi);  % [m]
d_rear = sqrt(4*A_rear/pi);    % [m]

%% Hydraulic Pressure Sensitivity

[D_grid,P_grid] = ndgrid( ...
    D,braking.P_range);

r_grid = D_grid/2 - e - w/2;  % [m]

A_front_grid = T_front./ ...
    (2*P_grid*mu.*r_grid);     % [m^2]

A_rear_grid = T_rear./ ...
    (2*P_grid*mu.*r_grid);     % [m^2]

%% Pad Friction Sensitivity

mu_range = braking.mu_pad_range(:).'; % [-]

% Use middle diameter in exploratory range
idx = ceil(numel(D)/2);
r_ref = r_eff(idx);                   % [m]

F_front_mu = T_front./(mu_range*r_ref); % [N]
F_rear_mu = T_rear./(mu_range*r_ref);   % [N]

%% Store Results

disc.diameter_mm = D*1000;
disc.effective_radius_mm = r_eff*1000;

disc.front_torque_Nm = T_front;
disc.rear_torque_Nm = T_rear;

disc.front_clamp_N = F_front;
disc.rear_clamp_N = F_rear;

disc.front_piston_mm = d_front*1000;
disc.rear_piston_mm = d_rear*1000;

disc.front_area_mm2 = A_front_grid*1e6;
disc.rear_area_mm2 = A_rear_grid*1e6;

disc.pressure_bar = braking.P_range/1e5;

disc.mu_pad = mu_range;
disc.front_clamp_mu_N = F_front_mu;
disc.rear_clamp_mu_N = F_rear_mu;

%% Results Table

disc.summary = table( ...
    disc.diameter_mm, ...
    disc.effective_radius_mm, ...
    F_front, ...
    F_rear, ...
    A_front*1e6, ...
    A_rear*1e6, ...
    disc.front_piston_mm, ...
    disc.rear_piston_mm, ...
    'VariableNames',{ ...
    'Disc_OD_mm', ...
    'Effective_Radius_mm', ...
    'Front_Clamp_N', ...
    'Rear_Clamp_N', ...
    'Front_Piston_Area_mm2', ...
    'Rear_Piston_Area_mm2', ...
    'Front_Piston_Diameter_mm', ...
    'Rear_Piston_Diameter_mm'});

%% Verification

% Reconstruct brake torque
T_front_check = 2*P.*A_front*mu.*r_eff;
T_rear_check = 2*P.*A_rear*mu.*r_eff;

assert(all(abs(T_front_check-T_front)<1e-8), ...
    'Front brake torque check failed.');

assert(all(abs(T_rear_check-T_rear)<1e-8), ...
    'Rear brake torque check failed.');

end
