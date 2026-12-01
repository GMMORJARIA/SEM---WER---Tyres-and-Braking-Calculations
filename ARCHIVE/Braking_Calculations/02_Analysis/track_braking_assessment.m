
function result = track_braking_assessment( ...
    vehicle, braking, track)
% TRACK_BRAKING_ASSESSMENT
% Section 09 | Track-Dependent Braking
%
% Assumptions:
% - Constant reference initial speed
% - Locally constant gradient during each stop
% - Fixed front/rear contact-patch brake bias
% - Straight-line braking, no lateral tyre forces
% - Pure rolling, no regenerative braking
% - No aerodynamic or rolling resistance

%% Parameters

m = vehicle.m_total;             % Mass [kg]
g = vehicle.g;                   % Gravity [m/s^2]
L = vehicle.L;                   % Wheelbase [m]
h = vehicle.h_CG;                % CG height [m]
r = vehicle.r_tyre;              % Tyre radius [m]
I = vehicle.I_wheel;             % Wheel inertia [kg*m^2]

a = braking.a_design;            % Target deceleration [m/s^2]
v0 = braking.v_initial;          % Reference speed [m/s]
beta = braking.beta_front_fixed; % Front force bias [-]

mu = [braking.mu_dry, ...
      braking.mu_wet];            % Tyre adhesion [-]

theta = track.inclination_rad(:); % Track inclination [rad]

%% Required Braking Force

% Uphill travel is positive inclination.
F_brake = max(m*(a-g*sin(theta)),0); % [N]

F_front = beta*F_brake;             % [N]
F_rear = (1-beta)*F_brake;          % [N]

%% Axle Normal Loads at Target Deceleration

W_front = ...
    m*g*cos(theta)*vehicle.l_rear/L; % [N]

W_rear = ...
    m*g*cos(theta)*vehicle.l_front/L; % [N]

Fz_front = W_front + F_brake*h/L;  % [N]
Fz_rear = W_rear - F_brake*h/L;    % [N]

%% Adhesion Feasibility at Target Deceleration

capacity_front = Fz_front*mu;     % [N]
capacity_rear = Fz_rear*mu;       % [N]

feasible = ...
    (F_front <= capacity_front) & ...
    (F_rear <= capacity_rear);

%% Maximum Braking Force with Fixed Bias

% Solve front and rear adhesion constraints,
% including the effect of longitudinal load
% transfer as braking force increases.

den_front = beta - mu*h/L;         % [-]
den_rear = (1-beta) + mu*h/L;      % [-]

assert(all(den_front>0) && ...
       all(den_rear>0), ...
    'Check brake bias and adhesion assumptions.');

F_limit_front = ...
    (W_front*mu)./den_front;       % [N]

F_limit_rear = ...
    (W_rear*mu)./den_rear;         % [N]

F_limit = min(F_limit_front,F_limit_rear); % [N]

% Maximum road-relative deceleration
a_max = F_limit/m + g*sin(theta); % [m/s^2]

%% Adhesion-Limited Stopping Performance

% Theoretical minimum stopping distance for
% each local gradient and surface condition.
s_stop = inf(size(a_max));          % [m]

valid = a_max>0;
s_stop(valid) = v0^2./(2*a_max(valid));

%% Required Wheel Braking Torque

% Target torque includes wheel rotational inertia.
T_inertia = ...
    double(vehicle.include_wheel_inertia) ...
    * I*a/r;                       % [N*m]

T_front = F_front*r/2 + T_inertia; % [N*m]
T_rear = F_rear*r/2 + T_inertia;   % [N*m]

%% Store Results

result.force_N = F_brake;

result.front_force_N = F_front;
result.rear_force_N = F_rear;

result.front_load_N = Fz_front;
result.rear_load_N = Fz_rear;

result.decel_max_mps2 = a_max;
result.stop_distance_m = s_stop;

result.front_torque_Nm = T_front;
result.rear_torque_Nm = T_rear;

result.feasible = feasible;
result.surface = ["Dry";"Wet"];

%% Summary

result.summary = table( ...
    result.surface, ...
    100*mean(feasible,1).', ...
    min(a_max,[],1).', ...
    max(s_stop,[],1).', ...
    'VariableNames',{ ...
    'Surface', ...
    'Track_Points_Feasible_pct', ...
    'Minimum_Deceleration_mps2', ...
    'Worst_Stop_Distance_m'});

%% Verification

assert(all(isfinite(F_brake)), ...
    'Invalid braking force.');

assert(all(Fz_front>0 & Fz_rear>0), ...
    'Axle unloading detected.');

assert(all(F_limit>=0,'all'), ...
    'Invalid adhesion force limit.');

end
