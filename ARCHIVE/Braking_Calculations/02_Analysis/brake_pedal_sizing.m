
function brake_pedal = brake_pedal_sizing(pedal, hydraulic)
% Calculates the driver foot force and pedal
% travel ratio for candidate pedal geometries.

%% Master Cylinder Actuation Forces

% Use middle master-cylinder bore as reference
idx = ceil(numel(hydraulic.bore_mm)/2);

F_front = hydraulic.front_force_N(idx); % [N]
F_rear = hydraulic.rear_force_N(idx);   % [N]

F_MC = F_front + F_rear;                % [N]

% Required force distribution between cylinders
beta_MC = F_front/F_MC;                % [-]

%% Pedal Geometry Design Space

L_foot = pedal.brake.L_foot_range;     % [m]
L_MC = pedal.brake.L_MC_range;         % [m]

% Rows: actuation arms
% Columns: foot arms
[Lf,Lm] = meshgrid(L_foot,L_MC);

% Pedal mechanical advantage
R = Lf./Lm;                           % [-]

%% Required Driver Foot Force

% Moment equilibrium about pedal pivot
F_foot = F_MC./R;                     % [N]

%% Pedal Travel Relationship

% Small-displacement ideal lever relationship:
% foot travel / master-cylinder actuation travel
travel_ratio = R;                     % [-]

% Foot displacement required per 1 mm
% of master-cylinder actuation displacement
travel_per_mm = R;                    % [mm/mm]

%% Store Results

brake_pedal.L_foot_mm = L_foot*1000;
brake_pedal.L_MC_mm = L_MC*1000;

brake_pedal.ratio = R;
brake_pedal.foot_force_N = F_foot;
brake_pedal.force_grid_N = F_foot;

brake_pedal.travel_ratio = travel_ratio;
brake_pedal.travel_per_mm = travel_per_mm;

brake_pedal.front_MC_force_N = F_front;
brake_pedal.rear_MC_force_N = F_rear;
brake_pedal.total_MC_force_N = F_MC;

brake_pedal.front_force_share = beta_MC;

%% Summary

brake_pedal.summary = table( ...
    Lf(:)*1000, ...
    Lm(:)*1000, ...
    R(:), ...
    F_foot(:), ...
    travel_per_mm(:), ...
    'VariableNames',{ ...
    'Foot_Arm_mm', ...
    'Actuation_Arm_mm', ...
    'Pedal_Ratio', ...
    'Driver_Foot_Force_N', ...
    'Foot_Travel_per_1mm_MC_mm'});

%% Verification

% Moment equilibrium
M_foot = F_foot.*Lf;             % [N*m]
M_MC = F_MC.*Lm;                 % [N*m]

assert(all(abs(M_foot-M_MC)<1e-8,'all'), ...
    'Pedal moment equilibrium failed.');

% Geometry
assert(all(R>1,'all'), ...
    'Pedal geometry does not provide force gain.');

% Master-cylinder force sharing
assert(abs(beta_MC + F_rear/F_MC - 1)<1e-10, ...
    'Master-cylinder force sharing failed.');

end
