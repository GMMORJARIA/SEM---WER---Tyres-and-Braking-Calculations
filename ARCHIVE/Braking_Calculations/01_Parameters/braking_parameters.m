
function braking = braking_parameters()
% WER - Braking System Parameters
%
% Includes operating conditions and exploratory
% brake component design parameters.
%
% Provisional values must be verified against
% manufacturer specifications.

%% Design Conditions

braking.v_initial = 10.0;    % Initial speed [m/s]
braking.a_design = 4.0;      % Deceleration [m/s^2]

braking.mu_dry = 0.70;       % Dry adhesion [-]
braking.mu_wet = 0.35;       % Wet adhesion [-]

braking.parking_gradient = 0.20; % Rise/run [-]

%% Brake Force Distribution

braking.beta_front_fixed = 0.57; % Front bias [-]

%% Event Conditions

braking.D_event = 14.60e3;   % Reference distance [m]
braking.t_event_max = 2100;  % Maximum time [s]

%% Disc Geometry - Exploratory

braking.t_disc_min = 0.003;  % Minimum thickness [m]

braking.D_disc_range = ...
    (120:10:220)*1e-3;       % Disc diameter [m]

braking.w_pad_swept = 0.018; % Swept width [m]
braking.disc_edge_margin = 0.005; % Margin [m]

%% Pad Friction - Exploratory

braking.mu_pad_range = 0.30:0.05:0.45; % [-]
braking.mu_pad_ref = 0.35;     % Reference [-]

%% Hydraulic Pressure - Exploratory

braking.P_range = ...
    (20:10:80)*1e5;          % Pressure [Pa]

braking.P_ref = 40e5;        % Reference pressure [Pa]

%% 07 | Hydraulic System Design Space

% Exploratory master-cylinder bore range
braking.d_master_range = ...
    (10:2:20)*1e-3;            % [m]


%% Caliper Piston Geometry - Exploratory

braking.d_piston_range = ...
    (12:2:30)*1e-3;          % Piston diameter [m]

braking.d_piston_ref = 0.020; % Reference [m]
%% Regenerative Braking Configuration

braking.regen_enabled = false;    % ON/OFF [logical]

% Regenerative braking limits
% To be defined from the motor and battery model.

braking.T_regen_max = NaN;        % Maximum motor regen torque [N*m]
braking.eta_regen = NaN;          % Energy recovery efficiency [-]

%% 10 | Braking Sensitivity Analysis

% One-factor-at-a-time investigation ranges
braking.mass_range = 160:10:240;          % [kg]
braking.CG_height_range = 0.20:0.025:0.40; % [m]
braking.mu_tyre_range = 0.20:0.05:0.80;    % [-]
braking.bias_range = 0.40:0.025:0.70;     % [-]
braking.tyre_radius_range = 0.22:0.01:0.30; % [m]


%% 13 | Regenerative Braking Configuration

% Regenerative braking OFF until hardware verified
braking.regen_enabled = false;

% Required only when regeneration is enabled
braking.regen_axle = "unconfirmed"; % "front" or "rear"

% Maximum regenerative torque at each driven wheel
braking.regen_wheel_torque_limit_Nm = NaN; % [N*m]

% Mechanical-to-battery recovery efficiency
braking.eta_regen = NaN;            % [-]

%% Verification

assert(braking.a_design > 0);
assert(braking.mu_dry > braking.mu_wet);

assert(braking.beta_front_fixed > 0 && ...
       braking.beta_front_fixed < 1);

assert(all(braking.D_disc_range > 0));
assert(all(braking.P_range > 0));

end
