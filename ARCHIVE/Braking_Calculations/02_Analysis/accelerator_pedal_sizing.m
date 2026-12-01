
function accelerator = accelerator_pedal_sizing(pedal)
% ACCELERATOR_PEDAL_SIZING
% Section 11 | Accelerator Pedal Design
%
% Preliminary pivot-mounted accelerator pedal
% with a torsional return spring.
%
% Assumptions:
% - Rigid pedal rotating about a fixed pivot
% - Foot force perpendicular to the pedal arm
% - Linear torsion-spring characteristic
% - No pivot friction or pedal self-weight
% - Linear normalised position mapping
% - Independent mechanical accelerator movement

%% Parameters

p = pedal.accelerator;

L = p.L_foot_range(:).';       % Foot arm [m]
theta_max = p.theta_max;       % Maximum rotation [rad]

k = p.k_spring_range(:).';     % Spring stiffness [N*m/rad]
T0 = p.T_preload;              % Spring preload [N*m]

% Reference geometry for force comparison
L_ref = L(ceil(numel(L)/2));   % [m]

%% Pedal Rotation and Travel

theta = linspace(0,theta_max, ...
    p.n_points).';             % [rad]

% Foot displacement along the initial tangent
travel = sin(theta)*L;         % [m]

%% Return-Spring Torque

% Rows = pedal rotation
% Columns = spring stiffness candidates

T_spring = T0 + theta*k;       % [N*m]

%% Driver Foot Force

% Ideal moment equilibrium about pedal pivot
F_foot = T_spring/L_ref;       % [N]

%% Accelerator Position Mapping

% Normalised pedal position: 0 to 1
command = theta/theta_max;     % [-]

% This is a mechanical position request,
% not a verified motor torque command.

%% Store Results

accelerator.angle_deg = rad2deg(theta);

accelerator.L_foot_mm = L*1000;
accelerator.reference_length_mm = L_ref*1000;

accelerator.travel_mm = travel*1000;

accelerator.spring_stiffness_Nm_rad = k;
accelerator.spring_torque_Nm = T_spring;

accelerator.foot_force_N = F_foot;

accelerator.command = command;

%% Summary

% Driver force at released and full travel
F_released = F_foot(1,:).';     % [N]
F_full = F_foot(end,:).';       % [N]

accelerator.summary = table( ...
    k(:), ...
    F_released, ...
    F_full, ...
    'VariableNames',{ ...
    'Spring_Stiffness_Nm_per_rad', ...
    'Released_Foot_Force_N', ...
    'Full_Travel_Foot_Force_N'});

%% Verification

assert(all(diff(travel,1,1)>=0,'all'), ...
    'Foot travel is not monotonic.');

assert(all(T_spring>0,'all'), ...
    'Return-spring torque must be positive.');

assert(all(diff(T_spring,1,1)>0,'all'), ...
    'Spring torque must increase with rotation.');

assert(abs(command(1))<1e-10 && ...
       abs(command(end)-1)<1e-10, ...
    'Accelerator position mapping invalid.');

end
