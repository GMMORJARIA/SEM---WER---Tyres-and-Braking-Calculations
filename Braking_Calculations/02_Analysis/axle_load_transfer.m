
function axle = axle_load_transfer(vehicle, braking, forces)
% AXLE_LOAD_TRANSFER
% Section 03 | Dynamic Axle Load Transfer
%
% Calculates static and dynamic normal loads
% during longitudinal braking.
%
% Assumptions:
% - Rigid vehicle, quasi-static pitch equilibrium
% - Symmetric left/right loading
% - No aerodynamic downforce or pitch moments
% - Tyre forces act at the road contact patches

%% Parameters

m = vehicle.m_total;        % Vehicle mass [kg]
g = vehicle.g;              % Gravity [m/s^2]

L = vehicle.L;              % Wheelbase [m]
h = vehicle.h_CG;           % CG height [m]

l_front = vehicle.l_front;  % Front axle to CG [m]
l_rear = vehicle.l_rear;    % Rear axle to CG [m]

%% Static Axle Loads - Level Road

Fz_front_static = m*g*l_rear/L;  % [N]
Fz_rear_static = m*g*l_front/L;  % [N]

%% Dynamic Axle Loads

% Road-normal component of vehicle weight
Fz_total = m*g.*cos(forces.theta_rad); % [N]

% Load transfer due to longitudinal tyre braking
delta_Fz = ...
    forces.F_brake_required_N*h/L;      % [N]

% Front and rear axle loads
Fz_front = ...
    Fz_total*l_rear/L + delta_Fz;      % [N]

Fz_rear = ...
    Fz_total*l_front/L - delta_Fz;     % [N]

% Individual wheel loads
Fz_front_each = Fz_front/2;           % [N]
Fz_rear_each = Fz_rear/2;             % [N]

% Front/rear percentage distribution
front_pct = 100*Fz_front./Fz_total;   % [%]
rear_pct = 100*Fz_rear./Fz_total;     % [%]

%% Store Results

axle.static_front_N = Fz_front_static;
axle.static_rear_N = Fz_rear_static;

axle.load_transfer_N = delta_Fz;

axle.front_N = Fz_front;
axle.rear_N = Fz_rear;

axle.front_each_N = Fz_front_each;
axle.rear_each_N = Fz_rear_each;

axle.front_pct = front_pct;
axle.rear_pct = rear_pct;

%% Results Table

axle.summary = table( ...
    forces.case_name, ...
    delta_Fz, ...
    Fz_front, ...
    Fz_rear, ...
    Fz_front_each, ...
    Fz_rear_each, ...
    front_pct, ...
    'VariableNames',{ ...
    'Case', ...
    'Load_Transfer_N', ...
    'Front_Axle_N', ...
    'Rear_Axle_N', ...
    'Front_Wheel_N', ...
    'Rear_Wheel_N', ...
    'Front_Load_pct'});

%% Verification

% Vertical force equilibrium
assert(all(abs(Fz_front + Fz_rear - Fz_total)<1e-8), ...
    'Vertical force equilibrium failed.');

% Both axles must maintain positive normal loads
assert(all(Fz_front>0) && all(Fz_rear>0), ...
    'Wheel lift detected.');

% Axle geometry consistency
assert(abs(l_front+l_rear-L)<1e-9, ...
    'CG geometry inconsistent with wheelbase.');

end
