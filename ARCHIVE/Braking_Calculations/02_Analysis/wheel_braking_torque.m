
function wheel = wheel_braking_torque(vehicle, braking, distribution)
% WHEEL_BRAKING_TORQUE
% Section 05 | Wheel Braking Torque Requirements
%
% Includes wheel and tyre rotational inertia.
% Assumes pure rolling and equal left/right braking.
% Regenerative braking is excluded from hydraulic sizing.

%% Parameters

r = vehicle.r_tyre;                % Rolling radius [m]
I = vehicle.I_wheel;               % Wheel inertia [kg*m^2]
a = braking.a_design;              % Deceleration [m/s^2]

F_front = distribution.front_force_N; % Front axle force [N]
F_rear = distribution.rear_force_N;   % Rear axle force [N]

%% Wheel Rotational Inertia

% Angular deceleration magnitude
alpha = a/r;                       % [rad/s^2]

% Additional braking torque per wheel
T_inertia = double(vehicle.include_wheel_inertia) ...
    * I*alpha;                     % [N*m]

%% Braking Torque per Wheel

% Torque associated with tyre contact force
T_front_contact = F_front*r/2;     % [N*m]
T_rear_contact = F_rear*r/2;       % [N*m]

% Total required friction-brake torque
T_front = T_front_contact + T_inertia; % [N*m]
T_rear = T_rear_contact + T_inertia;   % [N*m]

% Combined torque across all four wheels
T_total = 2*(T_front + T_rear);    % [N*m]

%% Store Results

wheel.case_name = distribution.summary.Case;

wheel.front_contact_Nm = T_front_contact;
wheel.rear_contact_Nm = T_rear_contact;

wheel.inertia_Nm = ...
    T_inertia*ones(size(T_front));    % [N*m]

wheel.front_Nm = T_front;
wheel.rear_Nm = T_rear;
wheel.total_Nm = T_total;

wheel.inertia_kgm2 = I;
wheel.angular_deceleration_radps2 = alpha;

%% Results Table

wheel.summary = table( ...
    wheel.case_name, ...
    T_front_contact, ...
    T_rear_contact, ...
    wheel.inertia_Nm, ...
    T_front, ...
    T_rear, ...
    T_total, ...
    'VariableNames',{ ...
    'Case', ...
    'Front_Contact_Torque_Nm', ...
    'Rear_Contact_Torque_Nm', ...
    'Inertia_Torque_Nm', ...
    'Front_Total_Torque_Nm', ...
    'Rear_Total_Torque_Nm', ...
    'Four_Wheel_Total_Nm'});

%% Verification

% Reconstruct total torque demand
T_expected = (F_front+F_rear)*r + 4*T_inertia;

assert(all(abs(T_total-T_expected)<1e-8), ...
    'Wheel braking torque balance failed.');

assert(all(T_front>=0 & T_rear>=0), ...
    'Negative braking torque detected.');

end
