
function pedal = pedal_parameters()
% PEDAL_PARAMETERS
% WER | Brake and Accelerator Pedal Design

%% Brake Pedal - Geometry Investigation

pedal.brake.L_foot_range = ...
    (160:20:240)*1e-3;        % Pivot to foot [m]

pedal.brake.L_MC_range = ...
    (30:5:60)*1e-3;           % Pivot to MC actuation [m]

% Minimum brake pedal contact area
pedal.brake.A_pad_min = 2500; % [mm^2]


%% 11 | Accelerator Pedal Design Space

% Exploratory pedal geometry
pedal.accelerator.L_foot_range = ...
    (140:20:220)*1e-3;       % Pivot-to-foot length [m]

pedal.accelerator.theta_max = ...
    deg2rad(20);             % Maximum rotation [rad]

% Exploratory torsion return spring
pedal.accelerator.k_spring_range = ...
    0.2:0.2:1.0;             % Torsional stiffness [N*m/rad]

pedal.accelerator.T_preload = ...
    0.15;                    % Released-position torque [N*m]

% Released-to-fully-depressed positions
pedal.accelerator.n_points = 100; % Samples [-]



%% 12 | Integrated Pedal Assembly Design Space

% Exploratory pedal centre-to-centre spacing
pedal.mounting.spacing_range = ...
    (75:10:125)*1e-3;       % [m]

% Exploratory pedal-pad widths
pedal.mounting.brake_width_range = ...
    (50:5:70)*1e-3;         % [m]

pedal.mounting.accel_width_range = ...
    (35:5:55)*1e-3;         % [m]

% Reference pad dimensions for comparison
% These are not final CAD dimensions.
pedal.mounting.brake_width_ref = 0.055; % [m]
pedal.mounting.brake_height_ref = 0.050; % [m]

pedal.mounting.accel_width_ref = 0.040; % [m]
pedal.mounting.accel_height_ref = 0.065; % [m]

% Preliminary target for lateral pad separation.
% Design assumption, not a regulatory minimum.
pedal.mounting.clearance_target = 0.015; % [m]

end
