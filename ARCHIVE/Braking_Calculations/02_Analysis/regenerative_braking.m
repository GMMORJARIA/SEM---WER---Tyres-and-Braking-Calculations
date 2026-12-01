
function regen = regenerative_braking(vehicle, braking, wheel)
% REGENERATIVE_BRAKING
% Section 13 | Regenerative Braking Assessment
%
% Preliminary brake torque and energy assessment.
%
% Hydraulic brakes remain sized for regen OFF.
% Regenerative braking is optional.
%
% Assumptions:
% - Constant deceleration for energy estimate
% - Identical left/right wheel torque
% - One driven axle, with two driven wheels
% - No aerodynamic or rolling resistance
% - Constant available regen wheel torque
% - Constant recovery efficiency when enabled
%
% Actual motor speed, BMS limits and control
% strategy must be verified separately.

%% Parameters

enabled = braking.regen_enabled;

T_front = wheel.front_Nm;      % Required front torque [N*m]
T_rear = wheel.rear_Nm;        % Required rear torque [N*m]

%% Regenerative Torque Allocation

% Default: full hydraulic braking
T_regen_front = zeros(size(T_front)); % [N*m]
T_regen_rear = zeros(size(T_rear));    % [N*m]

if enabled

    T_limit = ...
        braking.regen_wheel_torque_limit_Nm; % [N*m]

    eta = braking.eta_regen;                 % [-]
    axle = braking.regen_axle;

    % Validate hardware-dependent inputs
    assert(isfinite(T_limit) && T_limit>=0, ...
        'Specify a valid regenerative wheel torque limit.');

    assert(isfinite(eta) && eta>=0 && eta<=1, ...
        'Specify a valid recovery efficiency.');

    assert(any(axle == ["front","rear"]), ...
        'Specify the driven axle: front or rear.');

    % Regeneration can only replace existing
    % braking torque at the driven wheels.
    if axle == "front"
        T_regen_front = min(T_front,T_limit);
    else
        T_regen_rear = min(T_rear,T_limit);
    end

else
    eta = 0;
end

%% Remaining Hydraulic Brake Torque

T_friction_front = T_front-T_regen_front; % [N*m]
T_friction_rear = T_rear-T_regen_rear;    % [N*m]

%% Reference Stopping Energy - Level Road

m = vehicle.m_total;           % Vehicle mass [kg]
v0 = braking.v_initial;        % Initial speed [m/s]
a = braking.a_design;          % Deceleration [m/s^2]
r = vehicle.r_tyre;            % Rolling radius [m]

% Total effective wheel/tyre rotational inertia
I = double(vehicle.include_wheel_inertia) ...
    * vehicle.n_wheels*vehicle.I_wheel; % [kg*m^2]

% Initial translational kinetic energy
E_translation = 0.5*m*v0^2;   % [J]

% Initial wheel rotational kinetic energy
E_rotation = 0.5*I*(v0/r)^2;  % [J]

E_kinetic = E_translation+E_rotation; % [J]

% Wheel angular travel for constant deceleration
theta_stop = v0^2/(2*a*r);    % [rad]

% Mechanical energy absorbed regeneratively
% by the driven wheels, using level-road case.
E_regen_mech = 2*theta_stop * ...
    (T_regen_front(1)+T_regen_rear(1)); % [J]

% Battery energy recovery estimate
E_recovered = eta*E_regen_mech; % [J]

%% Store Results

regen.enabled = enabled;

regen.regen_front_Nm = T_regen_front;
regen.regen_rear_Nm = T_regen_rear;

regen.friction_front_Nm = T_friction_front;
regen.friction_rear_Nm = T_friction_rear;

regen.kinetic_energy_Wh = E_kinetic/3600;
regen.recovered_energy_Wh = E_recovered/3600;

regen.recovered_fraction = ...
    E_recovered/E_kinetic;     % [-]

%% Results Table

regen.summary = table( ...
    wheel.case_name, ...
    T_front, ...
    T_rear, ...
    T_regen_front, ...
    T_regen_rear, ...
    T_friction_front, ...
    T_friction_rear, ...
    'VariableNames',{ ...
    'Case', ...
    'Front_Total_Nm', ...
    'Rear_Total_Nm', ...
    'Front_Regen_Nm', ...
    'Rear_Regen_Nm', ...
    'Front_Hydraulic_Nm', ...
    'Rear_Hydraulic_Nm'});

regen.energy_summary = table( ...
    E_translation/3600, ...
    E_rotation/3600, ...
    E_kinetic/3600, ...
    E_regen_mech/3600, ...
    E_recovered/3600, ...
    100*regen.recovered_fraction, ...
    'VariableNames',{ ...
    'Translational_Energy_Wh', ...
    'Wheel_Rotation_Energy_Wh', ...
    'Total_Kinetic_Energy_Wh', ...
    'Regenerative_Mechanical_Energy_Wh', ...
    'Recovered_Battery_Energy_Wh', ...
    'Energy_Recovery_pct'});

%% Verification

% Regenerative and hydraulic torque balance
assert(all(abs( ...
    T_friction_front+T_regen_front-T_front)<1e-8));

assert(all(abs( ...
    T_friction_rear+T_regen_rear-T_rear)<1e-8));

assert(all(T_friction_front>=0) && ...
       all(T_friction_rear>=0), ...
    'Negative hydraulic braking torque.');

assert(E_recovered <= E_kinetic+1e-8, ...
    'Recovered energy exceeds initial kinetic energy.');

if ~enabled
    assert(E_recovered==0, ...
        'Energy recovered with regeneration disabled.');
end

end
