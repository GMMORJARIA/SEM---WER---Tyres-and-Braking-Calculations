
function forces = braking_forces(vehicle, braking, track)
% Calculates braking demand, stopping performance and tyre adhesion limits across design cases.

%% Parameters

m = vehicle.m_total;         % Total mass [kg]
g = vehicle.g;               % Gravity [m/s^2]

a = braking.a_design;        % Design deceleration [m/s^2]
v0 = braking.v_initial;      % Initial velocity [m/s]

mu = [braking.mu_dry,braking.mu_wet]; % Adhesion [-]
G20 = braking.parking_gradient;       % Gradient [-]

%% Braking Design Cases

case_name = [ ...
    "Level road"; ...
    "Maximum track uphill"; ...
    "Maximum track downhill"; ...
    "Regulatory 20% uphill"; ...
    "Regulatory 20% downhill"];

theta = [ ...
    0; ...
    atan(track.max_uphill_pct/100); ...
    atan(track.max_downhill_pct/100); ...
    atan(G20); ...
    -atan(G20)];                        % [rad]

%% Longitudinal Braking Force

% Gravitational component parallel to road
F_gravity = m*g.*sin(theta);           % [N]

% Required braking force for target deceleration
F_brake = max(m*a-F_gravity,0);         % [N]

% Static vehicle weight
F_weight = m*g;                        % [N]

%% Stopping Performance

% Constant-deceleration stopping model
t_stop = v0/a;                         % [s]
s_stop = v0^2/(2*a);                   % [m]

% Maximum available total tyre adhesion
F_adhesion = m*g.*cos(theta)*mu;       % [N]

% Maximum adhesion-limited deceleration
a_adhesion = F_adhesion/m + ...
    g.*sin(theta);                     % [m/s^2]

% Feasibility against braking target
feasible = F_brake <= F_adhesion;

%% Regulatory Incline Assessment

% Static holding force on a 20% gradient
theta_20 = atan(G20);                  % [rad]
F_hold = m*g*sin(theta_20);            % [N]

% Braking demand for 4 m/s^2 deceleration
% while descending a 20% grade
F_downhill = m*a + F_hold;             % [N]

%% Store Results

forces.case_name = case_name;
forces.theta_rad = theta;

forces.F_weight_N = F_weight;
forces.F_gravity_N = F_gravity;
forces.F_brake_required_N = F_brake;

forces.F_adhesion_max_N = F_adhesion;
forces.a_adhesion_max_mps2 = a_adhesion;
forces.feasible = feasible;

forces.t_stop_s = t_stop;
forces.s_stop_m = s_stop;

forces.F_hold_20_N = F_hold;
forces.F_downhill_20_N = F_downhill;

%% Results Tables

forces.summary = table( ...
    case_name, ...
    rad2deg(theta), ...
    F_brake, ...
    'VariableNames',{ ...
    'Case', ...
    'Inclination_deg', ...
    'Required_Braking_Force_N'});

forces.adhesion_summary = table( ...
    case_name, ...
    F_brake, ...
    F_adhesion(:,1), ...
    F_adhesion(:,2), ...
    feasible(:,1), ...
    feasible(:,2), ...
    'VariableNames',{ ...
    'Case', ...
    'Required_Force_N', ...
    'Dry_Capacity_N', ...
    'Wet_Capacity_N', ...
    'Dry_Feasible', ...
    'Wet_Feasible'});

%% Verification

assert(all(F_brake >= 0), ...
    'Negative braking demand detected.');

assert(all(isfinite(F_adhesion),'all'), ...
    'Invalid tyre adhesion values.');

end
