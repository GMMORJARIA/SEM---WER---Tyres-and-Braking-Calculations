
function vehicle = vehicle_parameters()
% WER - Vehicle Parameters
%
% Source: WER Vehicle Parameters Register
% Wheel assumptions: WER Wheel & Tyre Report
%
% All quantities expressed in SI units.

%% Mass

vehicle.m_vehicle = 125;      % Vehicle mass [kg]
vehicle.m_driver  = 70;       % Driver mass [kg]

vehicle.m_total = ...
    vehicle.m_vehicle + vehicle.m_driver; % [kg]

%% Vehicle Geometry

vehicle.L = 1.700;            % Wheelbase [m]

vehicle.t_front = 1.075;      % Front track [m]
vehicle.t_rear  = 0.800;      % Rear track [m]

vehicle.h_CG = 0.300;         % CG height [m]

vehicle.l_rear = 0.850;       % Rear axle to CG [m]
vehicle.l_front = ...
    vehicle.L - vehicle.l_rear; % [m]

%% Tyre Geometry

vehicle.r_tyre = 0.250;       % Rolling radius [m]
% Provisional: Kenda K6011 80/90-14 nominal radius

%% Wheel Rotational Inertia

vehicle.n_wheels = 4;         % Number of wheels [-]

vehicle.m_wheel = 3.0;        % Wheel/tyre mass [kg]
vehicle.k_inertia = 0.70;     % Inertia factor [-]

vehicle.I_wheel = ...
    vehicle.k_inertia * ...
    vehicle.m_wheel * ...
    vehicle.r_tyre^2;         % [kg*m^2]

vehicle.include_wheel_inertia = true;

%% Physical Constants

vehicle.g = 9.81;             % Gravity [m/s^2]

%% Validation

assert(vehicle.m_total > 0);
assert(vehicle.L > 0);
assert(vehicle.r_tyre > 0);

assert(vehicle.l_rear > 0 && ...
       vehicle.l_front > 0);

assert(vehicle.I_wheel > 0);

end
