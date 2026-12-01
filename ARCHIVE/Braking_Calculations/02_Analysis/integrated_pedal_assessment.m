
function assembly = integrated_pedal_assessment( ...
    pedal, brake_pedal, accelerator)
% INTEGRATED_PEDAL_ASSESSMENT
% Section 12 | Integrated Pedal Assembly
%
% Preliminary geometric packaging assessment.
%
% Assumptions:
% - Brake and accelerator pads are side-by-side
% - Pad widths are measured laterally
% - Both pedal pads are rectangular
% - Brake and accelerator act independently
% - No structural or dynamic interference
%   verification is performed here

%% Parameters

p = pedal.mounting;

s = p.spacing_range(:);           % Centre spacing [m]
wb = p.brake_width_range(:);      % Brake pad width [m]
wa = p.accel_width_range(:);      % Accelerator pad width [m]

wb_ref = p.brake_width_ref;       % [m]
wa_ref = p.accel_width_ref;       % [m]

hb_ref = p.brake_height_ref;      % [m]
ha_ref = p.accel_height_ref;      % [m]

c_target = p.clearance_target;    % [m]

%% Pedal Packaging Design Space

% Investigate all width and spacing combinations
[S,WB,WA] = ndgrid(s,wb,wa);

% Lateral edge-to-edge clearance
clearance = S - (WB+WA)/2;        % [m]

% Combined width of both pedal pads
width_total = S + (WB+WA)/2;      % [m]

% Preliminary packaging feasibility
feasible = clearance >= c_target;

%% Reference Geometry

% Reference pad spacing is taken from the
% middle of the exploratory spacing range.
s_ref = s(ceil(numel(s)/2));      % [m]

% Reference pad clearance
c_ref = s_ref-(wb_ref+wa_ref)/2;  % [m]

% Reference total lateral width
width_ref = s_ref+(wb_ref+wa_ref)/2; % [m]

%% Brake and Accelerator Pad Areas

A_brake = wb_ref*hb_ref;          % [m^2]
A_accel = wa_ref*ha_ref;          % [m^2]

A_brake_min = ...
    pedal.brake.A_pad_min*1e-6;   % [m^2]

brake_area_pass = A_brake >= A_brake_min;

%% Existing Pedal Performance Envelopes

% Section 08: required brake driver effort
F_brake_min = min( ...
    brake_pedal.foot_force_N,[],'all'); % [N]

F_brake_max = max( ...
    brake_pedal.foot_force_N,[],'all'); % [N]

% Section 11: accelerator displacement
x_accel_max = max( ...
    accelerator.travel_mm,[],'all');    % [mm]

% Section 11: accelerator return torque
T_return_min = min( ...
    accelerator.spring_torque_Nm,[],'all'); % [N*m]

%% Store Results

assembly.spacing_mm = s*1000;

% Clearance for widest candidate pads
assembly.clearance_min_mm = ...
    (s-(max(wb)+max(wa))/2)*1000;

% Clearance for reference pad widths
assembly.clearance_ref_mm = ...
    (s-(wb_ref+wa_ref)/2)*1000;

assembly.width_ref_mm = ...
    (s+(wb_ref+wa_ref)/2)*1000;

assembly.target_clearance_mm = c_target*1000;

assembly.brake_area_mm2 = A_brake*1e6;
assembly.accel_area_mm2 = A_accel*1e6;

assembly.brake_force_range_N = ...
    [F_brake_min,F_brake_max];

assembly.accel_travel_max_mm = x_accel_max;

assembly.design_space_feasible = feasible;

%% Summary

assembly.summary = table( ...
    s_ref*1000, ...
    c_ref*1000, ...
    width_ref*1000, ...
    A_brake*1e6, ...
    A_accel*1e6, ...
    brake_area_pass, ...
    100*nnz(feasible)/numel(feasible), ...
    F_brake_max, ...
    x_accel_max, ...
    'VariableNames',{ ...
    'Centre_Spacing_mm', ...
    'Pad_Clearance_mm', ...
    'Assembly_Width_mm', ...
    'Brake_Pad_Area_mm2', ...
    'Accelerator_Pad_Area_mm2', ...
    'Brake_Area_Pass', ...
    'Design_Space_Feasible_pct', ...
    'Max_Brake_Foot_Force_N', ...
    'Max_Accelerator_Travel_mm'});

%% Verification

assert(all(clearance(:)>=0), ...
    'Some candidate pedal pads overlap.');

assert(brake_area_pass, ...
    'Reference brake pad area below minimum.');

assert(T_return_min>0, ...
    'Accelerator return torque is non-positive.');

assert(all(width_total(:)>0), ...
    'Invalid assembly width.');

end