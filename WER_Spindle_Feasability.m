%% Warwick Eco Racing | ES410
% Front Wheel and Spindle Feasibility Study
% Author: Gauri Morjaria
% Date: 15/12/2026
%
% Objectives:
% 1. Assess the suitability of the proposed wheel and tyre assembly.
% 2. Determine critical spindle loading conditions.
% 3. Investigate alternative bearing configurations.
% 4. Evaluate spindle stresses and geometric design constraints.
% 5. Support component selection and procurement decisions.
%
% Methodology:
% ES3C2 - Engineering Design
% Section 4 - Shaft Design
% Section 5 - Bearing Selection
%
% All calculations performed in SI units unless otherwise stated.

clear;
clc;
close all;

%% SP01.1 - Vehicle Parameters

% Mass properties
m_vehicle = 125;                % Estimated vehicle mass [kg]
m_driver  = 70;                 % Assumed driver mass [kg]
m_total   = m_vehicle + m_driver; % Total laden mass [kg]

% Environmental parameters
g = 9.81;                       % Gravitational acceleration [m/s^2]

% Vehicle geometry
L  = 1.700;                     % Wheelbase [m]
lf = 0.850;                     % CoG to front axle [m]
lr = 0.850;                     % CoG to rear axle [m]
h  = 0.450;                     % Estimated CoG height [m]

tf = 1.075;                     % Front track width [m]
tr = 0.800;                     % Rear track width [m]

% Vehicle configuration
n_WER = 4;                      % Number of wheels [-]

%% SP01.2 - Wheel Specifications

% Manufacturer: CMPO
% Part Number: WHLF149
% PLU: 24781
% Original Application: Lexmoto Urban 125
% Source: https://www.cmpoparts.com/part/WHLF149

% Rim geometry
D_rim = 16 * 0.0254;            % Rim diameter [m]
W_rim = 2.15 * 0.0254;          % Rim width [m]

% Manufacturer specifications
F_rim_max = 1550;               % Listed maximum wheel load [N]
d_spindle_OEM = 12e-3;          % Original spindle diameter [m]

% Hub geometry - supplier terminology
hub_LH_inner = 36e-3;           % L/H hub inner [m]
hub_LH_outer = 42e-3;           % L/H hub outer [m]

% Brake disc mounting
bolt_offset = 76.5e-3;          % Listed bolt offset [m]
n_disc_bolts = 3;               % Number of brake disc bolts [-]
n_studs = 5;                    % Listed number of studs [-]

% Unconfirmed geometry
ET_wheel = NaN;                 % Wheel offset [m] - TBC

%% SP01.3 - Tyre Specifications

% Manufacturer: Heidenau
% Model: K63 OMR 90/80-16 52J TL Reinforced

% Tyre geometry
W_tyre = 90e-3;                 % Nominal tyre width [m]
AR = 0.80;                      % Aspect ratio [-]
D_tyre = 550e-3;                % Manufacturer outer diameter [m]
R_tyre = D_tyre / 2;            % Unloaded tyre radius [m]

% Tyre load capacity
m_tyre_max = 200;               % Load index 52 [kg]
F_tyre_max = m_tyre_max * g;    % Maximum listed tyre load [N]

% Permissible rim dimensions
W_rim_min = 1.85 * 0.0254;      % Minimum rim width [m]
W_rim_max = 2.50 * 0.0254;      % Maximum rim width [m]
D_rim_required = 16 * 0.0254;   % Required rim diameter [m]

% Preliminary limiting vertical load rating
F_assembly_max = min(F_rim_max,F_tyre_max); % [N]

%% SP01.4 - Original Vehicle Application

% Lexmoto Urban 125 - LJ125T-16
% Source: Manufacturer technical manual

m_scooter = 111;                % Vehicle running mass [kg]
m_rider = 70;                   % Assumed rider mass [kg]
m_scooter_max = 261;            % Maximum permitted laden mass [kg]

n_scooter = 2;                  % Number of wheels [-]

%% SP01.5 - Bearing Specifications

% Existing bearing - 6201-2RS
% CMPO Part Number: BRG107
% Source: https://www.cmpoparts.com/partno_BRG107

d_ID_1 = 12e-3;                 % Internal diameter [m]
d_OD_1 = 32e-3;                 % External diameter [m]
B_1 = 10e-3;                    % Bearing width [m]

% Alternative bearing - 6002-2RS

d_ID_2 = 15e-3;                 % Internal diameter [m]
d_OD_2 = 32e-3;                 % External diameter [m]
B_2 = 9e-3;                     % Bearing width [m]

% Reference SKF static load ratings
% Confirm against final purchased bearing specifications

C0_1 = 3100;                    % SKF 6201-2RSH static rating [N]
C0_2 = 2850;                    % SKF 6002-2RSH/C3 static rating [N]

%% SP01.6 - Spindle Geometry

% Proposed upright interface
D_upright = 17e-3;              % Upright interface diameter [m] TBC

% Candidate spindle configurations
d_spindle = [12 15 17]*1e-3;    % Candidate diameters [m]

% Preliminary geometry - subject to confirmation
e = 50e-3;                      % Shoulder to tyre centreline [m]
L_bearing = 60e-3;              % Bearing centre separation [m]
r_fillet = 1e-3;                % Shoulder fillet radius [m]

% Assumed symmetric bearing arrangement
x_bearing_1 = e - L_bearing/2;  % Inner bearing position [m]
x_bearing_2 = e + L_bearing/2;  % Outer bearing position [m]

% Parametric investigation
e_range = (20:1:120)*1e-3;      % Spindle overhang range [m]
L_bearing_range = (20:1:100)*1e-3; % Bearing separation range [m]
r_range = (0.25:0.05:2)*1e-3;   % Fillet radius range [m]

%% SP01.7 - Loading Conditions

% Preliminary tyre-road interaction
mu_tyre = 0.80;                 % Tyre friction coefficient [-]

% Preliminary design load cases
ax_g = 0.50;                    % Braking acceleration ratio [-]
ay_g = 0.40;                    % Lateral acceleration ratio [-]
nz = 2.00;                      % Total vertical load multiplier [-]

% Combined braking and cornering
ax_comb_g = 0.30;               % Combined longitudinal ratio [-]
ay_comb_g = 0.30;               % Combined lateral ratio [-]

% Acceleration magnitudes
ax = ax_g * g;                  % Braking deceleration [m/s^2]
ay = ay_g * g;                  % Lateral acceleration [m/s^2]

ax_comb = ax_comb_g * g;        % Combined longitudinal [m/s^2]
ay_comb = ay_comb_g * g;        % Combined lateral [m/s^2]

% Load distribution
beta = 0.65;                    % Front braking fraction [-]
lambda_roll = 0.50;             % Front load transfer fraction [-]

%% SP01.8 - Brake System Parameters

% Preliminary front brake design
% Consistent with WER braking system model

D_disc = 170e-3;                % Front brake disc diameter [m]
R_disc = D_disc / 2;            % Front brake disc radius [m]
R_disc_eff = 70e-3;             % Effective friction radius [m]

% Unconfirmed brake installation geometry
e_disc = NaN;                   % Shoulder to brake disc plane [m]
theta_caliper = NaN;            % Caliper angular position [deg]

%% SP01.9 - Design Criteria

% Preliminary static design target
% Subject to justification and supervisor agreement

FoS_target = 2.0;               % Target static factor of safety [-]

%% SP01.10 - Input Verification

% Vehicle geometry
assert(abs(L - (lf + lr)) < 1e-6, ...
    'Wheelbase inconsistent with CoG position.');

assert(all([m_vehicle m_driver L h tf tr g] > 0), ...
    'Invalid vehicle parameters.');

% Wheel and tyre parameters
assert(all([D_rim W_rim D_tyre R_tyre] > 0), ...
    'Invalid wheel or tyre geometry.');

assert(all([F_rim_max F_tyre_max] > 0), ...
    'Invalid component load ratings.');

% Bearing geometry
assert(d_OD_1 > d_ID_1 && d_OD_2 > d_ID_2, ...
    'Invalid bearing geometry.');

assert(all([B_1 B_2 L_bearing] > 0), ...
    'Invalid bearing dimensions.');

% Spindle geometry
assert(all(d_spindle > 0), ...
    'Invalid spindle diameter.');

assert(x_bearing_1 > 0 && x_bearing_2 > x_bearing_1, ...
    'Invalid preliminary bearing positions.');

% Loading parameters
assert(beta >= 0 && beta <= 1, ...
    'Invalid brake force distribution.');

assert(lambda_roll >= 0 && lambda_roll <= 1, ...
    'Invalid lateral load transfer distribution.');

assert(all([ax_g ay_g mu_tyre] >= 0) && nz >= 1, ...
    'Invalid loading conditions.');

% Brake geometry
assert(R_disc_eff > 0 && R_disc_eff < R_disc, ...
    'Invalid effective brake disc radius.');

% Design criteria
assert(FoS_target > 1, ...
    'Invalid target factor of safety.');

%% SP01.11 - Input Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' WER - FRONT SPINDLE FEASIBILITY STUDY\n');
fprintf('================================================\n');

fprintf('\nSP01 - INPUT PARAMETER SUMMARY\n');
fprintf('------------------------------------------------\n');

fprintf('\nVEHICLE PARAMETERS\n');
fprintf('Vehicle mass:             %.2f kg\n',m_vehicle);
fprintf('Driver mass:              %.2f kg\n',m_driver);
fprintf('Total laden mass:         %.2f kg\n',m_total);
fprintf('Wheelbase:                %.2f mm\n',L*1000);
fprintf('Front track width:        %.2f mm\n',tf*1000);
fprintf('Rear track width:         %.2f mm\n',tr*1000);
fprintf('CoG height:               %.2f mm\n',h*1000);

fprintf('\nWHEEL AND TYRE PARAMETERS\n');
fprintf('Rim diameter:             %.2f mm\n',D_rim*1000);
fprintf('Rim width:                %.2f mm\n',W_rim*1000);
fprintf('Tyre diameter:            %.2f mm\n',D_tyre*1000);
fprintf('Tyre radius:              %.2f mm\n',R_tyre*1000);
fprintf('Wheel load rating:        %.2f N\n',F_rim_max);
fprintf('Tyre load rating:         %.2f N\n',F_tyre_max);
fprintf('Limiting listed rating:   %.2f N\n',F_assembly_max);

fprintf('\nSPINDLE AND BEARING PARAMETERS\n');
fprintf('Original bearing ID:      %.2f mm\n',d_ID_1*1000);
fprintf('Alternative bearing ID:   %.2f mm\n',d_ID_2*1000);
fprintf('Upright interface:        %.2f mm\n',D_upright*1000);
fprintf('Assumed overhang:         %.2f mm\n',e*1000);
fprintf('Bearing separation:       %.2f mm\n',L_bearing*1000);
fprintf('Inner bearing position:   %.2f mm\n',x_bearing_1*1000);
fprintf('Outer bearing position:   %.2f mm\n',x_bearing_2*1000);
fprintf('Fillet radius:            %.2f mm\n',r_fillet*1000);

fprintf('\nDESIGN LOAD PARAMETERS\n');
fprintf('Braking deceleration:     %.2f g\n',ax_g);
fprintf('Lateral acceleration:     %.2f g\n',ay_g);
fprintf('Vertical load multiplier: %.2f [-]\n',nz);
fprintf('Tyre friction coefficient:%.2f [-]\n',mu_tyre);
fprintf('Target factor of safety:  %.2f [-]\n',FoS_target);

fprintf('\n------------------------------------------------\n');
fprintf('SP01 - INPUT CONSISTENCY CHECKS PASSED\n');
fprintf('Unconfirmed geometry remains provisional.\n');
fprintf('================================================\n');
%% SP02.1 - Wheel and Tyre Dimensional Compatibility

% Theoretical tyre geometry
H_sidewall = W_tyre * AR;                 % Sidewall height [m]

D_tyre_calc = D_rim_required + ...
              2 * H_sidewall;             % Theoretical diameter [m]

% Percentage deviation from manufacturer data
D_tyre_error = abs(D_tyre_calc - D_tyre) ...
               / D_tyre * 100;            % Diameter deviation [%]

% Rim width compatibility
width_check = W_rim >= W_rim_min && ...
              W_rim <= W_rim_max;         % Logical [-]

% Rim diameter compatibility
diameter_check = abs(D_rim - D_rim_required) ...
                 < 1e-6;                  % Logical [-]

% Combined dimensional compatibility
geometry_check = width_check && diameter_check;
%% SP02.2 - Original Vehicle Application Comparison

% Original scooter laden mass
m_scooter_laden = m_scooter + m_rider;     % [kg]

% Average static wheel loading
F_scooter_static = (m_scooter_laden * g) ...
                   / n_scooter;            % [N]

F_scooter_max = (m_scooter_max * g) ...
                / n_scooter;               % [N]

F_WER_static = (m_total * g) ...
               / n_WER;                    % [N]

% Percentage reduction relative to original application
reduction_static = (F_scooter_static - F_WER_static) ...
                   / F_scooter_static * 100;  % [%]

% Percentage reduction relative to maximum laden application
reduction_max = (F_scooter_max - F_WER_static) ...
                / F_scooter_max * 100;        % [%]
%% SP02.3 - Static Component Load Utilisation

% Wheel utilisation
U_rim_static = (F_WER_static / F_rim_max) * 100;

% Tyre utilisation
U_tyre_static = (F_WER_static / F_tyre_max) * 100;

% Limiting component utilisation
U_assembly_static = (F_WER_static / F_assembly_max) * 100;

% Remaining listed vertical load capacity
F_rim_remaining = F_rim_max - F_WER_static;       % [N]

F_tyre_remaining = F_tyre_max - F_WER_static;     % [N]

% Remaining capacity percentage
margin_rim = 100 - U_rim_static;                  % [%]

margin_tyre = 100 - U_tyre_static;                % [%]

%% SP02.4 - Vertical Load Capacity Ratios

% Listed load capacity relative to static wheel load
n_rim_capacity = F_rim_max / F_WER_static;       % [-]

n_tyre_capacity = F_tyre_max / F_WER_static;     % [-]

n_assembly_capacity = F_assembly_max ...
                      / F_WER_static;            % [-]

% Preliminary static load checks
rim_static_check = F_WER_static <= F_rim_max;

tyre_static_check = F_WER_static <= F_tyre_max;

% Combined preliminary assessment
SP02_check = geometry_check && ...
             rim_static_check && ...
             tyre_static_check;
%% SP02.5 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP02 - WHEEL AND TYRE SUITABILITY ASSESSMENT\n');
fprintf('================================================\n');

fprintf('\nDIMENSIONAL COMPATIBILITY\n');
fprintf('------------------------------------------------\n');

fprintf('Sidewall height:          %.2f mm\n',H_sidewall*1000);
fprintf('Calculated diameter:      %.2f mm\n',D_tyre_calc*1000);
fprintf('Manufacturer diameter:    %.2f mm\n',D_tyre*1000);
fprintf('Diameter deviation:       %.4f %%\n',D_tyre_error);

fprintf('Minimum rim width:        %.2f mm\n',W_rim_min*1000);
fprintf('Selected rim width:       %.2f mm\n',W_rim*1000);
fprintf('Maximum rim width:        %.2f mm\n',W_rim_max*1000);

if geometry_check
    fprintf('Dimensional compatibility: PASS\n');
else
    fprintf('Dimensional compatibility: FAIL\n');
end

fprintf('\nORIGINAL APPLICATION COMPARISON\n');
fprintf('------------------------------------------------\n');

fprintf('Scooter laden mass:       %.2f kg\n',m_scooter_laden);
fprintf('Scooter maximum mass:     %.2f kg\n',m_scooter_max);
fprintf('WER laden mass:           %.2f kg\n',m_total);

fprintf('Scooter average load:     %.2f N\n',F_scooter_static);
fprintf('Scooter max average load: %.2f N\n',F_scooter_max);
fprintf('WER average load:         %.2f N\n',F_WER_static);

fprintf('Static load reduction:    %.2f %%\n',reduction_static);
fprintf('Max load comparison:      %.2f %%\n',reduction_max);

fprintf('\nSTATIC LOAD UTILISATION\n');
fprintf('------------------------------------------------\n');

fprintf('Wheel utilisation:        %.2f %%\n',U_rim_static);
fprintf('Tyre utilisation:         %.2f %%\n',U_tyre_static);

fprintf('Wheel remaining capacity: %.2f N\n',F_rim_remaining);
fprintf('Tyre remaining capacity:  %.2f N\n',F_tyre_remaining);

fprintf('Wheel capacity margin:    %.2f %%\n',margin_rim);
fprintf('Tyre capacity margin:     %.2f %%\n',margin_tyre);

fprintf('\nVERTICAL LOAD CAPACITY RATIOS\n');
fprintf('------------------------------------------------\n');

fprintf('Wheel capacity ratio:     %.3f [-]\n',n_rim_capacity);
fprintf('Tyre capacity ratio:      %.3f [-]\n',n_tyre_capacity);
fprintf('Limiting capacity ratio:  %.3f [-]\n',n_assembly_capacity);

fprintf('\n------------------------------------------------\n');

if SP02_check
    fprintf('SP02 - PRELIMINARY STATIC CHECKS PASSED\n');
else
    fprintf('SP02 - PRELIMINARY STATIC CHECKS FAILED\n');
end

fprintf('Dynamic loading and mounting verification pending.\n');
fprintf('Tubeless installation compatibility pending.\n');
fprintf('================================================\n');
%% SP03.1 - LC01 Static Loading

% Total vehicle weight
W_total = m_total * g;                 % [N]

% Static axle reactions
Fz_front_static = W_total * lr / L;    % [N]
Fz_rear_static  = W_total * lf / L;    % [N]

% Individual wheel reactions
Fz_f_static = Fz_front_static / 2;     % [N]
Fz_r_static = Fz_rear_static / 2;      % [N]

% Static weight distribution
WD_front = Fz_front_static / W_total * 100; % [%]
WD_rear  = Fz_rear_static / W_total * 100;  % [%]

% Vertical equilibrium verification
assert(abs(Fz_front_static + Fz_rear_static ...
    - W_total) < 1e-6, ...
    'Static equilibrium check failed.');
%% SP03.2 - LC02 Braking

% Longitudinal load transfer
dFz_long = m_total * ax * h / L;       % [N]

% Dynamic axle reactions
Fz_front_brake = Fz_front_static + dFz_long;
Fz_rear_brake  = Fz_rear_static - dFz_long;

% Individual wheel vertical loads
Fz_f_brake = Fz_front_brake / 2;       % [N]
Fz_r_brake = Fz_rear_brake / 2;        % [N]

% Total longitudinal braking force
Fx_total = m_total * ax;               % [N]

% Individual wheel braking force magnitudes
Fx_f_brake = beta * Fx_total / 2;      % [N]
Fx_r_brake = (1-beta) * Fx_total / 2;  % [N]

% Vertical equilibrium verification
assert(abs(Fz_front_brake + Fz_rear_brake ...
    - W_total) < 1e-6, ...
    'Braking equilibrium check failed.');

% Longitudinal equilibrium verification
assert(abs(2*Fx_f_brake + 2*Fx_r_brake ...
    - Fx_total) < 1e-6, ...
    'Longitudinal force equilibrium failed.');

% Rear wheel unloading check
assert(Fz_r_brake > 0, ...
    'Rear wheel unloading detected.');
%% SP03.3 - LC03 Cornering

% Total lateral force
Fy_total = m_total * ay;               % [N]

% Vehicle overturning moment
M_roll = Fy_total * h;                 % [N m]

% Lateral load transfer
dFz_lat_f = lambda_roll * M_roll / tf; % [N]
dFz_lat_r = (1-lambda_roll) * M_roll / tr; % [N]

% Front wheel vertical loads
Fz_f_outer = Fz_f_static + dFz_lat_f;  % [N]
Fz_f_inner = Fz_f_static - dFz_lat_f;  % [N]

% Rear wheel vertical loads
Fz_r_outer = Fz_r_static + dFz_lat_r;  % [N]
Fz_r_inner = Fz_r_static - dFz_lat_r;  % [N]

% Lateral axle forces from steady-state yaw equilibrium
Fy_front = Fy_total * lr / L;          % [N]
Fy_rear  = Fy_total * lf / L;          % [N]

% Individual lateral force magnitudes
% Assumed proportional to vertical loading

Fy_f_outer = Fy_front * Fz_f_outer / Fz_front_static;
Fy_f_inner = Fy_front * Fz_f_inner / Fz_front_static;

Fy_r_outer = Fy_rear * Fz_r_outer / Fz_rear_static;
Fy_r_inner = Fy_rear * Fz_r_inner / Fz_rear_static;

% Wheel unloading verification
assert(all([Fz_f_inner Fz_r_inner] > 0), ...
    'Inside wheel unloading detected.');

% Roll moment equilibrium
assert(abs(dFz_lat_f*tf + dFz_lat_r*tr ...
    - M_roll) < 1e-6, ...
    'Roll moment equilibrium failed.');

% Lateral equilibrium verification
assert(abs(Fy_f_outer + Fy_f_inner + ...
    Fy_r_outer + Fy_r_inner - Fy_total) < 1e-6, ...
    'Lateral force equilibrium failed.');
%% SP03.4 - LC04 Vertical Bump

% Preliminary vertical bump loading
Fz_f_bump = nz * Fz_f_static;          % [N]
Fz_r_bump = nz * Fz_r_static;          % [N]

% Wheel load utilisation
U_rim_bump = Fz_f_bump / F_rim_max * 100;   % [%]

% Tyre load utilisation
U_tyre_bump = Fz_f_bump / F_tyre_max * 100; % [%]
%% SP03.5 - LC05 Combined Braking and Cornering

% Longitudinal load transfer
dFz_long_comb = m_total * ax_comb * h / L; % [N]

% Combined axle loads
Fz_front_comb = Fz_front_static + dFz_long_comb;
Fz_rear_comb  = Fz_rear_static - dFz_long_comb;

% Lateral overturning moment
M_roll_comb = m_total * ay_comb * h;    % [N m]

% Lateral load transfer
dFz_lat_f_comb = lambda_roll * M_roll_comb / tf;
dFz_lat_r_comb = (1-lambda_roll) * M_roll_comb / tr;

% Front wheel vertical loads
Fz_f_outer_comb = Fz_front_comb/2 + dFz_lat_f_comb;
Fz_f_inner_comb = Fz_front_comb/2 - dFz_lat_f_comb;

% Rear wheel vertical loads
Fz_r_outer_comb = Fz_rear_comb/2 + dFz_lat_r_comb;
Fz_r_inner_comb = Fz_rear_comb/2 - dFz_lat_r_comb;

% Individual longitudinal force magnitudes
Fx_f_comb = beta * m_total * ax_comb / 2;
Fx_r_comb = (1-beta) * m_total * ax_comb / 2;

% Lateral axle forces
Fy_front_comb = m_total * ay_comb * lr / L;
Fy_rear_comb  = m_total * ay_comb * lf / L;

% Individual lateral force magnitudes
Fy_f_outer_comb = Fy_front_comb * ...
                  Fz_f_outer_comb / Fz_front_comb;

Fy_f_inner_comb = Fy_front_comb * ...
                  Fz_f_inner_comb / Fz_front_comb;

Fy_r_outer_comb = Fy_rear_comb * ...
                  Fz_r_outer_comb / Fz_rear_comb;

Fy_r_inner_comb = Fy_rear_comb * ...
                  Fz_r_inner_comb / Fz_rear_comb;

% Vertical equilibrium check
assert(abs(Fz_f_outer_comb + Fz_f_inner_comb + ...
    Fz_r_outer_comb + Fz_r_inner_comb ...
    - W_total) < 1e-6, ...
    'Combined vertical equilibrium failed.');

% Wheel unloading check
assert(all([Fz_f_inner_comb Fz_r_inner_comb] > 0), ...
    'Combined loading causes wheel unloading.');
%% SP03.6 - Front Spindle Load Matrix

LoadCase = [
    "LC01 - Static"
    "LC02 - Braking"
    "LC03 - Cornering Outer"
    "LC03 - Cornering Inner"
    "LC04 - Vertical Bump"
    "LC05 - Combined Outer"
    "LC05 - Combined Inner"
];

% Longitudinal tyre forces [N]
Fx = [
    0
    -Fx_f_brake
    0
    0
    0
    -Fx_f_comb
    -Fx_f_comb
];

% Lateral tyre forces [N]
Fy = [
    0
    0
    -Fy_f_outer
    Fy_f_inner
    0
    -Fy_f_outer_comb
    Fy_f_inner_comb
];

% Vertical tyre forces [N]
Fz = [
    Fz_f_static
    Fz_f_brake
    Fz_f_outer
    Fz_f_inner
    Fz_f_bump
    Fz_f_outer_comb
    Fz_f_inner_comb
];

% Resultant contact patch force
F_resultant = sqrt(Fx.^2 + Fy.^2 + Fz.^2); % [N]
%% SP03.7 - Friction Circle Verification

% Required horizontal tyre force
F_horizontal = hypot(Fx,Fy);              % [N]

% Available horizontal tyre force
F_friction_max = mu_tyre .* Fz;           % [N]

% Front tyre friction utilisation
U_friction = F_horizontal ./ ...
             F_friction_max * 100;        % [%]

% Rear tyre force magnitudes
Fx_rear = [0; Fx_r_brake; 0; 0; 0; ...
           Fx_r_comb; Fx_r_comb];

Fy_rear_cases = [0; 0; Fy_r_outer; Fy_r_inner; 0; ...
                 Fy_r_outer_comb; Fy_r_inner_comb];

Fz_rear_cases = [Fz_r_static; Fz_r_brake; ...
                 Fz_r_outer; Fz_r_inner; Fz_r_bump; ...
                 Fz_r_outer_comb; Fz_r_inner_comb];

% Rear tyre friction utilisation
U_friction_rear = hypot(Fx_rear,Fy_rear_cases) ...
                  ./ (mu_tyre .* Fz_rear_cases) * 100;

% Friction circle checks
friction_check = U_friction <= 100;
friction_check_rear = U_friction_rear <= 100;

if ~all(friction_check & friction_check_rear)
    warning('One or more load cases exceed available tyre grip.');
end
%% SP03.8 - Dynamic Vertical Load Utilisation

% Manufacturer listed vertical load comparison
U_rim = Fz ./ F_rim_max * 100;            % [%]
U_tyre = Fz ./ F_tyre_max * 100;          % [%]

% Remaining vertical load capacity
Margin_rim = F_rim_max - Fz;              % [N]
Margin_tyre = F_tyre_max - Fz;            % [N]

% Maximum vertical load
[Fz_max,idx_Fz] = max(Fz);

% Maximum longitudinal load magnitude
[Fx_max,idx_Fx] = max(abs(Fx));

% Maximum lateral load magnitude
[Fy_max,idx_Fy] = max(abs(Fy));

% Maximum resultant force
[Fres_max,idx_Fres] = max(F_resultant);
%% SP03.9 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP03 - VEHICLE LOADING CONDITIONS\n');
fprintf('================================================\n');

fprintf('\nSTATIC WEIGHT DISTRIBUTION\n');
fprintf('------------------------------------------------\n');

fprintf('Total vehicle weight:     %.2f N\n',W_total);
fprintf('Front axle load:          %.2f N\n',Fz_front_static);
fprintf('Rear axle load:           %.2f N\n',Fz_rear_static);

fprintf('Front weight distribution: %.2f %%\n',WD_front);
fprintf('Rear weight distribution:  %.2f %%\n',WD_rear);

fprintf('\nLOAD TRANSFER\n');
fprintf('------------------------------------------------\n');

fprintf('Longitudinal transfer:    %.2f N\n',dFz_long);
fprintf('Front lateral transfer:   %.2f N\n',dFz_lat_f);
fprintf('Rear lateral transfer:    %.2f N\n',dFz_lat_r);
fprintf('Overturning moment:       %.2f Nm\n',M_roll);

% Front spindle loading table
SP03_Loads = table(LoadCase,Fx,Fy,Fz,F_resultant, ...
    'VariableNames',{'LoadCase','Fx_N','Fy_N', ...
    'Fz_N','Resultant_N'});

fprintf('\nFRONT WHEEL CONTACT PATCH FORCES\n');
disp(SP03_Loads);

% Utilisation table
SP03_Utilisation = table(LoadCase,U_rim,U_tyre, ...
    U_friction,U_friction_rear, ...
    'VariableNames',{'LoadCase','Wheel_pct', ...
    'Tyre_pct','FrontGrip_pct','RearGrip_pct'});

fprintf('\nCOMPONENT AND FRICTION UTILISATION\n');
disp(SP03_Utilisation);

fprintf('\nCRITICAL FRONT WHEEL LOADS\n');
fprintf('------------------------------------------------\n');

fprintf('Maximum Fx:              %.2f N\n',Fx_max);
fprintf('Maximum Fy:              %.2f N\n',Fy_max);
fprintf('Maximum Fz:              %.2f N\n',Fz_max);
fprintf('Maximum resultant:       %.2f N\n',Fres_max);

fprintf('Critical vertical case:  %s\n',LoadCase(idx_Fz));

fprintf('\nMaximum wheel utilisation: %.2f %%\n',max(U_rim));
fprintf('Maximum tyre utilisation:  %.2f %%\n',max(U_tyre));

fprintf('Maximum front grip use:    %.2f %%\n',max(U_friction));
fprintf('Maximum rear grip use:     %.2f %%\n',max(U_friction_rear));

fprintf('\n------------------------------------------------\n');

if all(U_rim <= 100) && all(U_tyre <= 100) && ...
        all(friction_check) && all(friction_check_rear)

    fprintf('SP03 - PRELIMINARY LOAD CHECKS PASSED\n');

else
    fprintf('SP03 - LOAD CONDITIONS REQUIRE REVIEW\n');
end

fprintf('Structural verification remains outstanding.\n');
fprintf('================================================\n');

%% SP03.10 - Vertical Wheel Load Comparison

% Figure formatting
fig1 = figure('Color','w',...
    'Position',[100 100 1100 600]);

hold on;

% Colour palette
colour_blue  = [0.10 0.25 0.42];
colour_green = [0.00 0.55 0.42];
colour_red   = [0.78 0.18 0.18];
colour_grey  = [0.35 0.35 0.35];

% Load case positions
x = 1:length(Fz);

% Bar chart
b = bar(x,Fz,0.65,...
    'FaceColor','flat',...
    'EdgeColor','none');

% Highlight critical load case
b.CData = repmat(colour_blue,length(Fz),1);
b.CData(idx_Fz,:) = colour_green;

% Manufacturer load ratings
yline(F_rim_max,'--',...
    sprintf('Wheel Rating: %.0f N',F_rim_max),...
    'Color',colour_red,...
    'LineWidth',2,...
    'FontSize',13,...
    'FontWeight','bold',...
    'LabelHorizontalAlignment','left');

yline(F_tyre_max,'--',...
    sprintf('Tyre Rating: %.0f N',F_tyre_max),...
    'Color',colour_grey,...
    'LineWidth',2,...
    'FontSize',13,...
    'FontWeight','bold',...
    'LabelHorizontalAlignment','left');

% Numerical annotations
for i = 1:length(Fz)

    text(x(i),Fz(i)+35,...
        sprintf('%.1f',Fz(i)),...
        'HorizontalAlignment','center',...
        'FontSize',12,...
        'FontWeight','bold',...
        'Color',colour_blue);

end

% Axis formatting
xticks(x);

xticklabels({
    'Static'
    'Braking'
    'Cornering Outer'
    'Cornering Inner'
    'Vertical Bump'
    'Combined Outer'
    'Combined Inner'
});

xtickangle(20);

ylabel('Vertical Wheel Load [N]');
xlabel('Load Case');

title('Front Wheel Vertical Load Assessment');

ylim([0 2200]);
xlim([0.4 7.6]);

% General formatting
set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'YGrid','on',...
    'XGrid','off',...
    'GridAlpha',0.15);

hold off;

% Export high-resolution figures
exportgraphics(fig1,...
    'SP03_Vertical_Wheel_Load.png',...
    'Resolution',600);

exportgraphics(fig1,...
    'SP03_Vertical_Wheel_Load.pdf',...
    'ContentType','vector');
%% SP04.1 - Brake Torque Calculation

% Methodology: ES3C2 - Section 4.2.1
% Quasi-static rotational equilibrium about wheel centre
% Wheel rotational inertia neglected
% Unloaded tyre radius used as preliminary approximation

% Required braking torque at each front wheel
T_brake = abs(Fx) .* R_tyre;             % [N m]

% Maximum braking torque
[T_brake_max,idx_Tbrake] = max(T_brake);

%% SP04.2 - Tangential Brake Reaction Force

% Combined tangential friction force from brake pads
Q_br = T_brake ./ R_disc_eff;            % [N]

% Maximum tangential brake force
[Q_br_max,idx_Qbr] = max(Q_br);

% Mechanical force ratio
brake_force_ratio = R_tyre / R_disc_eff; % [-]

% Disc torque calculation
T_disc_check = Q_br .* R_disc_eff;       % [N m]

% Torque equilibrium error
T_error = abs(T_brake - T_disc_check);   % [N m]

% Torque equilibrium verification
assert(all(T_error < 1e-6),...
    'Brake torque equilibrium failed.');

%% SP04.3 - Caliper Angular Position Investigation

% Coordinate system:
% Positive x = Forward
% Positive y = Outboard along spindle axis
% Positive z = Vertically upwards
%
% Caliper angular position measured from forward horizontal
% towards the top of the wheel.
%
%   0 deg = Forward
%  90 deg = Upper
% 180 deg = Rearward
% 270 deg = Lower
%
% Angular sweep is theoretical.
% Physical packaging constraints remain to be confirmed.

theta_range = 0:1:360;                  % [deg]

% Longitudinal brake force acting on disc
Qx_sweep = -Q_br .* sind(theta_range);  % [N]

% Vertical brake force acting on disc
Qz_sweep = Q_br .* cosd(theta_range);   % [N]

% Resultant brake force magnitude
Q_resultant = hypot(Qx_sweep,Qz_sweep); % [N]

% Force resolution verification
Q_error = abs(Q_resultant - Q_br);      % [N]

assert(all(Q_error < 1e-6,'all'),...
    'Brake force resolution failed.');

%% SP04.4 - Resultant Hub Loading

% Combined tyre and brake forces acting on rotating assembly
% prior to inclusion of bearing reactions

% Longitudinal hub force
Fx_hub_sweep = Fx + Qx_sweep;           % [N]

% Vertical hub force
Fz_hub_sweep = Fz + Qz_sweep;           % [N]

% Axial force remains equal to lateral tyre force
% Assuming balanced opposing brake pad normal forces

Fy_hub = Fy;                            % [N]

% Resultant radial force perpendicular to spindle axis
F_radial_sweep = hypot(Fx_hub_sweep,...
                       Fz_hub_sweep);   % [N]

% Total resultant force including axial loading
F_hub_resultant = sqrt(Fx_hub_sweep.^2 + ...
                       Fy_hub.^2 + ...
                       Fz_hub_sweep.^2); % [N]

%% SP04.5 - Critical Caliper Positions

% Minimum radial loading for each load case
[F_radial_min,idx_radial_min] = ...
    min(F_radial_sweep,[],2);

% Maximum radial loading for each load case
[F_radial_max,idx_radial_max] = ...
    max(F_radial_sweep,[],2);

% Corresponding angular positions
theta_min = reshape(theta_range(idx_radial_min),[],1);

theta_max = reshape(theta_range(idx_radial_max),[],1);

% Remove angular positions for non-braking cases
theta_min(Q_br == 0) = NaN;
theta_max(Q_br == 0) = NaN;

% Radial force variation
F_radial_range = F_radial_max - F_radial_min; % [N]

% Potential percentage reduction in resultant radial force
F_radial_reduction = (F_radial_range ./ ...
                      F_radial_max) * 100;    % [%]

% Global maximum radial load
[F_radial_critical,idx_radial_critical] = ...
    max(F_radial_max);

% Corresponding critical caliper angle
theta_critical = theta_max(idx_radial_critical);

%% SP04.6 - Independent Analytical Verification

% Resultant radial tyre force without brake reaction
F_radial_tyre = hypot(Fx,Fz);            % [N]

% Theoretical maximum radial force
% Occurs when brake and tyre radial force vectors align

F_radial_max_theory = F_radial_tyre + Q_br; % [N]

% Theoretical minimum radial force
% Occurs when force vectors oppose one another

F_radial_min_theory = abs(F_radial_tyre - Q_br); % [N]

% Angular discretisation errors
error_max_radial = abs(F_radial_max_theory ...
                       - F_radial_max);  % [N]

error_min_radial = abs(F_radial_min_theory ...
                       - F_radial_min);  % [N]

% Percentage deviations
error_max_pct = error_max_radial ./ ...
                max(F_radial_max_theory,eps) * 100;

error_min_pct = error_min_radial ./ ...
                max(F_radial_min_theory,eps) * 100;

% Verify numerical sweep remains within analytical limits
assert(all(F_radial_max <= F_radial_max_theory + 1e-6),...
    'Maximum radial load exceeds analytical bound.');

assert(all(F_radial_min >= F_radial_min_theory - 1e-6),...
    'Minimum radial load below analytical bound.');

%% SP04.7 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP04 - BRAKE SYSTEM REACTION FORCES\n');
fprintf('================================================\n');

fprintf('\nBRAKE SYSTEM GEOMETRY\n');
fprintf('------------------------------------------------\n');

fprintf('Tyre radius:              %.2f mm\n',...
    R_tyre*1000);

fprintf('Brake disc diameter:      %.2f mm\n',...
    D_disc*1000);

fprintf('Brake disc radius:        %.2f mm\n',...
    R_disc*1000);

fprintf('Effective disc radius:    %.2f mm\n',...
    R_disc_eff*1000);

fprintf('Force amplification:      %.3f [-]\n',...
    brake_force_ratio);

fprintf('\nBRAKE SYSTEM LOADING\n');
fprintf('------------------------------------------------\n');

fprintf('Maximum braking torque:   %.2f Nm\n',...
    T_brake_max);

fprintf('Maximum brake reaction:   %.2f N\n',...
    Q_br_max);

fprintf('Critical braking case:    %s\n',...
    LoadCase(idx_Qbr));

% Brake loading summary table
SP04_BrakeLoads = table(LoadCase,Fx,T_brake,Q_br,...
    'VariableNames',{'LoadCase',...
    'Fx_N','BrakeTorque_Nm','BrakeForce_N'});

fprintf('\nBRAKING LOAD CASES\n');
disp(SP04_BrakeLoads);

% Caliper position sensitivity table
SP04_CaliperPosition = table(LoadCase,...
    F_radial_min,F_radial_max,...
    theta_min,theta_max,F_radial_reduction,...
    'VariableNames',{'LoadCase',...
    'MinRadial_N','MaxRadial_N',...
    'MinAngle_deg','MaxAngle_deg','Reduction_pct'});

fprintf('\nCALIPER POSITION SENSITIVITY\n');
disp(SP04_CaliperPosition);

% Analytical verification table
SP04_Verification = table(LoadCase,...
    F_radial_min_theory,F_radial_min,...
    F_radial_max_theory,F_radial_max,...
    error_min_pct,error_max_pct,...
    'VariableNames',{'LoadCase',...
    'TheoryMin_N','SweepMin_N',...
    'TheoryMax_N','SweepMax_N',...
    'MinError_pct','MaxError_pct'});

fprintf('\nANALYTICAL VERIFICATION\n');
disp(SP04_Verification);

fprintf('\nCRITICAL RADIAL LOADING\n');
fprintf('------------------------------------------------\n');

fprintf('Maximum radial force:     %.2f N\n',...
    F_radial_critical);

fprintf('Critical caliper angle:   %.2f deg\n',...
    theta_critical);

fprintf('Critical load case:       %s\n',...
    LoadCase(idx_radial_critical));

fprintf('\nNUMERICAL VERIFICATION\n');
fprintf('------------------------------------------------\n');

fprintf('Torque equilibrium error: %.3e Nm\n',...
    max(T_error));

fprintf('Force resolution error:   %.3e N\n',...
    max(Q_error,[],'all'));

fprintf('Maximum load deviation:   %.4f %%\n',...
    max(error_max_pct));

fprintf('Minimum load deviation:   %.4f %%\n',...
    max(error_min_pct));

fprintf('\n------------------------------------------------\n');
fprintf('SP04 - EQUILIBRIUM AND BOUND CHECKS PASSED\n');
fprintf('Caliper installation geometry remains provisional.\n');
fprintf('Individual bearing reactions assessed in SP05.\n');
fprintf('================================================\n');

%% SP04.8 - Caliper Angular Position Sensitivity Plot

% Figure formatting
fig2 = figure('Color','w',...
    'Position',[100 100 1100 600]);

hold on;

% Colour palette
colour_blue  = [0.10 0.25 0.42];
colour_green = [0.00 0.55 0.42];
colour_red   = [0.78 0.18 0.18];
colour_grey  = [0.35 0.35 0.35];

% Identify braking load cases
idx_braking = find(contains(LoadCase,...
    "LC02 - Braking"),1);

idx_comb_outer = find(contains(LoadCase,...
    "LC05 - Combined Outer"),1);

idx_comb_inner = find(contains(LoadCase,...
    "LC05 - Combined Inner"),1);

% Pure braking
p1 = plot(theta_range,...
    F_radial_sweep(idx_braking,:),...
    'LineWidth',2.5,...
    'Color',colour_blue);

% Combined braking and cornering - outer wheel
p2 = plot(theta_range,...
    F_radial_sweep(idx_comb_outer,:),...
    '--',...
    'LineWidth',2.5,...
    'Color',colour_green);

% Combined braking and cornering - inner wheel
p3 = plot(theta_range,...
    F_radial_sweep(idx_comb_inner,:),...
    '-.',...
    'LineWidth',2.5,...
    'Color',colour_red);

% Maximum pure braking radial force
plot(theta_max(idx_braking),...
    F_radial_max(idx_braking),'o',...
    'MarkerSize',8,...
    'MarkerFaceColor',colour_blue,...
    'MarkerEdgeColor',colour_blue,...
    'HandleVisibility','off');

% Minimum pure braking radial force
plot(theta_min(idx_braking),...
    F_radial_min(idx_braking),'o',...
    'MarkerSize',8,...
    'MarkerFaceColor',colour_blue,...
    'MarkerEdgeColor',colour_blue,...
    'HandleVisibility','off');

% Maximum force annotation
text(theta_max(idx_braking)+5,...
    F_radial_max(idx_braking)+65,...
    sprintf('%.1f N at %.0f°',...
    F_radial_max(idx_braking),...
    theta_max(idx_braking)),...
    'FontSize',12,...
    'FontWeight','bold',...
    'Color',colour_blue);

% Minimum force annotation
text(theta_min(idx_braking)+5,...
    F_radial_min(idx_braking)+65,...
    sprintf('%.1f N at %.0f°',...
    F_radial_min(idx_braking),...
    theta_min(idx_braking)),...
    'FontSize',12,...
    'FontWeight','bold',...
    'Color',colour_blue);

% Axis formatting
xlabel('Caliper Angular Position [deg]');
ylabel('Resultant Radial Hub Force [N]');

title('Influence of Caliper Position on Radial Hub Loading');

xlim([0 360]);
xticks(0:30:360);

ylim([0 1.15*F_radial_critical]);

legend([p1 p2 p3],...
    {'Braking',...
    'Combined Outer',...
    'Combined Inner'},...
    'Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.15);

hold off;

% Export high-resolution graph
exportgraphics(fig2,...
    'SP04_Caliper_Position.png',...
    'Resolution',600);

exportgraphics(fig2,...
    'SP04_Caliper_Position.pdf',...
    'ContentType','vector');
%% SP05.1 - Bearing Reaction Force Analysis

% Objective:
% Determine individual bearing loads transmitted to spindle.
%
% Methodology:
% Static force and moment equilibrium.
%
% Coordinate system:
% x = Longitudinal direction
% y = Lateral / spindle axial direction
% z = Vertical direction
%
% Bearing 1 = Inner bearing
% Bearing 2 = Outer bearing
%
% Bearing positions measured outboard from spindle shoulder.
% Calculated reactions represent forces transmitted to spindle.

% Bearing centre positions
x1 = x_bearing_1;                     % [m]
x2 = x_bearing_2;                     % [m]

% Effective bearing separation
Lb = x2 - x1;                         % [m]

% Geometry verification
assert(x1 > 0 && x2 > x1,...
    'Invalid bearing arrangement.');

assert(abs(Lb - L_bearing) < 1e-9,...
    'Inconsistent bearing separation.');

%% SP05.2 - Brake Reaction Components

% Identify load cases involving braking
braking_mask = Q_br > 0;

% Initialise brake reaction components
Qx = zeros(size(Fx));                 % [N]
Qz = zeros(size(Fz));                 % [N]

% Brake force moment contributions
M_Qx = zeros(size(Fx));               % [N m]
M_Qz = zeros(size(Fz));               % [N m]

% Calculate braking reactions if geometry is available
if isfinite(theta_caliper) && isfinite(e_disc)

    Qx(braking_mask) = ...
        -Q_br(braking_mask) .* sind(theta_caliper);

    Qz(braking_mask) = ...
        Q_br(braking_mask) .* cosd(theta_caliper);

    M_Qx(braking_mask) = ...
        Qx(braking_mask) .* (e_disc - x1);

    M_Qz(braking_mask) = ...
        Qz(braking_mask) .* (e_disc - x1);

    brake_geometry_available = true;

else

    Qx(braking_mask) = NaN;
    Qz(braking_mask) = NaN;

    M_Qx(braking_mask) = NaN;
    M_Qz(braking_mask) = NaN;

    brake_geometry_available = false;

    warning(['Brake installation geometry unconfirmed. ',...
        'Braking bearing reactions remain provisional.']);

end

%% SP05.3 - Vertical Bearing Reactions

% Vertical tyre force moment about inner bearing
M_vertical = Fz .* (e - x1);          % [N m]

% Overturning moment from lateral tyre force
M_lateral = Fy .* R_tyre;             % [N m]

% Total signed moment about inner bearing
M_total_vertical = M_vertical + ...
                   M_lateral + M_Qz;  % [N m]

% Outer bearing vertical load
R2z = M_total_vertical ./ Lb;         % [N]

% Inner bearing vertical load
R1z = Fz + Qz - R2z;                  % [N]

%% SP05.4 - Longitudinal Bearing Reactions

% Longitudinal tyre force moment contribution
M_longitudinal = Fx .* (e - x1);      % [N m]

% Total longitudinal force moment contribution
M_total_longitudinal = M_longitudinal + M_Qx;

% Outer bearing longitudinal load
R2x = M_total_longitudinal ./ Lb;     % [N]

% Inner bearing longitudinal load
R1x = Fx + Qx - R2x;                  % [N]

%% SP05.5 - Resultant Radial Bearing Loads

% Inner bearing resultant radial load
Fr_1 = hypot(R1x,R1z);                % [N]

% Outer bearing resultant radial load
Fr_2 = hypot(R2x,R2z);                % [N]

% Total external axial load
Fa_total = abs(Fy);                   % [N]

% Axial load distribution remains dependent on
% bearing retention, internal clearance and preload.

% Maximum calculated radial bearing loads
[Fr_1_max,idx_Fr1] = max(Fr_1,[],'omitnan');

[Fr_2_max,idx_Fr2] = max(Fr_2,[],'omitnan');

% Maximum calculated axial load
[Fa_max,idx_Fa] = max(Fa_total);

% Maximum calculated radial bearing load
Fr_max = max(Fr_1_max,Fr_2_max);

%% SP05.6 - Static Equilibrium Verification

% Identify load cases with complete geometry
valid_cases = isfinite(Fr_1) & isfinite(Fr_2);

assert(any(valid_cases),...
    'No valid bearing reaction cases available.');

% Vertical force equilibrium
Fz_error = abs(R1z + R2z - Fz - Qz);

% Longitudinal force equilibrium
Fx_error = abs(R1x + R2x - Fx - Qx);

% Vertical loading moment equilibrium
% Independent moment summation about spindle shoulder

disc_arm = zeros(size(Fz));

if brake_geometry_available
    disc_arm(braking_mask) = e_disc;
end

Mx_error = abs(R1z .* x1 + R2z .* x2 ...
           - Fz .* e - Fy .* R_tyre ...
           - Qz .* disc_arm);

% Longitudinal loading moment equilibrium
Mz_error = abs(R1x .* x1 + R2x .* x2 ...
           - Fx .* e - Qx .* disc_arm);

% Maximum equilibrium errors
Fz_error_max = max(Fz_error(valid_cases));
Fx_error_max = max(Fx_error(valid_cases));

Mx_error_max = max(Mx_error(valid_cases));
Mz_error_max = max(Mz_error(valid_cases));

% Verification criteria
assert(Fz_error_max < 1e-6,...
    'Vertical force equilibrium failed.');

assert(Fx_error_max < 1e-6,...
    'Longitudinal force equilibrium failed.');

assert(Mx_error_max < 1e-6,...
    'Vertical loading moment equilibrium failed.');

assert(Mz_error_max < 1e-6,...
    'Longitudinal loading moment equilibrium failed.');

%% SP05.7 - Preliminary Radial Load Comparison

% Preliminary comparison against reference SKF
% basic static radial load ratings.
%
% This is not a complete bearing capacity assessment.
% Equivalent static loads and axial loading are
% investigated separately in SP12.

% Existing 6201 bearing
U_6201_inner = Fr_1 ./ C0_1 * 100;    % [%]
U_6201_outer = Fr_2 ./ C0_1 * 100;    % [%]

% Alternative 6002 bearing
U_6002_inner = Fr_1 ./ C0_2 * 100;    % [%]
U_6002_outer = Fr_2 ./ C0_2 * 100;    % [%]

% Maximum preliminary radial utilisation
U_6201_max = Fr_max / C0_1 * 100;     % [%]
U_6002_max = Fr_max / C0_2 * 100;     % [%]

%% SP05.8 - Bearing Separation Sensitivity

% Investigate effect of bearing separation on
% individual radial bearing reactions.
%
% Assumptions:
% - Wheel centreline remains fixed.
% - Bearings positioned symmetrically about centreline.
% - Spindle overhang remains constant.
% - Brake installation geometry excluded from
%   sensitivity study until confirmed.
%
% This is a geometric sensitivity investigation.
% Actual bearing spacing depends on hub architecture.

Lb_sweep = L_bearing_range;           % [m]

% Bearing centre positions
x1_sweep = e - Lb_sweep / 2;          % [m]
x2_sweep = e + Lb_sweep / 2;          % [m]

% Exclude configurations where bearing centre
% would lie at or behind spindle shoulder
geometry_valid = x1_sweep > 0;

% Bearing reactions for vertical and lateral loading
R2z_sweep = (Fz .* (e - x1_sweep) + ...
             Fy .* R_tyre) ./ Lb_sweep;

R1z_sweep = Fz - R2z_sweep;

% Exclude braking cases from this particular sweep
R1z_sweep(braking_mask,:) = NaN;
R2z_sweep(braking_mask,:) = NaN;

% Exclude infeasible centre positions
R1z_sweep(:,~geometry_valid) = NaN;
R2z_sweep(:,~geometry_valid) = NaN;

% Radial bearing load magnitude
Fr1_sweep = abs(R1z_sweep);
Fr2_sweep = abs(R2z_sweep);

% Maximum radial bearing load at each separation
Fr_sweep_max = max([Fr1_sweep;Fr2_sweep],...
                    [],1,'omitnan');

%% SP05.9 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP05 - BEARING REACTION FORCE ANALYSIS\n');
fprintf('================================================\n');

fprintf('\nBEARING GEOMETRY\n');
fprintf('------------------------------------------------\n');

fprintf('Spindle overhang:         %.2f mm\n',e*1000);
fprintf('Inner bearing position:   %.2f mm\n',x1*1000);
fprintf('Outer bearing position:   %.2f mm\n',x2*1000);
fprintf('Bearing separation:       %.2f mm\n',Lb*1000);

fprintf('\nBEARING REACTION COMPONENTS\n');
fprintf('------------------------------------------------\n');

SP05_Reactions = table(LoadCase,...
    R1x,R1z,R2x,R2z,...
    'VariableNames',{'LoadCase',...
    'InnerFx_N','InnerFz_N',...
    'OuterFx_N','OuterFz_N'});

disp(SP05_Reactions);

fprintf('\nRESULTANT BEARING LOADS\n');
fprintf('------------------------------------------------\n');

SP05_BearingLoads = table(LoadCase,...
    Fr_1,Fr_2,Fa_total,...
    'VariableNames',{'LoadCase',...
    'InnerRadial_N','OuterRadial_N',...
    'TotalAxial_N'});

disp(SP05_BearingLoads);

fprintf('\nPRELIMINARY RADIAL LOAD COMPARISON\n');
fprintf('------------------------------------------------\n');

SP05_BearingUtilisation = table(LoadCase,...
    U_6201_inner,U_6201_outer,...
    U_6002_inner,U_6002_outer,...
    'VariableNames',{'LoadCase',...
    'B6201_Inner_pct','B6201_Outer_pct',...
    'B6002_Inner_pct','B6002_Outer_pct'});

disp(SP05_BearingUtilisation);

fprintf('\nCRITICAL CALCULATED BEARING LOADS\n');
fprintf('------------------------------------------------\n');

fprintf('Maximum inner radial:     %.2f N\n',Fr_1_max);
fprintf('Critical inner case:      %s\n',LoadCase(idx_Fr1));

fprintf('Maximum outer radial:     %.2f N\n',Fr_2_max);
fprintf('Critical outer case:      %s\n',LoadCase(idx_Fr2));

fprintf('Maximum axial load:       %.2f N\n',Fa_max);
fprintf('Critical axial case:      %s\n',LoadCase(idx_Fa));

fprintf('\n6201 radial comparison:   %.2f %%\n',U_6201_max);
fprintf('6002 radial comparison:   %.2f %%\n',U_6002_max);

fprintf('\nNUMERICAL VERIFICATION\n');
fprintf('------------------------------------------------\n');

fprintf('Vertical force error:     %.3e N\n',Fz_error_max);
fprintf('Longitudinal force error: %.3e N\n',Fx_error_max);
fprintf('Moment error Mx:          %.3e Nm\n',Mx_error_max);
fprintf('Moment error Mz:          %.3e Nm\n',Mz_error_max);

fprintf('Evaluated load cases:     %d / %d\n',...
    sum(valid_cases),length(LoadCase));

fprintf('\n------------------------------------------------\n');
fprintf('SP05 - EVALUATED EQUILIBRIUM CHECKS PASSED\n');

if ~brake_geometry_available
    fprintf('Braking reactions pending installation geometry.\n');
end

fprintf('Bearing axial load distribution pending.\n');
fprintf('================================================\n');

%% SP05.10 - Bearing Separation Sensitivity Plot

fig3 = figure('Color','w',...
    'Position',[100 100 1100 600]);

hold on;

% Colour palette
colour_blue  = [0.10 0.25 0.42];
colour_green = [0.00 0.55 0.42];
colour_red   = [0.78 0.18 0.18];
colour_grey  = [0.35 0.35 0.35];

% Identify outside cornering load case
idx_corner_outer = find(contains(LoadCase,...
    "LC03 - Cornering Outer"),1);

% Inner bearing reaction
p1 = plot(Lb_sweep*1000,...
    Fr1_sweep(idx_corner_outer,:),...
    'Color',colour_blue,...
    'LineWidth',2.5);

% Outer bearing reaction
p2 = plot(Lb_sweep*1000,...
    Fr2_sweep(idx_corner_outer,:),...
    '--',...
    'Color',colour_green,...
    'LineWidth',2.5);

% Existing bearing static reference rating
yline(C0_1,'--',...
    '6201 Static Rating: 3100 N',...
    'Color',colour_red,...
    'LineWidth',1.8,...
    'FontSize',12,...
    'LabelHorizontalAlignment','right');

% Alternative bearing static reference rating
yline(C0_2,':',...
    '6002 Static Rating: 2850 N',...
    'Color',colour_grey,...
    'LineWidth',1.8,...
    'FontSize',12,...
    'LabelHorizontalAlignment','right',...
    'LabelVerticalAlignment','bottom');

% Preliminary bearing separation
xline(Lb*1000,'--',...
    'Assumed Separation',...
    'Color',colour_grey,...
    'LineWidth',1.5,...
    'FontSize',11);

% Highlight baseline results
plot(Lb*1000,Fr_1(idx_corner_outer),'o',...
    'MarkerSize',8,...
    'MarkerFaceColor',colour_blue,...
    'MarkerEdgeColor',colour_blue,...
    'HandleVisibility','off');

plot(Lb*1000,Fr_2(idx_corner_outer),'o',...
    'MarkerSize',8,...
    'MarkerFaceColor',colour_green,...
    'MarkerEdgeColor',colour_green,...
    'HandleVisibility','off');

% Axis formatting
xlabel('Bearing Centre Separation [mm]');
ylabel('Radial Bearing Load [N]');

title('Influence of Bearing Separation on Cornering Loads');

xlim([20 100]);
xticks(20:10:100);

ylim([0 4500]);

legend([p1 p2],...
    {'Inner Bearing','Outer Bearing'},...
    'Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.15);

hold off;

% Export figures
exportgraphics(fig3,...
    'SP05_Bearing_Separation.png',...
    'Resolution',600);

exportgraphics(fig3,...
    'SP05_Bearing_Separation.pdf',...
    'ContentType','vector');
%% SP06.1 - Spindle Bending Moment and Shear Force Analysis

% Objective:
% Determine bending moment and shear force distributions
% along the front stub axle.
%
% Assumptions:
% - Cantilevered spindle with fixed support at shoulder
% - Concentrated bearing forces at bearing centres
% - Linear elastic behaviour for subsequent stress analysis
% - Bearing loads calculated in SP05
%
% Coordinate system:
% x = Longitudinal direction
% y = Spindle axial direction
% z = Vertical direction
%
% s = Distance along spindle from shoulder [m]

% Number of evaluated load cases
n_cases = length(LoadCase);

% Spindle discretisation
n_points = 1001;                         % [-]

% Include exact bearing positions in analysis
s = unique([linspace(0,x2,n_points),x1,x2]);

% Number of spatial coordinates
n_s = length(s);

%% SP06.2 - Shoulder Shear Forces

% Longitudinal shear force transmitted to shoulder
Vx_shoulder = R1x + R2x;                 % [N]

% Vertical shear force transmitted to shoulder
Vz_shoulder = R1z + R2z;                 % [N]

% Resultant shoulder shear force
V_shoulder = hypot(Vx_shoulder,...
                   Vz_shoulder);         % [N]

%% SP06.3 - Shoulder Bending Moments

% Bending moment due to vertical bearing loads
Mx_shoulder = R1z .* x1 + ...
              R2z .* x2;                 % [N m]

% Bending moment due to longitudinal bearing loads
Mz_shoulder = -(R1x .* x1 + ...
                R2x .* x2);              % [N m]

% Resultant shoulder bending moment
M_shoulder = hypot(Mx_shoulder,...
                   Mz_shoulder);         % [N m]

% Maximum evaluated shoulder bending moment
[M_shoulder_max,idx_M_shoulder] = ...
    max(M_shoulder,[],'omitnan');

% Maximum evaluated shoulder shear force
[V_shoulder_max,idx_V_shoulder] = ...
    max(V_shoulder,[],'omitnan');

%% SP06.4 - Bending Moment at Bearing Locations

% Inner bearing bending moment
Mx_bearing_1 = R2z .* (x2-x1);           % [N m]

Mz_bearing_1 = -R2x .* (x2-x1);          % [N m]

M_bearing_1 = hypot(Mx_bearing_1,...
                    Mz_bearing_1);       % [N m]

% Outer bearing bending moment
% No external loads beyond outer bearing centre

M_bearing_2 = zeros(n_cases,1);          % [N m]

M_bearing_2(~valid_cases) = NaN;

%% SP06.5 - Shear Force Distribution

% Initialise shear force matrices
Vx_dist = NaN(n_cases,n_s);
Vz_dist = NaN(n_cases,n_s);

% Initialise bending moment matrices
Mx_dist = NaN(n_cases,n_s);
Mz_dist = NaN(n_cases,n_s);

% Evaluate each loading condition
for i = 1:n_cases

    % Skip load cases with missing installation geometry
    if ~valid_cases(i)
        continue
    end

    % Longitudinal shear distribution
    Vx_dist(i,:) = R1x(i) .* (s < x1) + ...
                   R2x(i) .* (s < x2);

    % Vertical shear distribution
    Vz_dist(i,:) = R1z(i) .* (s < x1) + ...
                   R2z(i) .* (s < x2);

    % Bending moment about longitudinal axis
    Mx_dist(i,:) = R1z(i) .* max(x1-s,0) + ...
                   R2z(i) .* max(x2-s,0);

    % Bending moment about vertical axis
    Mz_dist(i,:) = -(R1x(i) .* max(x1-s,0) + ...
                     R2x(i) .* max(x2-s,0));

end

% Resultant shear force distribution
V_dist = hypot(Vx_dist,Vz_dist);         % [N]

% Resultant bending moment distribution
M_dist = hypot(Mx_dist,Mz_dist);         % [N m]

%% SP06.6 - Maximum Internal Loading

% Maximum bending moment per load case
[M_case_max,idx_M_case] = ...
    max(M_dist,[],2,'omitnan');

% Maximum shear force per load case
[V_case_max,idx_V_case] = ...
    max(V_dist,[],2,'omitnan');

% Location of maximum bending moment
s_M_max = reshape(s(idx_M_case),[],1);   % [m]

% Location of maximum shear force
s_V_max = reshape(s(idx_V_case),[],1);   % [m]

% Remove unavailable results
s_M_max(~valid_cases) = NaN;
s_V_max(~valid_cases) = NaN;

M_case_max(~valid_cases) = NaN;
V_case_max(~valid_cases) = NaN;

% Global maximum evaluated bending moment
[M_critical,idx_M_critical] = ...
    max(M_case_max,[],'omitnan');

% Global maximum evaluated shear force
[V_critical,idx_V_critical] = ...
    max(V_case_max,[],'omitnan');

% Corresponding critical locations
s_M_critical = s_M_max(idx_M_critical);
s_V_critical = s_V_max(idx_V_critical);

%% SP06.7 - Analytical Verification

% Independent calculation using external forces
% acting at tyre contact patch and brake disc

Mx_external = Fz .* e + ...
              Fy .* R_tyre + ...
              Qz .* disc_arm;            % [N m]

Mz_external = -(Fx .* e + ...
                Qx .* disc_arm);         % [N m]

% Resultant external bending moment
M_external = hypot(Mx_external,...
                   Mz_external);         % [N m]

% Shoulder bending moment errors
Mx_check_error = abs(Mx_shoulder - Mx_external);

Mz_check_error = abs(Mz_shoulder - Mz_external);

M_check_error = abs(M_shoulder - M_external);

% Analytical maximum bending moment
% For piecewise-linear bending moment components,
% maximum resultant occurs at a segment endpoint

M_max_theory = max([M_shoulder,...
                    M_bearing_1,...
                    M_bearing_2],[],2);

% Numerical distribution verification
M_distribution_error = abs(M_case_max - M_max_theory);

% Free end bending moment
M_end_error = abs(M_dist(:,end));

% Free end shear force after outer bearing load
V_end_error = abs(V_dist(:,end));

% Verification checks
assert(all(Mx_check_error(valid_cases) < 1e-6),...
    'Shoulder Mx verification failed.');

assert(all(Mz_check_error(valid_cases) < 1e-6),...
    'Shoulder Mz verification failed.');

assert(all(M_check_error(valid_cases) < 1e-6),...
    'Resultant shoulder moment verification failed.');

assert(all(M_distribution_error(valid_cases) < 1e-6),...
    'Bending moment distribution verification failed.');

assert(all(M_end_error(valid_cases) < 1e-6),...
    'Free end bending moment verification failed.');

assert(all(V_end_error(valid_cases) < 1e-6),...
    'Free end shear force verification failed.');

%% SP06.8 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP06 - SPINDLE INTERNAL LOADING ANALYSIS\n');
fprintf('================================================\n');

fprintf('\nSPINDLE GEOMETRY\n');
fprintf('------------------------------------------------\n');

fprintf('Shoulder position:        %.2f mm\n',0);

fprintf('Inner bearing position:   %.2f mm\n',...
    x1*1000);

fprintf('Outer bearing position:   %.2f mm\n',...
    x2*1000);

fprintf('Wheel centreline:         %.2f mm\n',...
    e*1000);

fprintf('Spatial coordinates:      %d\n',n_s);

% Shoulder loading results
SP06_ShoulderLoads = table(LoadCase,...
    Vx_shoulder,Vz_shoulder,V_shoulder,...
    Mx_shoulder,Mz_shoulder,M_shoulder,...
    'VariableNames',{'LoadCase',...
    'Vx_N','Vz_N','Vres_N',...
    'Mx_Nm','Mz_Nm','Mres_Nm'});

fprintf('\nSPINDLE SHOULDER LOADING\n');
disp(SP06_ShoulderLoads);

% Bending moment comparison
SP06_MomentComparison = table(LoadCase,...
    M_shoulder,M_bearing_1,M_bearing_2,...
    M_case_max,s_M_max*1000,...
    'VariableNames',{'LoadCase',...
    'Shoulder_Nm','InnerBearing_Nm',...
    'OuterBearing_Nm','Maximum_Nm',...
    'Location_mm'});

fprintf('\nBENDING MOMENT COMPARISON\n');
disp(SP06_MomentComparison);

% Maximum internal forces
SP06_CriticalLoads = table(LoadCase,...
    V_case_max,s_V_max*1000,...
    M_case_max,s_M_max*1000,...
    'VariableNames',{'LoadCase',...
    'MaximumShear_N','ShearLocation_mm',...
    'MaximumMoment_Nm','MomentLocation_mm'});

fprintf('\nMAXIMUM INTERNAL LOADING\n');
disp(SP06_CriticalLoads);

fprintf('\nCRITICAL SHOULDER LOADING\n');
fprintf('------------------------------------------------\n');

fprintf('Maximum shoulder moment:  %.2f Nm\n',...
    M_shoulder_max);

fprintf('Critical shoulder case:   %s\n',...
    LoadCase(idx_M_shoulder));

fprintf('Maximum shoulder shear:   %.2f N\n',...
    V_shoulder_max);

fprintf('Critical shear case:      %s\n',...
    LoadCase(idx_V_shoulder));

fprintf('\nCRITICAL SPINDLE LOADING\n');
fprintf('------------------------------------------------\n');

fprintf('Maximum bending moment:   %.2f Nm\n',...
    M_critical);

fprintf('Critical load case:       %s\n',...
    LoadCase(idx_M_critical));

fprintf('Critical location:        %.2f mm\n',...
    s_M_critical*1000);

fprintf('Maximum shear force:      %.2f N\n',...
    V_critical);

fprintf('Critical shear case:      %s\n',...
    LoadCase(idx_V_critical));

fprintf('Critical shear location:  %.2f mm\n',...
    s_V_critical*1000);

fprintf('\nNUMERICAL VERIFICATION\n');
fprintf('------------------------------------------------\n');

fprintf('Shoulder Mx error:        %.3e Nm\n',...
    max(Mx_check_error(valid_cases)));

fprintf('Shoulder Mz error:        %.3e Nm\n',...
    max(Mz_check_error(valid_cases)));

fprintf('Moment distribution error: %.3e Nm\n',...
    max(M_distribution_error(valid_cases)));

fprintf('Free end moment error:    %.3e Nm\n',...
    max(M_end_error(valid_cases)));

fprintf('Free end shear error:     %.3e N\n',...
    max(V_end_error(valid_cases)));

fprintf('Evaluated load cases:     %d / %d\n',...
    sum(valid_cases),n_cases);

fprintf('\n------------------------------------------------\n');
fprintf('SP06 - EVALUATED INTERNAL LOAD CHECKS PASSED\n');

if ~brake_geometry_available
    fprintf('Braking load cases awaiting installation geometry.\n');
end

fprintf('================================================\n');

%% SP06.9 - Bending Moment Diagram

fig4 = figure('Color','w',...
    'Position',[100 100 1100 600]);

hold on;

% Colour palette
plot_colours = [
    0.10 0.25 0.42
    0.75 0.35 0.10
    0.00 0.55 0.42
    0.78 0.18 0.18
    0.42 0.25 0.65
    0.10 0.60 0.80
    0.55 0.45 0.20
];

line_styles = {'-','--','-','--','-.',':','--'};

% Plot evaluated load cases
for i = 1:n_cases

    if valid_cases(i)

        plot(s*1000,M_dist(i,:),...
            'LineWidth',2.5,...
            'Color',plot_colours(i,:),...
            'LineStyle',line_styles{i},...
            'DisplayName',LoadCase(i));

    end

end

% Inner bearing position
xline(x1*1000,'--','Inner Bearing',...
    'Color',[0.35 0.35 0.35],...
    'FontSize',11,...
    'LineWidth',1.3,...
    'HandleVisibility','off');

% Wheel centreline
xline(e*1000,':','Wheel Centreline',...
    'Color',[0.35 0.35 0.35],...
    'FontSize',11,...
    'LineWidth',1.3,...
    'HandleVisibility','off');

% Critical bending moment
plot(s_M_critical*1000,M_critical,'o',...
    'MarkerSize',9,...
    'MarkerFaceColor',[0.78 0.18 0.18],...
    'MarkerEdgeColor',[0.78 0.18 0.18],...
    'HandleVisibility','off');

% Critical result annotation
text(s_M_critical*1000+2,M_critical+2,...
    sprintf('%.2f Nm at %.1f mm',...
    M_critical,s_M_critical*1000),...
    'FontSize',12,...
    'FontWeight','bold',...
    'Color',[0.78 0.18 0.18]);

xlabel('Distance from Spindle Shoulder [mm]');
ylabel('Resultant Bending Moment [N m]');

title('Front Spindle Bending Moment Distribution');

xlim([0 x2*1000]);
ylim([0 1.20*M_critical]);

legend('Location','southoutside',...
    'NumColumns',2,...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.15);

hold off;

% Export figures
exportgraphics(fig4,...
    'SP06_Bending_Moment.png',...
    'Resolution',600);

exportgraphics(fig4,...
    'SP06_Bending_Moment.pdf',...
    'ContentType','vector');

%% SP06.10 - Shear Force Diagram

fig5 = figure('Color','w',...
    'Position',[100 100 1100 600]);

hold on;

% Signed vertical shear force distribution
for i = 1:n_cases

    if valid_cases(i)

        stairs(s*1000,Vz_dist(i,:),...
            'LineWidth',2.5,...
            'Color',plot_colours(i,:),...
            'LineStyle',line_styles{i},...
            'DisplayName',LoadCase(i));

    end

end

% Zero shear reference
yline(0,'k-',...
    'LineWidth',1,...
    'HandleVisibility','off');

% Inner bearing position
xline(x1*1000,'--','Inner Bearing',...
    'Color',[0.35 0.35 0.35],...
    'FontSize',11,...
    'LineWidth',1.3,...
    'HandleVisibility','off');

% Wheel centreline
xline(e*1000,':','Wheel Centreline',...
    'Color',[0.35 0.35 0.35],...
    'FontSize',11,...
    'LineWidth',1.3,...
    'HandleVisibility','off');

xlabel('Distance from Spindle Shoulder [mm]');
ylabel('Signed Vertical Shear Force [N]');

title('Front Spindle Vertical Shear Force Distribution');

xlim([0 x2*1000]);

legend('Location','southoutside',...
    'NumColumns',2,...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.15);

hold off;

% Export figures
exportgraphics(fig5,...
    'SP06_Shear_Force.png',...
    'Resolution',600);

exportgraphics(fig5,...
    'SP06_Shear_Force.pdf',...
    'ContentType','vector');
%% SP07.1 - Nominal Spindle Stress Analysis

% Objective:
% Compare candidate spindle diameters under evaluated loading.
%
% Methodology:
% ES3C2 - Section 4.3 - Stress Analysis
%
% Assumptions:
% - Solid circular spindle cross-section
% - Linear elastic material behaviour
% - Stationary spindle
% - No transmitted drive or brake torque
% - Nominal stresses calculated before stress concentration
% - Axial tyre load transmitted through spindle shoulder
% - Uniform candidate diameter for preliminary comparison

% Candidate spindle diameters
d = reshape(d_spindle,1,[]);             % [m]

% Number of candidate diameters
n_diameters = length(d);

% Diameter labels
diameter_mm = d * 1000;                  % [mm]

%% SP07.2 - Cross-Sectional Properties

% Cross-sectional area
A = pi .* d.^2 ./ 4;                     % [m^2]

% Second moment of area
I = pi .* d.^4 ./ 64;                    % [m^4]

% Polar second moment of area
J = pi .* d.^4 ./ 32;                    % [m^4]

% Distance from neutral axis to outer surface
c = d ./ 2;                              % [m]

% Elastic section modulus
Z = I ./ c;                              % [m^3]

% Analytical section modulus
Z_theory = pi .* d.^3 ./ 32;             % [m^3]

% Verification
assert(all(abs(Z-Z_theory) < 1e-15),...
    'Section modulus verification failed.');

%% SP07.3 - Shoulder Bending Stress

% Rows correspond to load cases
% Columns correspond to spindle diameters

% Nominal shoulder bending stress
sigma_b_shoulder = M_shoulder ./ Z;       % [Pa]

% Independent analytical calculation
sigma_b_check = 32 .* M_shoulder ./ ...
                (pi .* d.^3);             % [Pa]

% Verification error
sigma_b_error = abs(sigma_b_shoulder ...
                    - sigma_b_check);

assert(all(sigma_b_error(valid_cases,:) < 1e-5,'all'),...
    'Bending stress verification failed.');

%% SP07.4 - Maximum Spindle Bending Stress

% Maximum nominal bending stress anywhere along spindle
sigma_b_max = M_case_max ./ Z;            % [Pa]

% Inner bearing nominal bending stress
sigma_b_inner = M_bearing_1 ./ Z;         % [Pa]

% Outer bearing nominal bending stress
sigma_b_outer = M_bearing_2 ./ Z;         % [Pa]

% Maximum bending stress for each candidate diameter
[sigma_b_critical,idx_sigma_b] = ...
    max(sigma_b_max,[],1,'omitnan');

%% SP07.5 - Axial Stress

% Signed axial force transmitted through shoulder
F_axial = Fy;                             % [N]

% Nominal axial stress at spindle shoulder
sigma_axial = F_axial ./ A;               % [Pa]

% Exclude incomplete load cases from combined assessment
sigma_axial(~valid_cases,:) = NaN;

% Maximum axial stress magnitude
sigma_axial_max = max(abs(sigma_axial),...
                      [],1,'omitnan');

%% SP07.6 - Combined Normal Stress at Shoulder

% Normal stress at opposite extreme bending fibres

sigma_surface_1 = sigma_axial + ...
                  sigma_b_shoulder;       % [Pa]

sigma_surface_2 = sigma_axial - ...
                  sigma_b_shoulder;       % [Pa]

% Maximum absolute normal stress
sigma_normal_max = max(abs(sigma_surface_1),...
                       abs(sigma_surface_2));

% Maximum evaluated normal stress per diameter
[sigma_normal_critical,idx_sigma_normal] = ...
    max(sigma_normal_max,[],1,'omitnan');

%% SP07.7 - Transverse Shear Stress

% Average shoulder shear stress
tau_average = V_shoulder ./ A;            % [Pa]

% Maximum transverse shear stress
% Solid circular cross-section

tau_shoulder = (4/3) .* tau_average;       % [Pa]

% Maximum transverse shear stress anywhere along spindle
tau_max = (4/3) .* V_case_max ./ A;        % [Pa]

% Analytical shear stress verification
tau_check = 16 .* V_case_max ./ ...
            (3 .* pi .* d.^2);            % [Pa]

tau_error = abs(tau_max - tau_check);

assert(all(tau_error(valid_cases,:) < 1e-5,'all'),...
    'Transverse shear stress verification failed.');

% Maximum evaluated shear stress
[tau_critical,idx_tau] = ...
    max(tau_max,[],1,'omitnan');

%% SP07.8 - Torsional Shear Stress

% Preliminary fixed stub axle assumption
% Brake torque reacted through caliper mounting structure
% No drive torque transmitted through spindle

T_spindle = zeros(n_cases,1);             % [N m]

T_spindle(~valid_cases) = NaN;

% Maximum torsional shear at outer surface
tau_torsion = 16 .* T_spindle ./ ...
              (pi .* d.^3);               % [Pa]

%% SP07.9 - Nominal Von Mises Stress

% Extreme bending fibres
% Transverse shear taken as zero at the extreme
% bending fibres in the current planar load cases.

sigma_VM_surface = sqrt(sigma_normal_max.^2 ...
                        + 3 .* tau_torsion.^2);

% Neutral axis
% Bending stress is zero at section centre
% Maximum transverse shear occurs at neutral axis

sigma_VM_centre = sqrt(sigma_axial.^2 ...
                       + 3 .* tau_shoulder.^2);

% Maximum of evaluated shoulder locations
sigma_VM_shoulder = max(sigma_VM_surface,...
                        sigma_VM_centre);

% Maximum evaluated nominal shoulder Von Mises stress
[sigma_VM_critical,idx_VM] = ...
    max(sigma_VM_shoulder,[],1,'omitnan');

% Note:
% Inner bearing axial stress distribution remains TBC.
% Non-planar future load cases require a full
% cross-sectional stress assessment.

%% SP07.10 - Nominal Bending Stress Distribution

% Dimensions:
% Load cases x spatial coordinates x spindle diameters

sigma_b_dist = NaN(n_cases,n_s,n_diameters);

for j = 1:n_diameters

    sigma_b_dist(:,:,j) = M_dist ./ Z(j);

end

%% SP07.11 - Percentage Improvement Relative to OEM

% Reference diameter
d_ref = d_spindle_OEM;                    % [m]

% Identify original spindle diameter
idx_ref = find(abs(d-d_ref) < 1e-9,1);

assert(~isempty(idx_ref),...
    'OEM spindle diameter missing from candidate list.');

% Cross-sectional area increase
A_increase = (A ./ A(idx_ref) - 1) * 100;

% Second moment of area increase
I_increase = (I ./ I(idx_ref) - 1) * 100;

% Section modulus increase
Z_increase = (Z ./ Z(idx_ref) - 1) * 100;

% Bending stress reduction
sigma_b_reduction = ...
    (1 - sigma_b_critical ./ ...
    sigma_b_critical(idx_ref)) * 100;

% Shoulder Von Mises stress reduction
sigma_VM_reduction = ...
    (1 - sigma_VM_critical ./ ...
    sigma_VM_critical(idx_ref)) * 100;

% Maximum shear stress reduction
tau_reduction = ...
    (1 - tau_critical ./ ...
    tau_critical(idx_ref)) * 100;

% Relative flexural rigidity for equal material
EI_relative = I ./ I(idx_ref);           % [-]

%% SP07.12 - Preliminary Material Strength Requirement

% Minimum nominal yield strength for target static FoS
% Stress concentration effects excluded at this stage

Sy_required_shoulder = ...
    FoS_target .* sigma_VM_critical;      % [Pa]

% Bending-only yield strength requirement
Sy_required_bending = ...
    FoS_target .* sigma_b_critical;       % [Pa]

% Preliminary screening requirement
Sy_required_nominal = max(Sy_required_shoulder,...
                          Sy_required_bending);

%% SP07.13 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP07 - NOMINAL SPINDLE STRESS ANALYSIS\n');
fprintf('================================================\n');

fprintf('\nCROSS-SECTIONAL PROPERTIES\n');
fprintf('------------------------------------------------\n');

SP07_SectionProperties = table(...
    diameter_mm',...
    A'*1e6,...
    I'*1e12,...
    J'*1e12,...
    Z'*1e9,...
    'VariableNames',{'Diameter_mm',...
    'Area_mm2','I_mm4','J_mm4','Z_mm3'});

disp(SP07_SectionProperties);

% Generate table column names
diameter_names = compose("D%.0f_mm",diameter_mm);

fprintf('\nMAXIMUM NOMINAL BENDING STRESS [MPa]\n');

SP07_BendingStress = array2table(...
    sigma_b_max / 1e6,...
    'VariableNames',diameter_names);

SP07_BendingStress = addvars(...
    SP07_BendingStress,LoadCase,...
    'Before',1);

disp(SP07_BendingStress);

fprintf('\nSHOULDER BENDING STRESS [MPa]\n');

SP07_ShoulderBending = array2table(...
    sigma_b_shoulder / 1e6,...
    'VariableNames',diameter_names);

SP07_ShoulderBending = addvars(...
    SP07_ShoulderBending,LoadCase,...
    'Before',1);

disp(SP07_ShoulderBending);

fprintf('\nSIGNED SHOULDER AXIAL STRESS [MPa]\n');

SP07_AxialStress = array2table(...
    sigma_axial / 1e6,...
    'VariableNames',diameter_names);

SP07_AxialStress = addvars(...
    SP07_AxialStress,LoadCase,...
    'Before',1);

disp(SP07_AxialStress);

fprintf('\nMAXIMUM TRANSVERSE SHEAR STRESS [MPa]\n');

SP07_ShearStress = array2table(...
    tau_max / 1e6,...
    'VariableNames',diameter_names);

SP07_ShearStress = addvars(...
    SP07_ShearStress,LoadCase,...
    'Before',1);

disp(SP07_ShearStress);

fprintf('\nNOMINAL SHOULDER VON MISES STRESS [MPa]\n');

SP07_VonMises = array2table(...
    sigma_VM_shoulder / 1e6,...
    'VariableNames',diameter_names);

SP07_VonMises = addvars(...
    SP07_VonMises,LoadCase,...
    'Before',1);

disp(SP07_VonMises);

fprintf('\nCRITICAL NOMINAL STRESS COMPARISON\n');

SP07_CriticalStress = table(...
    diameter_mm',...
    sigma_b_critical'/1e6,...
    sigma_axial_max'/1e6,...
    tau_critical'/1e6,...
    sigma_VM_critical'/1e6,...
    Sy_required_nominal'/1e6,...
    'VariableNames',{'Diameter_mm',...
    'MaxBending_MPa',...
    'MaxAxial_MPa',...
    'MaxShear_MPa',...
    'ShoulderVM_MPa',...
    'RequiredYield_MPa'});

disp(SP07_CriticalStress);

fprintf('\nGEOMETRIC IMPROVEMENT RELATIVE TO OEM\n');

SP07_Improvement = table(...
    diameter_mm',...
    A_increase',...
    I_increase',...
    Z_increase',...
    sigma_b_reduction',...
    sigma_VM_reduction',...
    tau_reduction',...
    EI_relative',...
    'VariableNames',{'Diameter_mm',...
    'AreaIncrease_pct',...
    'I_Increase_pct',...
    'Z_Increase_pct',...
    'BendingReduction_pct',...
    'VMReduction_pct',...
    'ShearReduction_pct',...
    'RelativeEI'});

disp(SP07_Improvement);

fprintf('\nCRITICAL LOADING CONDITIONS\n');
fprintf('------------------------------------------------\n');

for j = 1:n_diameters

    fprintf('\nSpindle diameter: %.0f mm\n',diameter_mm(j));

    fprintf('Maximum bending stress:   %.2f MPa\n',...
        sigma_b_critical(j)/1e6);

    fprintf('Critical bending case:    %s\n',...
        LoadCase(idx_sigma_b(j)));

    fprintf('Maximum shear stress:     %.2f MPa\n',...
        tau_critical(j)/1e6);

    fprintf('Critical shear case:      %s\n',...
        LoadCase(idx_tau(j)));

    fprintf('Shoulder Von Mises:       %.2f MPa\n',...
        sigma_VM_critical(j)/1e6);

    fprintf('Critical shoulder case:   %s\n',...
        LoadCase(idx_VM(j)));

    fprintf('Nominal required yield:   %.2f MPa\n',...
        Sy_required_nominal(j)/1e6);

end

fprintf('\nNUMERICAL VERIFICATION\n');
fprintf('------------------------------------------------\n');

fprintf('Bending stress error:     %.3e Pa\n',...
    max(sigma_b_error(valid_cases,:),[],'all'));

fprintf('Shear stress error:       %.3e Pa\n',...
    max(tau_error(valid_cases,:),[],'all'));

fprintf('Evaluated load cases:     %d / %d\n',...
    sum(valid_cases),n_cases);

fprintf('\n------------------------------------------------\n');
fprintf('SP07 - NOMINAL STRESS FORMULA CHECKS PASSED\n');
fprintf('Stress concentration effects excluded.\n');
fprintf('Braking cases require installation geometry.\n');
fprintf('Material and fatigue verification pending.\n');
fprintf('================================================\n');

%% SP07.14 - Nominal Bending Stress Distribution Plot

fig6 = figure('Color','w',...
    'Position',[100 100 1100 600]);

hold on;

% Colour palette
diameter_colours = [
    0.78 0.18 0.18
    0.00 0.55 0.42
    0.10 0.25 0.42
];

% Critical bending moment load case
idx_plot = idx_M_critical;

for j = 1:n_diameters

    plot(s*1000,...
        sigma_b_dist(idx_plot,:,j)/1e6,...
        'LineWidth',2.5,...
        'Color',diameter_colours(j,:),...
        'DisplayName',sprintf('%.0f mm Spindle',...
        diameter_mm(j)));

end

% Inner bearing position
xline(x1*1000,'--','Inner Bearing',...
    'Color',[0.35 0.35 0.35],...
    'LineWidth',1.3,...
    'FontSize',11,...
    'HandleVisibility','off');

% Wheel centreline
xline(e*1000,':','Wheel Centreline',...
    'Color',[0.35 0.35 0.35],...
    'LineWidth',1.3,...
    'FontSize',11,...
    'HandleVisibility','off');

% Critical stress annotations
for j = 1:n_diameters

    stress_peak = sigma_b_critical(j)/1e6;

    plot(s_M_critical*1000,stress_peak,'o',...
        'MarkerSize',8,...
        'MarkerFaceColor',diameter_colours(j,:),...
        'MarkerEdgeColor',diameter_colours(j,:),...
        'HandleVisibility','off');

    text(s_M_critical*1000+2,stress_peak+5,...
        sprintf('%.1f MPa',stress_peak),...
        'Color',diameter_colours(j,:),...
        'FontSize',12,...
        'FontWeight','bold');

end

xlabel('Distance from Spindle Shoulder [mm]');
ylabel('Nominal Bending Stress [MPa]');

title('Influence of Spindle Diameter on Bending Stress');

subtitle(LoadCase(idx_plot));

xlim([0 x2*1000]);

ylim([0 1.20*max(sigma_b_critical)/1e6]);

legend('Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig6,...
    'SP07_Bending_Stress_Distribution.png',...
    'Resolution',600);

exportgraphics(fig6,...
    'SP07_Bending_Stress_Distribution.pdf',...
    'ContentType','vector');

%% SP07.15 - Shoulder Von Mises Stress Comparison

fig7 = figure('Color','w',...
    'Position',[100 100 1100 600]);

% Extract complete load cases
VM_plot = sigma_VM_shoulder(valid_cases,:)/1e6;

labels_plot = erase(LoadCase(valid_cases),...
    ["LC01 - ","LC02 - ","LC03 - ",...
     "LC04 - ","LC05 - "]);

% Grouped bar chart
b = bar(VM_plot,'grouped');

hold on;

for j = 1:n_diameters

    b(j).FaceColor = diameter_colours(j,:);
    b(j).EdgeColor = 'none';

    % Numerical annotations
    text(b(j).XEndPoints,...
        b(j).YEndPoints,...
        compose('%.1f',b(j).YData),...
        'HorizontalAlignment','center',...
        'VerticalAlignment','bottom',...
        'FontSize',10,...
        'FontWeight','bold');

end

xticks(1:length(labels_plot));
xticklabels(labels_plot);

xlabel('Load Case');
ylabel('Nominal Shoulder von Mises Stress [MPa]');

title('Spindle Diameter and Load Case Comparison');

ylim([0 1.20*max(VM_plot,[],'all')]);

legend(compose('%.0f mm Spindle',diameter_mm),...
    'Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'YGrid','on',...
    'XGrid','off',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig7,...
    'SP07_Shoulder_VM_Comparison.png',...
    'Resolution',600);

exportgraphics(fig7,...
    'SP07_Shoulder_VM_Comparison.pdf',...
    'ContentType','vector');

%% SP08.1 - Shoulder Stress Concentration Analysis

% Objective:
% Investigate local stresses at spindle diameter transitions.
%
% Methodology:
% ES3C2 Section 4.4 - Design Factors
% Stepped circular shaft stress concentration correlations
%
% Separate theoretical stress concentration factors:
% Kt_b = Bending stress concentration factor
% Kt_a = Axial stress concentration factor
%
% Linear elastic stress concentration assessment.
% Fatigue notch sensitivity evaluated separately.
%
% All geometry remains provisional.

% Major spindle diameter
D_major = D_upright;                     % [m]

% Minor spindle diameters
d_minor = d;                             % [m]

% Radial shoulder height
h_step = (D_major - d_minor) ./ 2;       % [m]

% Diameter ratio
Dd = D_major ./ d_minor;                 % [-]

% Preliminary fillet radius
r_baseline = r_fillet;                   % [m]

% Additional sensitivity case
r_small = 0.30e-3;                       % [m]

% Identify stepped configurations
has_step = h_step > 1e-12;

% Geometry verification
assert(all(D_major >= d_minor),...
    'Minor diameter exceeds major diameter.');

assert(r_baseline > 0,...
    'Fillet radius must be positive.');

%% SP08.2 - Fillet Radius Investigation

% Include baseline and alternative radii
r_sweep = unique([r_range,r_baseline,r_small]);

% Number of investigated radii
n_radii = length(r_sweep);

% Initialise stress concentration matrices
Kt_b_sweep = NaN(n_diameters,n_radii);

Kt_a_sweep = NaN(n_diameters,n_radii);

% Initialise geometry ratios
rd_sweep = NaN(n_diameters,n_radii);

hr_sweep = NaN(n_diameters,n_radii);

% Geometric feasibility
fillet_valid = false(n_diameters,n_radii);

%% SP08.3 - Theoretical Stress Concentration Factors

% Stepped circular shaft correlation
%
% Kt = C1 + C2*x + C3*x^2 + C4*x^3
%
% x = 2*h_step/D_major
% u = h_step/r
%
% Published correlation range:
% 0.1 <= h_step/r <= 20
%
% Additional geometric constraint:
% r <= h_step for conventional circular shoulder fillet

for j = 1:n_diameters

    % Uniform spindle reference
    if ~has_step(j)

        Kt_b_sweep(j,:) = 1;
        Kt_a_sweep(j,:) = 1;

        fillet_valid(j,:) = true;

        continue

    end

    % Dimensionless shoulder height
    x_ratio = 2*h_step(j)/D_major;

    for k = 1:n_radii

        % Current fillet radius
        r_current = r_sweep(k);

        % Geometric ratios
        rd_sweep(j,k) = r_current/d_minor(j);

        u = h_step(j)/r_current;

        hr_sweep(j,k) = u;

        % Check geometric feasibility
        if r_current > h_step(j) + 1e-12
            continue
        end

        % Check empirical correlation range
        if u < 0.1 || u > 20
            continue
        end

        fillet_valid(j,k) = true;

        % Square root term
        sqrt_u = sqrt(u);

        % Bending stress concentration coefficients
        if u <= 2

            C1b = 0.947 + 1.206*sqrt_u - 0.131*u;

            C2b = 0.022 - 3.405*sqrt_u + 0.915*u;

            C3b = 0.369 + 1.777*sqrt_u - 0.555*u;

            C4b = -0.810 + 0.422*sqrt_u - 0.260*u;

        else

            C1b = 1.232 + 0.832*sqrt_u - 0.008*u;

            C2b = -3.813 + 0.963*sqrt_u - 0.260*u;

            C3b = 7.423 - 4.868*sqrt_u + 0.869*u;

            C4b = -3.839 + 3.070*sqrt_u - 0.600*u;

        end

        % Theoretical bending stress concentration
        Kt_b_sweep(j,k) = C1b ...
                        + C2b*x_ratio ...
                        + C3b*x_ratio^2 ...
                        + C4b*x_ratio^3;

        % Axial stress concentration coefficients
        if u <= 2

            C1a = 0.926 + 1.157*sqrt_u - 0.099*u;

            C2a = 0.012 - 3.036*sqrt_u + 0.961*u;

            C3a = -0.302 + 3.977*sqrt_u - 1.744*u;

            C4a = 0.365 - 2.098*sqrt_u + 0.878*u;

        else

            C1a = 1.200 + 0.860*sqrt_u - 0.022*u;

            C2a = -1.805 - 0.346*sqrt_u - 0.038*u;

            C3a = 2.198 - 0.486*sqrt_u + 0.165*u;

            C4a = -0.593 - 0.028*sqrt_u - 0.106*u;

        end

        % Theoretical axial stress concentration
        Kt_a_sweep(j,k) = C1a ...
                        + C2a*x_ratio ...
                        + C3a*x_ratio^2 ...
                        + C4a*x_ratio^3;

    end

end

%% SP08.4 - Baseline Stress Concentration Factors

% Locate baseline radius
[~,idx_r_baseline] = min(abs(r_sweep-r_baseline));

% Locate alternative radius
[~,idx_r_small] = min(abs(r_sweep-r_small));

% Extract baseline stress concentration factors
Kt_b = Kt_b_sweep(:,idx_r_baseline)';

Kt_a = Kt_a_sweep(:,idx_r_baseline)';

% Extract alternative stress concentration factors
Kt_b_small = Kt_b_sweep(:,idx_r_small)';

Kt_a_small = Kt_a_sweep(:,idx_r_small)';

% Baseline geometric ratios
rd_baseline = r_baseline ./ d_minor;

hr_baseline = h_step ./ r_baseline;

% Ratios not applicable to uniform spindle
rd_baseline(~has_step) = NaN;
hr_baseline(~has_step) = NaN;

% Remaining radial shoulder land
shoulder_land = h_step - r_baseline;

shoulder_land(~has_step) = NaN;

% Flag configurations with no remaining flat shoulder
if any(shoulder_land(has_step) <= 1e-12)

    warning(['One or more fillets consume the full ',...
        'radial shoulder height. Review bearing ',...
        'seating and spacer geometry.']);

end

%% SP08.5 - Local Shoulder Stress Analysis

% Local bending stress
sigma_b_local = sigma_b_shoulder .* Kt_b; % [Pa]

% Local axial stress
sigma_a_local = sigma_axial .* Kt_a;      % [Pa]

% Local normal stress on opposite bending fibres
sigma_local_1 = sigma_a_local + sigma_b_local;

sigma_local_2 = sigma_a_local - sigma_b_local;

% Peak local normal stress magnitude
sigma_local = max(abs(sigma_local_1),...
                  abs(sigma_local_2));

% Preliminary local surface equivalent stress
% Assumes negligible transmitted torque and local
% uniaxial surface stress approximation.
% Exact fillet multiaxial stress requires FEA.

sigma_VM_local = sigma_local;             % [Pa]

% Maximum local shoulder stress per configuration
[sigma_local_max,idx_local] = ...
    max(sigma_VM_local,[],1,'omitnan');

% Stress increase relative to nominal shoulder stress
local_stress_increase = ...
    (sigma_local_max ./ sigma_VM_critical - 1)*100;

% Required yield strength at target FoS
Sy_required_local = FoS_target .* sigma_local_max;

% Include nominal bending away from shoulder
Sy_required_screen = FoS_target .* ...
    max(sigma_local_max,sigma_b_critical);

%% SP08.6 - Alternative Fillet Radius Assessment

% Evaluate smaller fillet radius

sigma_b_local_small = sigma_b_shoulder .* Kt_b_small;

sigma_a_local_small = sigma_axial .* Kt_a_small;

sigma_local_small = max(...
    abs(sigma_a_local_small + sigma_b_local_small),...
    abs(sigma_a_local_small - sigma_b_local_small));

% Maximum local stress
sigma_small_max = max(sigma_local_small,...
                      [],1,'omitnan');

% Required yield strength
Sy_required_small = FoS_target .* sigma_small_max;

% Stress increase due to smaller fillet
fillet_stress_increase = ...
    (sigma_small_max ./ sigma_local_max - 1)*100;

% Uniform spindle has no fillet
fillet_stress_increase(~has_step) = NaN;

%% SP08.7 - Parametric Local Stress Investigation

% Initialise local stress sensitivity matrix
sigma_radius_sweep = NaN(n_diameters,n_radii);

% Loop through candidate spindle diameters
for j = 1:n_diameters

    for k = 1:n_radii

        % Exclude infeasible geometries
        if ~fillet_valid(j,k)
            continue
        end

        % Local bending stress
        sb_current = sigma_b_shoulder(:,j) ...
                     .* Kt_b_sweep(j,k);

        % Local axial stress
        sa_current = sigma_axial(:,j) ...
                     .* Kt_a_sweep(j,k);

        % Maximum local normal stress magnitude
        stress_current = max(...
            abs(sa_current + sb_current),...
            abs(sa_current - sb_current));

        % Critical evaluated stress
        sigma_radius_sweep(j,k) = ...
            max(stress_current,[],'omitnan');

    end

end

% Required yield strength sensitivity
Sy_radius_sweep = FoS_target .* sigma_radius_sweep;

%% SP08.8 - Numerical Verification

% Verify theoretical stress concentration factors
assert(all(Kt_b_sweep(fillet_valid) >= 1),...
    'Unexpected bending stress concentration factor.');

assert(all(Kt_a_sweep(fillet_valid) >= 1),...
    'Unexpected axial stress concentration factor.');

% Verify uniform spindle reference
assert(all(Kt_b(~has_step) == 1),...
    'Uniform spindle bending factor should equal one.');

assert(all(Kt_a(~has_step) == 1),...
    'Uniform spindle axial factor should equal one.');

% Check baseline calculations against sensitivity sweep
stress_check_error = abs(...
    sigma_radius_sweep(:,idx_r_baseline)' ...
    - sigma_local_max);

valid_config = isfinite(stress_check_error);

assert(all(stress_check_error(valid_config) < 1e-5),...
    'Local stress sweep consistency check failed.');

%% SP08.9 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP08 - SHOULDER STRESS CONCENTRATION\n');
fprintf('================================================\n');

fprintf('\nSHOULDER GEOMETRY\n');
fprintf('------------------------------------------------\n');

fprintf('Major diameter:           %.2f mm\n',...
    D_major*1000);

fprintf('Baseline fillet radius:   %.2f mm\n',...
    r_baseline*1000);

fprintf('Alternative radius:       %.2f mm\n',...
    r_small*1000);

SP08_Geometry = table(...
    diameter_mm',...
    h_step'*1000,...
    shoulder_land'*1000,...
    Dd',...
    rd_baseline',...
    hr_baseline',...
    'VariableNames',{'Diameter_mm',...
    'StepHeight_mm','FlatLand_mm',...
    'D_d','r_d','h_r'});

disp(SP08_Geometry);

fprintf('\nSTRESS CONCENTRATION FACTORS\n');

SP08_ConcentrationFactors = table(...
    diameter_mm',...
    Kt_b',...
    Kt_a',...
    Kt_b_small',...
    Kt_a_small',...
    'VariableNames',{'Diameter_mm',...
    'Kt_Bending_1mm','Kt_Axial_1mm',...
    'Kt_Bending_03mm','Kt_Axial_03mm'});

disp(SP08_ConcentrationFactors);

fprintf('\nLOCAL SHOULDER STRESS [MPa]\n');

SP08_LocalStress = array2table(...
    sigma_VM_local/1e6,...
    'VariableNames',diameter_names);

SP08_LocalStress = addvars(...
    SP08_LocalStress,LoadCase,...
    'Before',1);

disp(SP08_LocalStress);

fprintf('\nNOMINAL AND LOCAL STRESS COMPARISON\n');

SP08_StressComparison = table(...
    diameter_mm',...
    sigma_VM_critical'/1e6,...
    sigma_local_max'/1e6,...
    local_stress_increase',...
    Sy_required_screen'/1e6,...
    'VariableNames',{'Diameter_mm',...
    'Nominal_MPa','Local_MPa',...
    'Increase_pct','RequiredYield_MPa'});

disp(SP08_StressComparison);

fprintf('\nFILLET RADIUS COMPARISON\n');

SP08_FilletComparison = table(...
    diameter_mm',...
    sigma_local_max'/1e6,...
    sigma_small_max'/1e6,...
    fillet_stress_increase',...
    Sy_required_small'/1e6,...
    'VariableNames',{'Diameter_mm',...
    'Stress_1mm_MPa','Stress_03mm_MPa',...
    'Increase_pct','Yield_03mm_MPa'});

disp(SP08_FilletComparison);

fprintf('\nCRITICAL LOCAL STRESSES\n');
fprintf('------------------------------------------------\n');

for j = 1:n_diameters

    fprintf('\nSpindle diameter: %.0f mm\n',...
        diameter_mm(j));

    fprintf('Bending Kt:               %.3f [-]\n',...
        Kt_b(j));

    fprintf('Axial Kt:                 %.3f [-]\n',...
        Kt_a(j));

    fprintf('Peak local stress:        %.2f MPa\n',...
        sigma_local_max(j)/1e6);

    fprintf('Required yield strength:  %.2f MPa\n',...
        Sy_required_screen(j)/1e6);

    if isfinite(sigma_local_max(j))

        fprintf('Critical load case:       %s\n',...
            LoadCase(idx_local(j)));

    end

end

fprintf('\nNUMERICAL VERIFICATION\n');
fprintf('------------------------------------------------\n');

fprintf('Maximum consistency error: %.3e Pa\n',...
    max(stress_check_error,[],'omitnan'));

fprintf('Evaluated load cases:      %d / %d\n',...
    sum(valid_cases),n_cases);

fprintf('\n------------------------------------------------\n');
fprintf('SP08 - FORMULA CONSISTENCY CHECKS PASSED\n');
fprintf('Bearing seating geometry remains provisional.\n');
fprintf('Braking load cases outstanding.\n');
fprintf('Local elastic stress estimates only.\n');
fprintf('================================================\n');

%% SP08.10 - Stress Concentration Factor Sensitivity

fig8 = figure('Color','w',...
    'Position',[100 100 1100 600]);

hold on;

for j = 1:n_diameters

    if has_step(j)

        plot(r_sweep*1000,Kt_b_sweep(j,:),...
            'LineWidth',2.5,...
            'Color',diameter_colours(j,:),...
            'DisplayName',sprintf('%.0f mm Spindle',...
            diameter_mm(j)));

    end

end

% Uniform spindle reference
yline(1,'--','Uniform Spindle',...
    'Color',diameter_colours(3,:),...
    'LineWidth',1.8,...
    'FontSize',12,...
    'HandleVisibility','off');

% Baseline radius
xline(r_baseline*1000,'--','Baseline Radius',...
    'Color',[0.35 0.35 0.35],...
    'LineWidth',1.3,...
    'FontSize',11,...
    'HandleVisibility','off');

% Smaller radius reference
xline(r_small*1000,':','0.3 mm Radius',...
    'Color',[0.35 0.35 0.35],...
    'LineWidth',1.3,...
    'FontSize',11,...
    'HandleVisibility','off');

xlabel('Shoulder Fillet Radius [mm]');
ylabel('Bending Stress Concentration Factor, K_t [-]');

title('Influence of Fillet Radius on Stress Concentration');

xlim([0 2.1]);
ylim([0.9 3.5]);

legend('Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig8,...
    'SP08_Stress_Concentration.png',...
    'Resolution',600);

exportgraphics(fig8,...
    'SP08_Stress_Concentration.pdf',...
    'ContentType','vector');

%% SP08.11 - Local Stress Sensitivity

fig9 = figure('Color','w',...
    'Position',[100 100 1100 600]);

hold on;

for j = 1:n_diameters

    plot(r_sweep*1000,...
        sigma_radius_sweep(j,:)/1e6,...
        'LineWidth',2.5,...
        'Color',diameter_colours(j,:),...
        'DisplayName',sprintf('%.0f mm Spindle',...
        diameter_mm(j)));

end

% Baseline radius reference
xline(r_baseline*1000,'--','Baseline Radius',...
    'Color',[0.35 0.35 0.35],...
    'LineWidth',1.3,...
    'FontSize',11,...
    'HandleVisibility','off');

xlabel('Shoulder Fillet Radius [mm]');
ylabel('Peak Local Normal Stress [MPa]');

title('Influence of Shoulder Geometry on Local Spindle Stress');

xlim([0 2.1]);

ylim([0 1.15*max(sigma_radius_sweep,...
    [],'all','omitnan')/1e6]);

legend('Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig9,...
    'SP08_Local_Stress_Sensitivity.png',...
    'Resolution',600);

exportgraphics(fig9,...
    'SP08_Local_Stress_Sensitivity.pdf',...
    'ContentType','vector');
%% SP09.1 - Material Selection and Static Strength Assessment

% Objective:
% Evaluate candidate spindle materials based on:
% - Static strength
% - Factor of safety
% - Component mass
% - Specific strength
% - Specific stiffness
% - Flexural rigidity
%
% Material properties are preliminary datasheet values.
% Confirm material certification and supply condition
% before manufacture.
%
% SP08 local stress results must be available.

%% SP09.2 - Material Database

Material = [
    "EN8 Normalised"
    "EN19T"
    "EN24T"
    "EN24V"
    "Aluminium 6082-T6"
    "Aluminium 7075-T6"
];

% Minimum yield or proof strength [Pa]
% EN8: Macsteel 080M40 normalised
% EN19T: D.A. Cooper 709M40
% EN24T/V: D.A. Cooper 817M40
% 6082-T6: Gould Alloys
% 7075-T6: Durbin Metals drawn bar

Sy = [
    280
    700
    635
    835
    250
    480
] * 1e6;

% Young's modulus [Pa]
E_mat = [
    205
    205
    205
    205
    70
    72
] * 1e9;

% Density [kg/m^3]
rho_mat = [
    7850
    7850
    7850
    7850
    2700
    2800
];

% Poisson's ratio - representative values [-]
nu_mat = [
    0.30
    0.30
    0.30
    0.30
    0.33
    0.33
];

% Number of candidate materials
n_materials = length(Material);

% Material property verification
assert(all(Sy > 0),...
    'Invalid material strength.');

assert(all(E_mat > 0),...
    'Invalid Youngs modulus.');

assert(all(rho_mat > 0),...
    'Invalid material density.');

assert(all(nu_mat > 0 & nu_mat < 0.5),...
    'Invalid Poissons ratio.');

%% SP09.3 - Specific Material Properties

% Specific strength [N m/kg]
specific_strength = Sy ./ rho_mat;

% Specific stiffness [N m/kg]
specific_stiffness = E_mat ./ rho_mat;

% Shear modulus [Pa]
G_mat = E_mat ./ (2 .* (1 + nu_mat));

% Material allowable stress [Pa]
sigma_allowable = Sy ./ FoS_target;

%% SP09.4 - Governing Evaluated Stresses

% Baseline fillet radius
% Compare shoulder local stress against nominal
% bending stress elsewhere along spindle.

sigma_design = max(sigma_local_max,...
                   sigma_b_critical);

% Alternative smaller fillet radius
sigma_design_small = max(sigma_small_max,...
                         sigma_b_critical);

% Preserve unavailable configurations
sigma_design(~isfinite(sigma_local_max)) = NaN;

sigma_design_small(~isfinite(sigma_small_max)) = NaN;

% Nominal stress comparison without concentration
sigma_design_nominal = max(sigma_VM_critical,...
                           sigma_b_critical);

%% SP09.5 - Static Factor of Safety

% Rows = candidate materials
% Columns = spindle diameters

% Nominal factor of safety
FoS_nominal = Sy ./ sigma_design_nominal;

% Local factor of safety - baseline fillet
FoS_local = Sy ./ sigma_design;

% Local factor of safety - smaller fillet
FoS_small = Sy ./ sigma_design_small;

% Percentage reduction in FoS due to concentration
FoS_reduction = (1 - FoS_local ./ ...
                 FoS_nominal) * 100;

% Percentage strength utilisation relative to yield
yield_utilisation = sigma_design ./ Sy * 100;

% Utilisation relative to allowable stress
allowable_utilisation = sigma_design ./ ...
                        sigma_allowable * 100;

% Margin of safety relative to target
MoS = FoS_local ./ FoS_target - 1;      % [-]

% Preliminary static screening
strength_check = FoS_local >= FoS_target;

strength_check_small = FoS_small >= FoS_target;

%% SP09.6 - Material Strength Deficit

% Required yield strength [Pa]
Sy_required = FoS_target .* sigma_design;

% Required yield strength - smaller fillet [Pa]
Sy_required_small_mat = FoS_target .* ...
                        sigma_design_small;

% Positive value = available strength margin
% Negative value = material strength deficit

Sy_margin = Sy - Sy_required;           % [Pa]

Sy_margin_small = Sy - ...
                  Sy_required_small_mat; % [Pa]

%% SP09.7 - Preliminary Spindle Mass Investigation

% Comparative cylindrical spindle segment
% Shoulder to outer bearing centre
%
% Excludes:
% - Upright attachment
% - Threaded end
% - Retention hardware
% - Shoulder volume
% - Fillet volume
% - Bearing mass

L_mass = x2;                            % [m]

% Cylindrical segment volume
V_spindle = A .* L_mass;                % [m^3]

% Candidate masses
m_spindle = rho_mat .* V_spindle;       % [kg]

% Convert to grams
m_spindle_g = m_spindle * 1000;         % [g]

% Reference configuration
% EN8 steel with original 12 mm diameter
idx_steel_ref = 1;

m_ref = m_spindle(idx_steel_ref,idx_ref);

% Percentage saving relative to reference
mass_saving = (1 - m_spindle ./ m_ref) * 100;

% Absolute segment mass saving
mass_saving_g = (m_ref - m_spindle) * 1000;

% Combined mass change across two front spindles
mass_saving_front = 2 .* mass_saving_g; % [g]

%% SP09.8 - Flexural Rigidity Assessment

% Flexural rigidity
EI_mat = E_mat .* I;                    % [N m^2]

% Reference flexural rigidity
EI_ref = EI_mat(idx_steel_ref,idx_ref);

% Relative bending stiffness
EI_ratio = EI_mat ./ EI_ref;            % [-]

% Percentage change in bending stiffness
EI_change = (EI_ratio - 1) * 100;       % [%]

% Relative bending deflection
% Identical loading and uniform section length

deflection_ratio = EI_ref ./ EI_mat;    % [-]

% Percentage reduction in deflection
deflection_reduction = ...
    (1 - deflection_ratio) * 100;        % [%]

% Flexural rigidity per unit mass
EI_per_mass = EI_mat ./ m_spindle;      % [N m^2/kg]

%% SP09.9 - Preliminary Screening Status

% Static strength assessment only.
% Does not establish full component suitability.

Status_baseline = repmat("BELOW TARGET",...
                         n_materials,n_diameters);

Status_small = repmat("BELOW TARGET",...
                      n_materials,n_diameters);

Status_baseline(strength_check) = "MEETS TARGET";

Status_small(strength_check_small) = "MEETS TARGET";

Status_baseline(~isfinite(FoS_local)) = "TBC";

Status_small(~isfinite(FoS_small)) = "TBC";

%% SP09.10 - Combined Material and Geometry Table

% Generate material-diameter combinations
[mat_idx,dia_idx] = ndgrid(1:n_materials,...
                          1:n_diameters);

% Convert indices into column vectors
mat_idx = mat_idx(:);
dia_idx = dia_idx(:);

% Extract material names
Material_combination = Material(mat_idx);

% Extract corresponding spindle diameters
Diameter_combination = reshape(...
    diameter_mm(dia_idx),[],1);

% Create comprehensive comparison table
SP09_DesignMatrix = table(...
    Material_combination,...
    Diameter_combination,...
    reshape(FoS_nominal,[],1),...
    reshape(FoS_local,[],1),...
    reshape(FoS_small,[],1),...
    reshape(m_spindle_g,[],1),...
    reshape(mass_saving,[],1),...
    reshape(EI_ratio,[],1),...
    reshape(deflection_ratio,[],1),...
    reshape(Sy_margin/1e6,[],1),...
    reshape(Status_baseline,[],1),...
    reshape(Status_small,[],1),...
    'VariableNames',{...
    'Material',...
    'Diameter_mm',...
    'NominalFoS',...
    'BaselineFoS',...
    'SmallFilletFoS',...
    'SegmentMass_g',...
    'MassSaving_pct',...
    'RelativeEI',...
    'RelativeDeflection',...
    'StrengthMargin_MPa',...
    'BaselineStatus',...
    'SmallFilletStatus'});

% Filter configurations meeting preliminary static target
SP09_Shortlist = SP09_DesignMatrix(...
    SP09_DesignMatrix.BaselineFoS >= FoS_target,:);

% Sort shortlisted configurations by mass
SP09_Shortlist = sortrows(SP09_Shortlist,...
                          'SegmentMass_g','ascend');

%% SP09.11 - Numerical Verification

% Verify factor of safety calculation
FoS_check = 1 ./ (sigma_design ./ Sy);

FoS_error = abs(FoS_local - FoS_check);

% Verify mass calculation
m_check = rho_mat .* ...
          (pi .* d.^2 ./ 4) .* L_mass;

mass_error = abs(m_spindle - m_check);

% Verify flexural rigidity ratios
EI_error = abs(EI_ratio .* deflection_ratio - 1);

assert(all(FoS_error(isfinite(FoS_error)) < 1e-10),...
    'Factor of safety consistency check failed.');

assert(all(mass_error < 1e-12,'all'),...
    'Mass calculation verification failed.');

assert(all(EI_error < 1e-10,'all'),...
    'Flexural rigidity verification failed.');

%% SP09.12 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP09 - MATERIAL SELECTION AND STATIC STRENGTH\n');
fprintf('================================================\n');

fprintf('\nMATERIAL PROPERTIES\n');
fprintf('------------------------------------------------\n');

SP09_MaterialProperties = table(...
    Material,...
    Sy/1e6,...
    E_mat/1e9,...
    rho_mat,...
    nu_mat,...
    G_mat/1e9,...
    sigma_allowable/1e6,...
    'VariableNames',{'Material',...
    'Yield_MPa',...
    'YoungsModulus_GPa',...
    'Density_kgm3',...
    'PoissonRatio',...
    'ShearModulus_GPa',...
    'AllowableStress_MPa'});

disp(SP09_MaterialProperties);

fprintf('\nSPECIFIC MATERIAL PROPERTIES\n');

SP09_SpecificProperties = table(...
    Material,...
    specific_strength/1000,...
    specific_stiffness/1e6,...
    'VariableNames',{'Material',...
    'SpecificStrength_kNmkg',...
    'SpecificStiffness_MNmkg'});

disp(SP09_SpecificProperties);

fprintf('\nNOMINAL FACTOR OF SAFETY [-]\n');

SP09_NominalFoS = array2table(...
    FoS_nominal,...
    'VariableNames',diameter_names);

SP09_NominalFoS = addvars(...
    SP09_NominalFoS,Material,'Before',1);

disp(SP09_NominalFoS);

fprintf('\nLOCAL FACTOR OF SAFETY - BASELINE FILLET [-]\n');

SP09_LocalFoS = array2table(...
    FoS_local,...
    'VariableNames',diameter_names);

SP09_LocalFoS = addvars(...
    SP09_LocalFoS,Material,'Before',1);

disp(SP09_LocalFoS);

fprintf('\nLOCAL FACTOR OF SAFETY - SMALL FILLET [-]\n');

SP09_SmallFoS = array2table(...
    FoS_small,...
    'VariableNames',diameter_names);

SP09_SmallFoS = addvars(...
    SP09_SmallFoS,Material,'Before',1);

disp(SP09_SmallFoS);

fprintf('\nPRELIMINARY SEGMENT MASS [g]\n');

SP09_Mass = array2table(...
    m_spindle_g,...
    'VariableNames',diameter_names);

SP09_Mass = addvars(...
    SP09_Mass,Material,'Before',1);

disp(SP09_Mass);

fprintf('\nRELATIVE FLEXURAL RIGIDITY [-]\n');

SP09_Stiffness = array2table(...
    EI_ratio,...
    'VariableNames',diameter_names);

SP09_Stiffness = addvars(...
    SP09_Stiffness,Material,'Before',1);

disp(SP09_Stiffness);

fprintf('\nMASS SAVING RELATIVE TO 12mm STEEL [%%]\n');

SP09_MassSaving = array2table(...
    mass_saving,...
    'VariableNames',diameter_names);

SP09_MassSaving = addvars(...
    SP09_MassSaving,Material,'Before',1);

disp(SP09_MassSaving);

fprintf('\nPRELIMINARY STATIC STRENGTH SHORTLIST\n');
fprintf('------------------------------------------------\n');

disp(SP09_Shortlist);

fprintf('\nDESIGN SCREENING SUMMARY\n');
fprintf('------------------------------------------------\n');

fprintf('Target factor of safety:  %.2f [-]\n',...
    FoS_target);

fprintf('Materials investigated:   %d\n',...
    n_materials);

fprintf('Diameters investigated:   %d\n',...
    n_diameters);

fprintf('Total combinations:       %d\n',...
    n_materials*n_diameters);

fprintf('Baseline target met:      %d\n',...
    sum(strength_check,'all'));

fprintf('Small fillet target met:  %d\n',...
    sum(strength_check_small,'all'));

fprintf('Evaluated load cases:     %d / %d\n',...
    sum(valid_cases),n_cases);

fprintf('\nNUMERICAL VERIFICATION\n');

fprintf('FoS calculation error:    %.3e\n',...
    max(FoS_error,[],'all','omitnan'));

fprintf('Mass calculation error:   %.3e kg\n',...
    max(mass_error,[],'all'));

fprintf('Stiffness ratio error:    %.3e\n',...
    max(EI_error,[],'all'));

fprintf('\n------------------------------------------------\n');
fprintf('SP09 - MATERIAL SCREENING COMPLETED\n');
fprintf('Preliminary static assessment only.\n');
fprintf('Outstanding load cases and fatigue checks remain.\n');
fprintf('Confirm material grade and supply condition.\n');
fprintf('================================================\n');

%% SP09.13 - Material Factor of Safety Comparison

fig10 = figure('Color','w',...
    'Position',[100 100 1250 650]);

b = bar(FoS_local,'grouped');

hold on;

for j = 1:n_diameters

    b(j).FaceColor = diameter_colours(j,:);
    b(j).EdgeColor = 'none';

    text(b(j).XEndPoints,...
        b(j).YEndPoints,...
        compose('%.2f',b(j).YData),...
        'HorizontalAlignment','center',...
        'VerticalAlignment','bottom',...
        'FontSize',10,...
        'FontWeight','bold');

end

% Factor of safety design target
yline(FoS_target,'k--',...
    sprintf('Target FoS = %.1f',FoS_target),...
    'LineWidth',1.8,...
    'FontSize',12,...
    'FontWeight','bold',...
    'LabelHorizontalAlignment','left',...
    'HandleVisibility','off');

% Yield onset reference
yline(1,':',...
    'Yield Onset',...
    'Color',[0.60 0.10 0.10],...
    'LineWidth',1.5,...
    'FontSize',11,...
    'HandleVisibility','off');

xticks(1:n_materials);
xticklabels(Material);
xtickangle(15);

xlabel('Candidate Material');
ylabel('Preliminary Static Factor of Safety [-]');

title('Influence of Material and Spindle Diameter on Static Strength');

subtitle(sprintf(...
    'Baseline Fillet Radius = %.2f mm | Evaluated Cases = %d/%d',...
    r_baseline*1000,sum(valid_cases),n_cases));

ylim([0 1.18*max(FoS_local,[],'all','omitnan')]);

legend(compose('%.0f mm Spindle',diameter_mm),...
    'Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'YGrid','on',...
    'XGrid','off',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig10,...
    'SP09_Material_FoS.png',...
    'Resolution',600);

exportgraphics(fig10,...
    'SP09_Material_FoS.pdf',...
    'ContentType','vector');

%% SP09.14 - Strength and Mass Design Space

fig11 = figure('Color','w',...
    'Position',[100 100 1200 650]);

hold on;

material_colours = [
    0.40 0.40 0.40
    0.10 0.25 0.42
    0.00 0.55 0.42
    0.48 0.22 0.65
    0.90 0.55 0.10
    0.78 0.18 0.18
];

marker_types = {'o','s','^'};

for i = 1:n_materials

    % Link configurations for same material
    plot(m_spindle_g(i,:),FoS_local(i,:),...
        '-',...
        'Color',material_colours(i,:),...
        'LineWidth',1.2,...
        'HandleVisibility','off');

    for j = 1:n_diameters

        if j == 1

            scatter(m_spindle_g(i,j),...
                FoS_local(i,j),...
                110,...
                material_colours(i,:),...
                marker_types{j},...
                'filled',...
                'DisplayName',Material(i));

        else

            scatter(m_spindle_g(i,j),...
                FoS_local(i,j),...
                110,...
                material_colours(i,:),...
                marker_types{j},...
                'filled',...
                'HandleVisibility','off');

        end

    end

end

% Factor of safety target
yline(FoS_target,'k--',...
    sprintf('Target FoS = %.1f',FoS_target),...
    'LineWidth',1.8,...
    'FontSize',12,...
    'HandleVisibility','off');

% Reference mass
xline(m_ref*1000,':',...
    '12 mm Steel Reference',...
    'Color',[0.35 0.35 0.35],...
    'LineWidth',1.5,...
    'FontSize',11,...
    'HandleVisibility','off');

xlabel('Cylindrical Spindle Segment Mass [g]');
ylabel('Preliminary Static Factor of Safety [-]');

title('Spindle Material Selection: Strength and Mass');

subtitle('Circle = 12 mm | Square = 15 mm | Triangle = 17 mm');

ylim([0 1.15*max(FoS_local,[],'all','omitnan')]);

xlim([0 1.15*max(m_spindle_g,[],'all')]);

legend('Location','eastoutside',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig11,...
    'SP09_Strength_Mass_Design_Space.png',...
    'Resolution',600);

exportgraphics(fig11,...
    'SP09_Strength_Mass_Design_Space.pdf',...
    'ContentType','vector');

%% SP09.15 - Export Material Selection Results

writetable(SP09_MaterialProperties,...
    'SP09_Material_Properties.csv');

writetable(SP09_DesignMatrix,...
    'SP09_Design_Matrix.csv');

writetable(SP09_Shortlist,...
    'SP09_Static_Strength_Shortlist.csv');
%% SP10.1 - Preliminary Fatigue Loading Assessment

% Objective:
% Determine signed stress ranges, mean stresses and
% alternating stresses under evaluated loading conditions.
%
% Stationary spindle:
% Stress variation arises from vehicle manoeuvres.
%
% This assessment establishes fatigue loading demand.
% Fatigue life and fatigue FoS remain outstanding.
%
% Assumptions:
% - Linear elastic stress response
% - Fixed material points at opposite shoulder fibres
% - Evaluated planar load cases only
% - Theoretical elastic stress concentration factors
% - No transmitted spindle torque

%% SP10.2 - Identify Applicable Loading Conditions

% Restrict this assessment to planar loading
% Future combined-plane cases require angular
% stress recovery around shaft circumference.

fatigue_cases = valid_cases & ...
                abs(Mz_shoulder) < 1e-9;

assert(sum(fatigue_cases) >= 2,...
    'Insufficient valid fatigue loading conditions.');

FatigueLoadCase = LoadCase(fatigue_cases);

% Signed bending moments
M_fatigue = Mx_shoulder(fatigue_cases);    % [N m]

% Signed axial loading
Fa_fatigue = Fy(fatigue_cases);            % [N]

%% SP10.3 - Signed Nominal Stress Recovery

% Preserve bending moment direction
sigma_b_signed = M_fatigue ./ Z;           % [Pa]

% Signed axial stress
sigma_a_signed = Fa_fatigue ./ A;          % [Pa]

% Opposite material points on spindle surface
sigma_nom_point_A = sigma_a_signed ...
                    + sigma_b_signed;

sigma_nom_point_B = sigma_a_signed ...
                    - sigma_b_signed;

%% SP10.4 - Local Elastic Stress Recovery

% Baseline shoulder fillet radius
sigma_b_fatigue = sigma_b_signed .* Kt_b;

sigma_a_fatigue = sigma_a_signed .* Kt_a;

% Local signed stresses
sigma_point_A = sigma_a_fatigue ...
                + sigma_b_fatigue;

sigma_point_B = sigma_a_fatigue ...
                - sigma_b_fatigue;

%% SP10.5 - Maximum and Minimum Stress

% Material point A
[sigma_max_A,idx_max_A] = ...
    max(sigma_point_A,[],1);

[sigma_min_A,idx_min_A] = ...
    min(sigma_point_A,[],1);

% Material point B
[sigma_max_B,idx_max_B] = ...
    max(sigma_point_B,[],1);

[sigma_min_B,idx_min_B] = ...
    min(sigma_point_B,[],1);

%% SP10.6 - Mean and Alternating Stress

% Point A stress range
sigma_range_A = sigma_max_A - sigma_min_A;

% Point B stress range
sigma_range_B = sigma_max_B - sigma_min_B;

% Mean stress
sigma_mean_A = (sigma_max_A + sigma_min_A) ./ 2;

sigma_mean_B = (sigma_max_B + sigma_min_B) ./ 2;

% Alternating stress
sigma_alt_A = sigma_range_A ./ 2;

sigma_alt_B = sigma_range_B ./ 2;

% Stress ratios
R_stress_A = sigma_min_A ./ sigma_max_A;

R_stress_B = sigma_min_B ./ sigma_max_B;

% Protect against division by zero
R_stress_A(abs(sigma_max_A) < 1e-9) = NaN;

R_stress_B(abs(sigma_max_B) < 1e-9) = NaN;

%% SP10.7 - Governing Alternating Stress

% Identify larger alternating stress demand
sigma_alt_design = max(sigma_alt_A,...
                       sigma_alt_B);

% Maximum evaluated stress range
sigma_range_design = max(sigma_range_A,...
                         sigma_range_B);

% Maximum tensile mean stress
sigma_mean_tensile = max(sigma_mean_A,...
                         sigma_mean_B);

% Stress reversal assessment
reversal_A = sigma_min_A < 0 & sigma_max_A > 0;

reversal_B = sigma_min_B < 0 & sigma_max_B > 0;

%% SP10.8 - Small Fillet Sensitivity

% Alternative 0.3 mm fillet radius
sigma_b_fatigue_small = sigma_b_signed .* Kt_b_small;

sigma_a_fatigue_small = sigma_a_signed .* Kt_a_small;

% Signed stress at opposite material points
sigma_A_small = sigma_a_fatigue_small ...
                + sigma_b_fatigue_small;

sigma_B_small = sigma_a_fatigue_small ...
                - sigma_b_fatigue_small;

% Alternating stress at point A
sigma_alt_A_small = ...
    (max(sigma_A_small,[],1) ...
    - min(sigma_A_small,[],1)) ./ 2;

% Alternating stress at point B
sigma_alt_B_small = ...
    (max(sigma_B_small,[],1) ...
    - min(sigma_B_small,[],1)) ./ 2;

% Governing alternating stress
sigma_alt_small = max(sigma_alt_A_small,...
                      sigma_alt_B_small);

% Percentage increase due to smaller fillet
fatigue_fillet_increase = ...
    (sigma_alt_small ./ sigma_alt_design - 1)*100;

% Uniform spindle has no shoulder fillet
fatigue_fillet_increase(~has_step) = NaN;

%% SP10.9 - Diameter Sensitivity

% Percentage reduction relative to 12 mm spindle
fatigue_reduction = ...
    (1 - sigma_alt_design ./ ...
    sigma_alt_design(idx_ref))*100;

% Relative stress range
relative_stress_range = ...
    sigma_range_design ./ ...
    sigma_range_design(idx_ref);

%% SP10.10 - Numerical Verification

% Reconstruct maximum stress
sigma_max_check_A = sigma_mean_A + sigma_alt_A;

% Reconstruct minimum stress
sigma_min_check_A = sigma_mean_A - sigma_alt_A;

% Reconstruction errors
max_reconstruction_error = ...
    abs(sigma_max_check_A - sigma_max_A);

min_reconstruction_error = ...
    abs(sigma_min_check_A - sigma_min_A);

assert(all(max_reconstruction_error < 1e-5),...
    'Maximum stress reconstruction failed.');

assert(all(min_reconstruction_error < 1e-5),...
    'Minimum stress reconstruction failed.');

assert(all(sigma_alt_design >= 0),...
    'Invalid alternating stress.');

%% SP10.11 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP10 - PRELIMINARY FATIGUE LOADING ASSESSMENT\n');
fprintf('================================================\n');

fprintf('\nSIGNED LOCAL STRESS - MATERIAL POINT A [MPa]\n');

SP10_PointA = array2table(...
    sigma_point_A/1e6,...
    'VariableNames',diameter_names);

SP10_PointA = addvars(...
    SP10_PointA,FatigueLoadCase,...
    'Before',1);

disp(SP10_PointA);

fprintf('\nSIGNED LOCAL STRESS - MATERIAL POINT B [MPa]\n');

SP10_PointB = array2table(...
    sigma_point_B/1e6,...
    'VariableNames',diameter_names);

SP10_PointB = addvars(...
    SP10_PointB,FatigueLoadCase,...
    'Before',1);

disp(SP10_PointB);

fprintf('\nSTRESS RANGE - MATERIAL POINT A\n');

SP10_StressRange_A = table(...
    diameter_mm',...
    sigma_max_A'/1e6,...
    sigma_min_A'/1e6,...
    sigma_mean_A'/1e6,...
    sigma_alt_A'/1e6,...
    R_stress_A',...
    reversal_A',...
    'VariableNames',{'Diameter_mm',...
    'Maximum_MPa',...
    'Minimum_MPa',...
    'Mean_MPa',...
    'Alternating_MPa',...
    'StressRatio',...
    'StressReversal'});

disp(SP10_StressRange_A);

fprintf('\nSTRESS RANGE - MATERIAL POINT B\n');

SP10_StressRange_B = table(...
    diameter_mm',...
    sigma_max_B'/1e6,...
    sigma_min_B'/1e6,...
    sigma_mean_B'/1e6,...
    sigma_alt_B'/1e6,...
    R_stress_B',...
    reversal_B',...
    'VariableNames',{'Diameter_mm',...
    'Maximum_MPa',...
    'Minimum_MPa',...
    'Mean_MPa',...
    'Alternating_MPa',...
    'StressRatio',...
    'StressReversal'});

disp(SP10_StressRange_B);

fprintf('\nALTERNATING STRESS COMPARISON\n');

SP10_FatigueDemand = table(...
    diameter_mm',...
    sigma_range_design'/1e6,...
    sigma_alt_design'/1e6,...
    sigma_alt_small'/1e6,...
    fatigue_reduction',...
    fatigue_fillet_increase',...
    'VariableNames',{'Diameter_mm',...
    'StressRange_MPa',...
    'BaselineAlternating_MPa',...
    'SmallFilletAlternating_MPa',...
    'Reduction_pct',...
    'FilletIncrease_pct'});

disp(SP10_FatigueDemand);

fprintf('\nCRITICAL FATIGUE LOADING CONDITIONS\n');
fprintf('------------------------------------------------\n');

for j = 1:n_diameters

    fprintf('\nSpindle diameter: %.0f mm\n',...
        diameter_mm(j));

    fprintf('Maximum stress:           %.2f MPa\n',...
        sigma_max_A(j)/1e6);

    fprintf('Maximum stress case:      %s\n',...
        FatigueLoadCase(idx_max_A(j)));

    fprintf('Minimum stress:           %.2f MPa\n',...
        sigma_min_A(j)/1e6);

    fprintf('Minimum stress case:      %s\n',...
        FatigueLoadCase(idx_min_A(j)));

    fprintf('Alternating stress:       %.2f MPa\n',...
        sigma_alt_design(j)/1e6);

    fprintf('Stress range:             %.2f MPa\n',...
        sigma_range_design(j)/1e6);

end

fprintf('\nNUMERICAL VERIFICATION\n');
fprintf('------------------------------------------------\n');

fprintf('Maximum reconstruction error: %.3e Pa\n',...
    max(max_reconstruction_error));

fprintf('Minimum reconstruction error: %.3e Pa\n',...
    max(min_reconstruction_error));

fprintf('Evaluated loading cases:      %d / %d\n',...
    sum(fatigue_cases),n_cases);

fprintf('\n------------------------------------------------\n');
fprintf('SP10 - STRESS RANGE ASSESSMENT COMPLETED\n');
fprintf('Fatigue strength and life verification pending.\n');
fprintf('Representative duty cycle required.\n');
fprintf('================================================\n');

%% SP10.12 - Signed Stress Comparison

fig12 = figure('Color','w',...
    'Position',[100 100 1150 650]);

b = bar(sigma_point_A/1e6,'grouped');

hold on;

for j = 1:n_diameters

    b(j).FaceColor = diameter_colours(j,:);
    b(j).EdgeColor = 'none';

    for k = 1:length(b(j).YData)

        value = b(j).YData(k);

        if value >= 0
            align = 'bottom';
        else
            align = 'top';
        end

        text(b(j).XEndPoints(k),value,...
            sprintf('%.1f',value),...
            'HorizontalAlignment','center',...
            'VerticalAlignment',align,...
            'FontSize',10,...
            'FontWeight','bold');

    end

end

yline(0,'k-',...
    'LineWidth',1.3,...
    'HandleVisibility','off');

xticks(1:length(FatigueLoadCase));

fatigue_labels = erase(FatigueLoadCase,...
    ["LC01 - ","LC02 - ","LC03 - ",...
    "LC04 - ","LC05 - "]);

xticklabels(fatigue_labels);

xlabel('Load Case');
ylabel('Signed Local Normal Stress [MPa]');

title('Spindle Shoulder Stress Reversal Under Vehicle Loading');

subtitle('Fixed Material Point A | Baseline Shoulder Geometry');

stress_limit = 1.2*max(abs(sigma_point_A),[],'all')/1e6;

ylim([-stress_limit stress_limit]);

legend(compose('%.0f mm Spindle',diameter_mm),...
    'Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'YGrid','on',...
    'XGrid','off',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig12,...
    'SP10_Shoulder_Stress_Reversal.png',...
    'Resolution',600);

exportgraphics(fig12,...
    'SP10_Shoulder_Stress_Reversal.pdf',...
    'ContentType','vector');

%% SP10.13 - Export Results

writetable(SP10_FatigueDemand,...
    'SP10_Fatigue_Loading_Demand.csv');
%% SP11.1 - Spindle Deflection and Angular Misalignment

% Objective:
% Determine spindle elastic deflection and angular response
% for each candidate material and spindle diameter.
%
% Methodology:
% Euler-Bernoulli beam theory
% Superposition of concentrated bearing loads
%
% Assumptions:
% - Fixed support at spindle shoulder
% - Uniform circular spindle section
% - Small elastic deflections
% - Concentrated loads at bearing centres
% - Rigid upright support
% - Bearing and joint compliance excluded
% - Transverse shear deformation excluded
%
% Units:
% Displacement [m]
% Angular displacement [rad]
% Flexural rigidity [N m^2]

n_mat = length(Material);
n_dia = length(d);
n_pos = length(s);

% Confirm bearing locations
assert(x1 > 0 && x2 > x1,...
    'Invalid bearing geometry.');

% Identify bearing coordinates
[~,idx_B1] = min(abs(s-x1));
[~,idx_B2] = min(abs(s-x2));

assert(abs(s(idx_B1)-x1) < 1e-9,...
    'Inner bearing coordinate unavailable.');

assert(abs(s(idx_B2)-x2) < 1e-9,...
    'Outer bearing coordinate unavailable.');

%% SP11.2 - Beam Deflection Influence Functions

% Analytical point load influence functions
% Influence coefficients exclude P and EI.

% Inner bearing
a1 = x1;

% Outer bearing
a2 = x2;

% Effective beam coordinates
u1 = min(s,a1);
u2 = min(s,a2);

% Displacement influence functions [m^3]
phi_1 = (u1.^2 .* (3*max(s,a1)-u1)) ./ 6;

phi_2 = (u2.^2 .* (3*max(s,a2)-u2)) ./ 6;

% Rotation influence functions [m^2]
psi_1 = u1 .* (2*a1-u1) ./ 2;

psi_2 = u2 .* (2*a2-u2) ./ 2;

%% SP11.3 - Load Dependent Deflection Terms

% Signed bearing reactions retained.
% Each matrix has dimensions:
% Load cases x spatial positions

% Vertical displacement numerator [N m^3]
Wz_load = R1z .* phi_1 + R2z .* phi_2;

% Longitudinal displacement numerator [N m^3]
Wx_load = R1x .* phi_1 + R2x .* phi_2;

% Vertical slope numerator [N m^2]
Theta_z_load = R1z .* psi_1 + R2z .* psi_2;

% Longitudinal slope numerator [N m^2]
Theta_x_load = R1x .* psi_1 + R2x .* psi_2;

%% SP11.4 - Initialise Deflection Matrices

% Matrix dimensions:
% Load case x position x material x diameter

delta_z = NaN(n_cases,n_pos,n_mat,n_dia);

delta_x = NaN(n_cases,n_pos,n_mat,n_dia);

delta_res = NaN(n_cases,n_pos,n_mat,n_dia);

theta_z = NaN(n_cases,n_pos,n_mat,n_dia);

theta_x = NaN(n_cases,n_pos,n_mat,n_dia);

theta_res = NaN(n_cases,n_pos,n_mat,n_dia);

% Summary matrices
delta_B1 = NaN(n_cases,n_mat,n_dia);

delta_B2 = NaN(n_cases,n_mat,n_dia);

delta_max_case = NaN(n_cases,n_mat,n_dia);

theta_B1 = NaN(n_cases,n_mat,n_dia);

theta_B2 = NaN(n_cases,n_mat,n_dia);

theta_relative = NaN(n_cases,n_mat,n_dia);

theta_hub = NaN(n_cases,n_mat,n_dia);

misalignment_B1 = NaN(n_cases,n_mat,n_dia);

misalignment_B2 = NaN(n_cases,n_mat,n_dia);

%% SP11.5 - Material and Diameter Investigation

for i = 1:n_mat

    for j = 1:n_dia

        % Flexural rigidity
        EI_current = E_mat(i) * I(j);     % [N m^2]

        % Vertical displacement
        delta_z(:,:,i,j) = ...
            Wz_load ./ EI_current;

        % Longitudinal displacement
        delta_x(:,:,i,j) = ...
            Wx_load ./ EI_current;

        % Resultant displacement
        delta_res(:,:,i,j) = hypot(...
            delta_z(:,:,i,j),...
            delta_x(:,:,i,j));

        % Vertical slope
        theta_z(:,:,i,j) = ...
            Theta_z_load ./ EI_current;

        % Longitudinal slope
        theta_x(:,:,i,j) = ...
            Theta_x_load ./ EI_current;

        % Resultant slope
        theta_res(:,:,i,j) = hypot(...
            theta_z(:,:,i,j),...
            theta_x(:,:,i,j));

        % Bearing displacements
        delta_B1(:,i,j) = ...
            delta_res(:,idx_B1,i,j);

        delta_B2(:,i,j) = ...
            delta_res(:,idx_B2,i,j);

        % Maximum displacement along spindle
        delta_max_case(:,i,j) = ...
            max(delta_res(:,:,i,j),[],2);

        % Angular displacement at bearings
        theta_B1(:,i,j) = ...
            theta_res(:,idx_B1,i,j);

        theta_B2(:,i,j) = ...
            theta_res(:,idx_B2,i,j);

        % Relative slope between bearing centres
        dtheta_z = theta_z(:,idx_B2,i,j) ...
                 - theta_z(:,idx_B1,i,j);

        dtheta_x = theta_x(:,idx_B2,i,j) ...
                 - theta_x(:,idx_B1,i,j);

        theta_relative(:,i,j) = ...
            hypot(dtheta_z,dtheta_x);

        % Approximate rigid hub inclination
        % Calculated from bearing centre displacements

        hub_slope_z = ...
            (delta_z(:,idx_B2,i,j) ...
            - delta_z(:,idx_B1,i,j)) ./ Lb;

        hub_slope_x = ...
            (delta_x(:,idx_B2,i,j) ...
            - delta_x(:,idx_B1,i,j)) ./ Lb;

        theta_hub(:,i,j) = ...
            atan(hypot(hub_slope_z,hub_slope_x));

        % Estimated misalignment at inner bearing
        % Small-angle approximation

        misalignment_B1(:,i,j) = hypot(...
            theta_z(:,idx_B1,i,j)-hub_slope_z,...
            theta_x(:,idx_B1,i,j)-hub_slope_x);

        % Estimated misalignment at outer bearing

        misalignment_B2(:,i,j) = hypot(...
            theta_z(:,idx_B2,i,j)-hub_slope_z,...
            theta_x(:,idx_B2,i,j)-hub_slope_x);

    end

end

%% SP11.6 - Critical Deflection Results

% Maximum spindle displacement
delta_max = squeeze(max(...
    delta_max_case,[],1,'omitnan'));

% Maximum inner bearing displacement
delta_B1_max = squeeze(max(...
    delta_B1,[],1,'omitnan'));

% Maximum outer bearing displacement
delta_B2_max = squeeze(max(...
    delta_B2,[],1,'omitnan'));

% Maximum inner bearing angular displacement
theta_B1_max = squeeze(max(...
    theta_B1,[],1,'omitnan'));

% Maximum outer bearing angular displacement
theta_B2_max = squeeze(max(...
    theta_B2,[],1,'omitnan'));

% Maximum relative bearing slope
theta_relative_max = squeeze(max(...
    theta_relative,[],1,'omitnan'));

% Maximum estimated hub inclination
theta_hub_max = squeeze(max(...
    theta_hub,[],1,'omitnan'));

% Estimated local bearing misalignment
misalignment_B1_max = squeeze(max(...
    misalignment_B1,[],1,'omitnan'));

misalignment_B2_max = squeeze(max(...
    misalignment_B2,[],1,'omitnan'));

% Maximum estimated bearing misalignment
misalignment_max = max(...
    misalignment_B1_max,...
    misalignment_B2_max);

%% SP11.7 - Relative Deflection Comparison

% Baseline 12 mm steel spindle
delta_ref = delta_max(idx_steel_ref,idx_ref);

% Relative displacement
delta_relative = delta_max ./ delta_ref;

% Percentage displacement reduction
delta_reduction = ...
    (1-delta_relative)*100;

% Reference estimated hub inclination
theta_hub_ref = ...
    theta_hub_max(idx_steel_ref,idx_ref);

% Percentage reduction in hub inclination
theta_hub_reduction = ...
    (1-theta_hub_max./theta_hub_ref)*100;

%% SP11.8 - Identify Critical Load Case

% Critical bending deflection load case
% Same load case for all uniform EI configurations

[delta_critical_ref,idx_delta_critical] = ...
    max(delta_max_case(:,idx_steel_ref,idx_ref),...
    [],1,'omitnan');

% Critical displacement position
[~,idx_delta_position] = max(...
    delta_res(idx_delta_critical,:,...
    idx_steel_ref,idx_ref));

s_delta_critical = s(idx_delta_position);

%% SP11.9 - Analytical Verification

% Independent outer bearing displacement calculation
% Deflection at s = x2

delta_z_theory_load = ...
    R1z .* x1^2 .* (3*x2-x1) ./ 6 ...
    + R2z .* x2^3 ./ 3;

delta_x_theory_load = ...
    R1x .* x1^2 .* (3*x2-x1) ./ 6 ...
    + R2x .* x2^3 ./ 3;

% Analytical displacement for reference configuration
delta_theory = hypot(...
    delta_z_theory_load,...
    delta_x_theory_load) ./ EI_ref;

% Numerical displacement
delta_calculated = delta_B2(:,idx_steel_ref,idx_ref);

% Deflection error
delta_error = abs(delta_theory-delta_calculated);

% Fixed support verification
support_disp_error = max(...
    abs(delta_res(:,1,:,:)),[],'all','omitnan');

support_angle_error = max(...
    abs(theta_res(:,1,:,:)),[],'all','omitnan');

% Independent verification using EI ratios from SP09
relative_delta_error = abs(...
    delta_relative-deflection_ratio);

assert(all(delta_error(valid_cases)<1e-10),...
    'Analytical deflection verification failed.');

assert(support_disp_error<1e-12,...
    'Fixed support displacement check failed.');

assert(support_angle_error<1e-12,...
    'Fixed support angular displacement check failed.');

assert(all(relative_delta_error<1e-10,'all'),...
    'Relative stiffness verification failed.');

%% SP11.10 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP11 - SPINDLE DEFLECTION ANALYSIS\n');
fprintf('================================================\n');

fprintf('\nMAXIMUM SPINDLE DEFLECTION [mm]\n');

SP11_Deflection = array2table(...
    delta_max*1000,...
    'VariableNames',diameter_names);

SP11_Deflection = addvars(...
    SP11_Deflection,Material,'Before',1);

disp(SP11_Deflection);

fprintf('\nINNER BEARING DEFLECTION [mm]\n');

SP11_InnerBearing = array2table(...
    delta_B1_max*1000,...
    'VariableNames',diameter_names);

SP11_InnerBearing = addvars(...
    SP11_InnerBearing,Material,'Before',1);

disp(SP11_InnerBearing);

fprintf('\nOUTER BEARING DEFLECTION [mm]\n');

SP11_OuterBearing = array2table(...
    delta_B2_max*1000,...
    'VariableNames',diameter_names);

SP11_OuterBearing = addvars(...
    SP11_OuterBearing,Material,'Before',1);

disp(SP11_OuterBearing);

fprintf('\nOUTER BEARING SPINDLE SLOPE [deg]\n');

SP11_Slope = array2table(...
    rad2deg(theta_B2_max),...
    'VariableNames',diameter_names);

SP11_Slope = addvars(...
    SP11_Slope,Material,'Before',1);

disp(SP11_Slope);

fprintf('\nRELATIVE BEARING CENTRE SLOPE [deg]\n');

SP11_RelativeSlope = array2table(...
    rad2deg(theta_relative_max),...
    'VariableNames',diameter_names);

SP11_RelativeSlope = addvars(...
    SP11_RelativeSlope,Material,'Before',1);

disp(SP11_RelativeSlope);

fprintf('\nESTIMATED HUB INCLINATION [deg]\n');

SP11_HubAngle = array2table(...
    rad2deg(theta_hub_max),...
    'VariableNames',diameter_names);

SP11_HubAngle = addvars(...
    SP11_HubAngle,Material,'Before',1);

disp(SP11_HubAngle);

fprintf('\nESTIMATED MAXIMUM BEARING MISALIGNMENT [arcmin]\n');

SP11_Misalignment = array2table(...
    rad2deg(misalignment_max)*60,...
    'VariableNames',diameter_names);

SP11_Misalignment = addvars(...
    SP11_Misalignment,Material,'Before',1);

disp(SP11_Misalignment);

fprintf('\nDEFLECTION REDUCTION RELATIVE TO 12mm STEEL [%%]\n');

SP11_Reduction = array2table(...
    delta_reduction,...
    'VariableNames',diameter_names);

SP11_Reduction = addvars(...
    SP11_Reduction,Material,'Before',1);

disp(SP11_Reduction);

fprintf('\nCRITICAL DEFLECTION CONDITION\n');
fprintf('------------------------------------------------\n');

fprintf('Critical load case:       %s\n',...
    LoadCase(idx_delta_critical));

fprintf('Critical position:        %.2f mm\n',...
    s_delta_critical*1000);

fprintf('Reference deflection:     %.4f mm\n',...
    delta_critical_ref*1000);

fprintf('Reference hub inclination: %.4f deg\n',...
    rad2deg(theta_hub_ref));

fprintf('\nNUMERICAL VERIFICATION\n');
fprintf('------------------------------------------------\n');

fprintf('Analytical error:         %.3e m\n',...
    max(delta_error(valid_cases)));

fprintf('Fixed support error:      %.3e m\n',...
    support_disp_error);

fprintf('Fixed slope error:        %.3e rad\n',...
    support_angle_error);

fprintf('Relative stiffness error: %.3e [-]\n',...
    max(relative_delta_error,[],'all'));

fprintf('Evaluated load cases:     %d / %d\n',...
    sum(valid_cases),n_cases);

fprintf('\n------------------------------------------------\n');
fprintf('SP11 - ELASTIC DEFLECTION CHECKS COMPLETED\n');
fprintf('Bearing misalignment limits require confirmation.\n');
fprintf('Actual upright compliance excluded.\n');
fprintf('================================================\n');

%% SP11.11 - Deflection Distribution Comparison

fig13 = figure('Color','w',...
    'Position',[100 100 1100 600]);

hold on;

% Selected design configurations
% Column 1 = Material index
% Column 2 = Diameter index

design_config = [
    1 1
    4 2
    5 3
    6 3
];

design_labels = [
    "12 mm Steel Reference"
    "15 mm EN24V"
    "17 mm Aluminium 6082-T6"
    "17 mm Aluminium 7075-T6"
];

design_colours = [
    0.78 0.18 0.18
    0.10 0.25 0.42
    0.90 0.55 0.10
    0.00 0.55 0.42
];

design_styles = {'-','-','--','-.'};

for k = 1:size(design_config,1)

    i = design_config(k,1);
    j = design_config(k,2);

    current_disp = squeeze(...
        delta_res(idx_delta_critical,:,i,j))*1000;

    plot(s*1000,current_disp,...
        'LineWidth',2.5,...
        'Color',design_colours(k,:),...
        'LineStyle',design_styles{k},...
        'DisplayName',design_labels(k));

end

xline(x1*1000,'--','Inner Bearing',...
    'Color',[0.35 0.35 0.35],...
    'FontSize',11,...
    'LineWidth',1.3,...
    'HandleVisibility','off');

xline(e*1000,':','Wheel Centreline',...
    'Color',[0.35 0.35 0.35],...
    'FontSize',11,...
    'LineWidth',1.3,...
    'HandleVisibility','off');

xlabel('Distance from Spindle Shoulder [mm]');
ylabel('Resultant Elastic Deflection [mm]');

title('Spindle Deflection Under Critical Loading');

subtitle(LoadCase(idx_delta_critical));

xlim([0 x2*1000]);

legend('Location','northwest',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig13,...
    'SP11_Deflection_Distribution.png',...
    'Resolution',600);

exportgraphics(fig13,...
    'SP11_Deflection_Distribution.pdf',...
    'ContentType','vector');

%% SP11.12 - Material Deflection Comparison

fig14 = figure('Color','w',...
    'Position',[100 100 1100 600]);

% Group steels because identical modulus assumed
idx_material_groups = [1 5 6];

material_group_names = [
    "Steel"
    "Aluminium 6082-T6"
    "Aluminium 7075-T6"
];

deflection_plot = ...
    delta_max(idx_material_groups,:)*1000;

b = bar(deflection_plot,'grouped');

hold on;

for j = 1:n_dia

    b(j).FaceColor = diameter_colours(j,:);
    b(j).EdgeColor = 'none';

    text(b(j).XEndPoints,...
        b(j).YEndPoints,...
        compose('%.3f',b(j).YData),...
        'HorizontalAlignment','center',...
        'VerticalAlignment','bottom',...
        'FontSize',11,...
        'FontWeight','bold');

end

xticks(1:length(material_group_names));
xticklabels(material_group_names);

xlabel('Candidate Material');
ylabel('Maximum Elastic Deflection [mm]');

title('Influence of Material and Diameter on Spindle Deflection');

ylim([0 1.18*max(deflection_plot,[],'all')]);

legend(compose('%.0f mm Spindle',diameter_mm),...
    'Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'YGrid','on',...
    'XGrid','off',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig14,...
    'SP11_Material_Deflection.png',...
    'Resolution',600);

exportgraphics(fig14,...
    'SP11_Material_Deflection.pdf',...
    'ContentType','vector');

%% SP11.13 - Combined Structural Design Matrix

% Incorporate SP09 material selection results

SP11_DesignMatrix = SP09_DesignMatrix;

SP11_DesignMatrix.MaxDeflection_mm = ...
    reshape(delta_max*1000,[],1);

SP11_DesignMatrix.HubInclination_deg = ...
    reshape(rad2deg(theta_hub_max),[],1);

SP11_DesignMatrix.Misalignment_arcmin = ...
    reshape(rad2deg(misalignment_max)*60,[],1);

SP11_DesignMatrix.DeflectionReduction_pct = ...
    reshape(delta_reduction,[],1);

fprintf('\nCOMBINED STRUCTURAL DESIGN MATRIX\n');

disp(SP11_DesignMatrix);

%% SP11.14 - Export Results

writetable(SP11_DesignMatrix,...
    'SP11_Combined_Design_Matrix.csv');

writetable(SP11_Deflection,...
    'SP11_Maximum_Deflection.csv');

writetable(SP11_Misalignment,...
    'SP11_Bearing_Misalignment.csv');
%% SP12.1 - Bearing Load Capacity Assessment

% Objective:
% Compare existing and alternative wheel bearing
% configurations under evaluated loading conditions.
%
% Bearing 1: SKF 6201-2RSH reference
% Bearing 2: SKF 6002-2RSH/C3 reference
%
% Methodology:
% Equivalent static bearing loading
% Static bearing safety factor
% Axial load distribution sensitivity
% Bearing angular misalignment assessment
%
% Dynamic life assessment pending representative
% operating duty cycle and final bearing specification.

BearingName = [
    "6201-2RSH"
    "6002-2RSH/C3"
];

% Bearing geometry
bearing_ID = [d_ID_1;d_ID_2];          % [m]
bearing_OD = [d_OD_1;d_OD_2];          % [m]
bearing_width = [B_1;B_2];             % [m]

% Basic static load ratings
C0_bearing = [C0_1;C0_2];              % [N]

n_bearings = length(BearingName);

% Preliminary static bearing safety factor targets
% Investigate sensitivity rather than assume one
% definitive acceptance criterion.

s0_targets = [1.0 1.5 2.0];            % [-]

% General SKF misalignment reference range
% Exact application-specific limit remains TBC.

angle_ref_lower = 2;                   % [arcmin]
angle_ref_upper = 10;                  % [arcmin]

% Additional intermediate screening reference
angle_ref_mid = 5;                     % [arcmin]

%% SP12.2 - Bearing Dimensional Comparison

% Difference relative to original bearing

bearing_ID_change = ...
    (bearing_ID-d_ID_1)*1000;          % [mm]

bearing_OD_change = ...
    (bearing_OD-d_OD_1)*1000;          % [mm]

bearing_width_change = ...
    (bearing_width-B_1)*1000;          % [mm]

% Nominal housing diameter compatibility
housing_diameter_check = ...
    abs(bearing_OD-d_OD_1) < 1e-9;

% Width compatibility
bearing_width_check = ...
    abs(bearing_width-B_1) < 1e-9;

% Static capacity change
C0_change = ...
    (C0_bearing./C0_1-1)*100;          % [%]

%% SP12.3 - Axial Bearing Load Distribution

% Fraction of external axial load assigned
% to the inner bearing.

axial_share = [1.0 0.5 0.0];           % [-]

n_share = length(axial_share);

AxialScenario = [
    "Inner locating"
    "Equal sharing"
    "Outer locating"
];

% Individual bearing axial loads
Fa_inner = Fa_total .* axial_share;     % [N]

Fa_outer = Fa_total .* ...
           (1-axial_share);             % [N]

% Axial force equilibrium
Fa_check = abs(Fa_inner + Fa_outer ...
               - Fa_total);

assert(all(Fa_check < 1e-9,'all'),...
    'Axial load distribution failed.');

%% SP12.4 - Equivalent Static Bearing Loads

% Single-row deep-groove ball bearings
%
% P0 = max(Fr,0.6Fr + 0.5Fa)

% Inner bearing
P0_inner = max(Fr_1,...
               0.6.*Fr_1 + 0.5.*Fa_inner);

% Outer bearing
P0_outer = max(Fr_2,...
               0.6.*Fr_2 + 0.5.*Fa_outer);

% Preserve unavailable braking cases
P0_inner(~valid_cases,:) = NaN;
P0_outer(~valid_cases,:) = NaN;

% Governing equivalent static load per scenario
P0_critical = max(P0_inner,P0_outer);

% Worst axial distribution for each load case
P0_inner_worst = max(P0_inner,[],2,'omitnan');

P0_outer_worst = max(P0_outer,[],2,'omitnan');

P0_case_worst = max(P0_critical,[],2,'omitnan');

% Preserve incomplete cases
P0_inner_worst(~valid_cases) = NaN;
P0_outer_worst(~valid_cases) = NaN;
P0_case_worst(~valid_cases) = NaN;

% Maximum evaluated equivalent static load
[P0_max,idx_P0] = max(P0_case_worst,...
                      [],'omitnan');

% Maximum inner bearing load
[P0_inner_max,idx_P0_inner] = ...
    max(P0_inner_worst,[],'omitnan');

% Maximum outer bearing load
[P0_outer_max,idx_P0_outer] = ...
    max(P0_outer_worst,[],'omitnan');

%% SP12.5 - Static Bearing Safety Factors

% Rows = load cases
% Columns = bearing configurations

s0_inner = C0_bearing' ./ P0_inner_worst;

s0_outer = C0_bearing' ./ P0_outer_worst;

s0_case = C0_bearing' ./ P0_case_worst;

% Minimum evaluated bearing safety factors
s0_inner_min = min(s0_inner,[],1,'omitnan');

s0_outer_min = min(s0_outer,[],1,'omitnan');

s0_min = min(s0_case,[],1,'omitnan');

% Basic static rating utilisation
U_bearing = P0_case_worst ./ ...
            C0_bearing' * 100;         % [%]

% Maximum utilisation
U_bearing_max = max(U_bearing,...
                    [],1,'omitnan');

% Required static load rating for each target
C0_required = P0_max .* s0_targets;     % [N]

% Target sensitivity
s0_target_check = s0_min' >= s0_targets;

%% SP12.6 - Bearing Load Capacity Margins

% Available static rating margin
C0_margin = C0_bearing - P0_max;        % [N]

% Capacity margin relative to reference rating
C0_margin_pct = C0_margin ./ ...
                C0_bearing * 100;      % [%]

% Margin relative to each proposed safety factor
C0_target_margin = C0_bearing ...
                   - C0_required;      % [N]

%% SP12.7 - Bearing Misalignment Assessment

% Convert SP11 angular results to arcminutes

misalignment_arcmin = ...
    rad2deg(misalignment_max)*60;

inner_misalignment_arcmin = ...
    rad2deg(misalignment_B1_max)*60;

outer_misalignment_arcmin = ...
    rad2deg(misalignment_B2_max)*60;

% General reference comparison
% These values do not constitute final
% bearing acceptance criteria.

alignment_status = repmat("REVIEW",...
                         n_mat,n_dia);

alignment_status(...
    misalignment_arcmin > angle_ref_upper) = ...
    "ABOVE REFERENCE RANGE";

alignment_status(...
    misalignment_arcmin >= angle_ref_lower & ...
    misalignment_arcmin <= angle_ref_upper) = ...
    "WITHIN REFERENCE RANGE";

alignment_status(...
    misalignment_arcmin < angle_ref_lower) = ...
    "BELOW LOWER REFERENCE";

% Misalignment sensitivity checks
alignment_2arcmin = ...
    misalignment_arcmin <= angle_ref_lower;

alignment_5arcmin = ...
    misalignment_arcmin <= angle_ref_mid;

alignment_10arcmin = ...
    misalignment_arcmin <= angle_ref_upper;

%% SP12.8 - Bearing Misalignment Reduction

% Reference 12 mm steel spindle
misalignment_ref = ...
    misalignment_arcmin(idx_steel_ref,idx_ref);

% Percentage reduction relative to reference
misalignment_reduction = ...
    (1-misalignment_arcmin./misalignment_ref)*100;

% Absolute change
misalignment_change = ...
    misalignment_arcmin - misalignment_ref;

%% SP12.9 - Combined Structural Screening

% Match candidate spindle diameters to available
% reference bearings.

bearing_available = false(1,n_dia);

bearing_s0_design = NaN(1,n_dia);

bearing_design_name = repmat("TBC",1,n_dia);

for j = 1:n_dia

    idx_match = find(abs(bearing_ID-d(j))...
                     < 1e-9,1);

    if ~isempty(idx_match)

        bearing_available(j) = true;

        bearing_s0_design(j) = ...
            s0_min(idx_match);

        bearing_design_name(j) = ...
            BearingName(idx_match);

    end

end

% Create combined structural screening matrix
SP12_DesignMatrix = SP11_DesignMatrix;

% Map bearing data to existing design matrix
bearing_name_matrix = repmat(...
    bearing_design_name,n_mat,1);

bearing_s0_matrix = repmat(...
    bearing_s0_design,n_mat,1);

SP12_DesignMatrix.Bearing = ...
    reshape(bearing_name_matrix,[],1);

SP12_DesignMatrix.StaticBearingFactor = ...
    reshape(bearing_s0_matrix,[],1);

SP12_DesignMatrix.AlignmentStatus = ...
    reshape(alignment_status,[],1);

% Preliminary comparison using s0 = 1.5
% and upper general misalignment reference.
% Screening assumptions only.

s0_screen = 1.5;

SP12_DesignMatrix.ScreeningCandidate = ...
    SP12_DesignMatrix.BaselineFoS >= FoS_target & ...
    SP12_DesignMatrix.SmallFilletFoS >= FoS_target & ...
    SP12_DesignMatrix.StaticBearingFactor >= s0_screen & ...
    SP12_DesignMatrix.Misalignment_arcmin <= ...
    angle_ref_upper;

% Extract preliminary candidates
SP12_Shortlist = SP12_DesignMatrix(...
    SP12_DesignMatrix.ScreeningCandidate,:);

%% SP12.10 - Numerical Verification

% Equivalent static loads cannot be below radial loads

assert(all(P0_inner(valid_cases,:) >= ...
    Fr_1(valid_cases)-1e-9,'all'),...
    'Invalid inner equivalent static load.');

assert(all(P0_outer(valid_cases,:) >= ...
    Fr_2(valid_cases)-1e-9,'all'),...
    'Invalid outer equivalent static load.');

% Static bearing safety factor verification
s0_check = C0_bearing ./ P0_max;

s0_error = abs(s0_check-s0_min');

assert(all(s0_error < 1e-9),...
    'Bearing safety factor verification failed.');

% Angular conversion verification
angle_check = misalignment_arcmin ...
              .* pi ./ (180*60);

angle_error = abs(angle_check-misalignment_max);

assert(all(angle_error < 1e-10,'all'),...
    'Angular conversion verification failed.');

%% SP12.11 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP12 - BEARING CAPACITY AND MISALIGNMENT\n');
fprintf('================================================\n');

fprintf('\nBEARING DIMENSIONAL COMPARISON\n');

SP12_BearingGeometry = table(...
    BearingName,...
    bearing_ID*1000,...
    bearing_OD*1000,...
    bearing_width*1000,...
    C0_bearing,...
    bearing_width_change,...
    C0_change,...
    housing_diameter_check,...
    bearing_width_check,...
    'VariableNames',{'Bearing',...
    'ID_mm','OD_mm','Width_mm',...
    'StaticRating_N',...
    'WidthChange_mm',...
    'CapacityChange_pct',...
    'SameOD','SameWidth'});

disp(SP12_BearingGeometry);

fprintf('\nEQUIVALENT STATIC BEARING LOADS [N]\n');

SP12_StaticLoads = table(...
    LoadCase,...
    P0_inner_worst,...
    P0_outer_worst,...
    P0_case_worst,...
    'VariableNames',{'LoadCase',...
    'Inner_N','Outer_N','Governing_N'});

disp(SP12_StaticLoads);

fprintf('\nSTATIC BEARING SAFETY FACTORS [-]\n');

SP12_StaticFactors = table(...
    LoadCase,...
    s0_case(:,1),...
    s0_case(:,2),...
    'VariableNames',{'LoadCase',...
    'SKF6201','SKF6002'});

disp(SP12_StaticFactors);

fprintf('\nBEARING CAPACITY SUMMARY\n');

SP12_CapacitySummary = table(...
    BearingName,...
    C0_bearing,...
    repmat(P0_max,n_bearings,1),...
    s0_min',...
    U_bearing_max',...
    C0_margin,...
    C0_margin_pct,...
    'VariableNames',{'Bearing',...
    'StaticRating_N',...
    'EquivalentLoad_N',...
    'StaticSafetyFactor',...
    'Utilisation_pct',...
    'RatingMargin_N',...
    'RatingMargin_pct'});

disp(SP12_CapacitySummary);

fprintf('\nSTATIC SAFETY FACTOR SENSITIVITY\n');

SP12_TargetSensitivity = table(...
    s0_targets',...
    C0_required',...
    C0_target_margin(1,:)',...
    C0_target_margin(2,:)',...
    'VariableNames',{'Target_s0',...
    'RequiredRating_N',...
    'Margin6201_N',...
    'Margin6002_N'});

disp(SP12_TargetSensitivity);

fprintf('\nINNER BEARING MISALIGNMENT [arcmin]\n');

SP12_InnerAlignment = array2table(...
    inner_misalignment_arcmin,...
    'VariableNames',diameter_names);

SP12_InnerAlignment = addvars(...
    SP12_InnerAlignment,Material,'Before',1);

disp(SP12_InnerAlignment);

fprintf('\nOUTER BEARING MISALIGNMENT [arcmin]\n');

SP12_OuterAlignment = array2table(...
    outer_misalignment_arcmin,...
    'VariableNames',diameter_names);

SP12_OuterAlignment = addvars(...
    SP12_OuterAlignment,Material,'Before',1);

disp(SP12_OuterAlignment);

fprintf('\nMAXIMUM BEARING MISALIGNMENT [arcmin]\n');

SP12_Alignment = array2table(...
    misalignment_arcmin,...
    'VariableNames',diameter_names);

SP12_Alignment = addvars(...
    SP12_Alignment,Material,'Before',1);

disp(SP12_Alignment);

fprintf('\nGENERAL MISALIGNMENT REFERENCE COMPARISON\n');

SP12_AlignmentStatus = array2table(...
    alignment_status,...
    'VariableNames',diameter_names);

SP12_AlignmentStatus = addvars(...
    SP12_AlignmentStatus,Material,'Before',1);

disp(SP12_AlignmentStatus);

fprintf('\nCRITICAL BEARING LOADING\n');
fprintf('------------------------------------------------\n');

fprintf('Maximum equivalent load:  %.2f N\n',...
    P0_max);

fprintf('Critical load case:       %s\n',...
    LoadCase(idx_P0));

fprintf('6201 static factor:       %.3f [-]\n',...
    s0_min(1));

fprintf('6002 static factor:       %.3f [-]\n',...
    s0_min(2));

fprintf('\nPRELIMINARY DESIGN SHORTLIST\n');
fprintf('------------------------------------------------\n');

disp(SP12_Shortlist);

fprintf('\nNUMERICAL VERIFICATION\n');
fprintf('------------------------------------------------\n');

fprintf('Axial equilibrium error:  %.3e N\n',...
    max(Fa_check,[],'all'));

fprintf('Safety factor error:      %.3e [-]\n',...
    max(s0_error));

fprintf('Angular conversion error: %.3e rad\n',...
    max(angle_error,[],'all'));

fprintf('Evaluated load cases:     %d / %d\n',...
    sum(valid_cases),n_cases);

fprintf('\n------------------------------------------------\n');
fprintf('SP12 - PRELIMINARY BEARING SCREENING COMPLETED\n');
fprintf('Exact permissible misalignment pending.\n');
fprintf('Dynamic bearing life verification pending.\n');
fprintf('Brake installation geometry outstanding.\n');
fprintf('================================================\n');

%% SP12.12 - Bearing Misalignment Comparison Plot

fig15 = figure('Color','w',...
    'Position',[100 100 1100 600]);

idx_material_groups = [1 5 6];

material_group_names = [
    "Steel"
    "Aluminium 6082-T6"
    "Aluminium 7075-T6"
];

alignment_plot = ...
    misalignment_arcmin(idx_material_groups,:);

b = bar(alignment_plot,'grouped');

hold on;

for j = 1:n_dia

    b(j).FaceColor = diameter_colours(j,:);
    b(j).EdgeColor = 'none';

    text(b(j).XEndPoints,...
        b(j).YEndPoints,...
        compose('%.2f',b(j).YData),...
        'HorizontalAlignment','center',...
        'VerticalAlignment','bottom',...
        'FontSize',11,...
        'FontWeight','bold');

end

yline(angle_ref_upper,'--',...
    'SKF General Upper Reference',...
    'Color',[0.78 0.18 0.18],...
    'LineWidth',1.8,...
    'FontSize',11,...
    'LabelHorizontalAlignment','right',...
    'HandleVisibility','off');

yline(angle_ref_lower,':',...
    'SKF General Lower Reference',...
    'Color',[0.30 0.30 0.30],...
    'LineWidth',1.5,...
    'FontSize',11,...
    'LabelHorizontalAlignment','right',...
    'HandleVisibility','off');

xticks(1:length(material_group_names));

xticklabels(material_group_names);

xlabel('Candidate Material');

ylabel('Estimated Bearing Misalignment [arcmin]');

title('Influence of Spindle Stiffness on Bearing Misalignment');

ylim([0 1.18*max(alignment_plot,[],'all')]);

legend(compose('%.0f mm Spindle',diameter_mm),...
    'Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'YGrid','on',...
    'XGrid','off',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig15,...
    'SP12_Bearing_Misalignment.png',...
    'Resolution',600);

exportgraphics(fig15,...
    'SP12_Bearing_Misalignment.pdf',...
    'ContentType','vector');

%% SP12.13 - Bearing Static Safety Factor Plot

fig16 = figure('Color','w',...
    'Position',[100 100 1100 600]);

s0_plot = s0_case(valid_cases,:);

b = bar(s0_plot,'grouped');

hold on;

b(1).FaceColor = [0.10 0.25 0.42];
b(2).FaceColor = [0.00 0.55 0.42];

for j = 1:2

    b(j).EdgeColor = 'none';

    text(b(j).XEndPoints,...
        b(j).YEndPoints,...
        compose('%.2f',b(j).YData),...
        'HorizontalAlignment','center',...
        'VerticalAlignment','bottom',...
        'FontSize',11,...
        'FontWeight','bold');

end

yline(s0_screen,'--',...
    'Preliminary Screening Reference',...
    'Color',[0.78 0.18 0.18],...
    'LineWidth',1.8,...
    'FontSize',11,...
    'HandleVisibility','off');

bearing_labels = erase(LoadCase(valid_cases),...
    ["LC01 - ","LC02 - ","LC03 - ",...
    "LC04 - ","LC05 - "]);

xticks(1:length(bearing_labels));

xticklabels(bearing_labels);

xlabel('Load Case');

ylabel('Static Bearing Safety Factor [-]');

title('Equivalent Static Bearing Load Assessment');

ylim([0 1.18*max(s0_plot,[],'all')]);

legend(BearingName,...
    'Location','southoutside',...
    'Orientation','horizontal',...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Box','off',...
    'YGrid','on',...
    'XGrid','off',...
    'GridAlpha',0.15);

hold off;

exportgraphics(fig16,...
    'SP12_Bearing_Static_Factor.png',...
    'Resolution',600);

exportgraphics(fig16,...
    'SP12_Bearing_Static_Factor.pdf',...
    'ContentType','vector');

%% SP12.14 - Export Results

writetable(SP12_DesignMatrix,...
    'SP12_Combined_Bearing_Design_Matrix.csv');

writetable(SP12_Shortlist,...
    'SP12_Preliminary_Shortlist.csv');

writetable(SP12_CapacitySummary,...
    'SP12_Bearing_Capacity.csv');

writetable(SP12_Alignment,...
    'SP12_Bearing_Misalignment.csv');

%% SP13.1 - Parametric Spindle Geometry Optimisation

% Objective:
% Establish preliminary geometric design constraints for
% the proposed EN24V spindle and 6002 bearing arrangement.
%
% Design variables:
% 1. Spindle overhang
% 2. Bearing centre separation
%
% Evaluated criteria:
% 1. Local spindle strength
% 2. Equivalent static bearing load
% 3. Bearing angular misalignment
% 4. Elastic spindle deflection
% 5. Basic geometric feasibility
%
% Assumptions:
% - Bearings symmetric about wheel centreline
% - Uniform spindle section
% - Fixed spindle shoulder
% - Concentrated bearing reactions
% - Small fillet configuration
% - Static, cornering and bump cases
% - Brake installation geometry outstanding

%% SP13.2 - Selected Design Configuration

% Identify selected material
idx_mat_opt = find(Material == "EN24V",1);

% Identify selected spindle diameter
idx_d_opt = find(abs(d-15e-3)<1e-9,1);

% Identify selected bearing
idx_b_opt = find(abs(bearing_ID-15e-3)<1e-9,1);

assert(~isempty(idx_mat_opt),...
    'Selected material unavailable.');

assert(~isempty(idx_d_opt),...
    'Selected spindle diameter unavailable.');

assert(~isempty(idx_b_opt),...
    'Selected bearing unavailable.');

% Material properties
E_opt = E_mat(idx_mat_opt);              % [Pa]
Sy_opt = Sy(idx_mat_opt);                % [Pa]
rho_opt = rho_mat(idx_mat_opt);          % [kg/m^3]

% Spindle properties
d_opt = d(idx_d_opt);                    % [m]
A_opt = A(idx_d_opt);                    % [m^2]
I_opt = I(idx_d_opt);                    % [m^4]
Z_opt = Z(idx_d_opt);                    % [m^3]

EI_opt = E_opt*I_opt;                    % [N m^2]

% Stress concentration factors
Kt_b_opt = Kt_b_small(idx_d_opt);        % [-]
Kt_a_opt = Kt_a_small(idx_d_opt);        % [-]

% Bearing properties
C0_opt = C0_bearing(idx_b_opt);          % [N]
B_opt = bearing_width(idx_b_opt);        % [m]

% Preliminary screening targets
FoS_opt_target = FoS_target;             % [-]
s0_opt_target = 2.0;                     % [-]
angle_opt_limit = 10;                    % [arcmin]

%% SP13.3 - Geometric Design Space

% Design variables
e_opt_range = (20:1:120)*1e-3;           % [m]
Lb_opt_range = (20:1:100)*1e-3;          % [m]

% Generate design grid
[E_grid,LB_grid] = meshgrid(...
    e_opt_range,Lb_opt_range);

% Bearing centre coordinates
X1_grid = E_grid - LB_grid/2;
X2_grid = E_grid + LB_grid/2;

% Basic geometric feasibility
% Inner bearing must not intersect shoulder.
% Additional packaging clearances remain TBC.

geometry_mask = X1_grid >= B_opt/2-1e-12 & ...
                LB_grid >= B_opt & ...
                X2_grid > X1_grid;

% Total number of configurations
n_configurations = numel(E_grid);

n_geometry_valid = nnz(geometry_mask);

%% SP13.4 - Select Applicable Load Cases

% Currently exclude braking cases.
% Reintroduce when brake disc and caliper
% installation geometry becomes available.

opt_cases = find(valid_cases & ...
                 ~braking_mask & ...
                 abs(Fx)<1e-9);

n_opt_cases = length(opt_cases);

assert(n_opt_cases > 0,...
    'No applicable load cases.');

%% SP13.5 - Initialise Design Maps

% Maximum local stress
Stress_grid = zeros(size(E_grid));

% Maximum equivalent bearing load
P0_grid = zeros(size(E_grid));

% Maximum outer bearing displacement
Deflection_grid = zeros(size(E_grid));

% Maximum bearing misalignment
Alignment_grid = zeros(size(E_grid));

% Maximum shoulder moment
Moment_grid = zeros(size(E_grid));

% Maximum internal bending moment
Moment_internal_grid = zeros(size(E_grid));

% Governing case indices
Stress_case_grid = zeros(size(E_grid));

Bearing_case_grid = zeros(size(E_grid));

Alignment_case_grid = zeros(size(E_grid));

%% SP13.6 - Parametric Load Case Evaluation

for k = 1:n_opt_cases

    % Current load case
    i = opt_cases(k);

    % Applied tyre forces
    Fz_i = Fz(i);                        % [N]
    Fy_i = Fy(i);                        % [N]

    % Bearing reactions
    R2_grid = (Fz_i .* (E_grid-X1_grid) ...
              + Fy_i .* R_tyre) ./ LB_grid;

    R1_grid = Fz_i - R2_grid;

    %% SP13.6.1 - Bending Moments

    % Signed shoulder bending moment
    M_sh_grid = R1_grid .* X1_grid ...
              + R2_grid .* X2_grid;

    % Bending moment at inner bearing
    M_B1_grid = R2_grid .* LB_grid;

    % Maximum internal bending moment
    M_int_grid = max(abs(M_sh_grid),...
                     abs(M_B1_grid));

    Moment_grid = max(Moment_grid,...
                      abs(M_sh_grid));

    Moment_internal_grid = max(...
        Moment_internal_grid,M_int_grid);

    %% SP13.6.2 - Local Shoulder Stress

    % Local bending stress
    Sb_grid = Kt_b_opt .* M_sh_grid ./ Z_opt;

    % Local axial stress
    Sa_grid = Kt_a_opt .* Fy_i ./ A_opt;

    % Maximum local surface normal stress
    S_sh_grid = max(abs(Sa_grid + Sb_grid),...
                    abs(Sa_grid - Sb_grid));

    % Nominal stress at inner bearing
    % Conservative axial force allocation for screening
    S_B1_grid = abs(M_B1_grid) ./ Z_opt ...
              + abs(Fy_i) ./ A_opt;

    % Maximum internal transverse shear force
    Vmax_grid = max(abs(Fz_i),abs(R2_grid));

    % Neutral axis transverse shear
    Tau_grid = 4 .* Vmax_grid ./ (3*A_opt);

    % Neutral axis equivalent stress
    S_centre_grid = sqrt(...
        (Fy_i/A_opt).^2 + 3.*Tau_grid.^2);

    % Governing evaluated stress
    S_current = max(S_sh_grid,S_B1_grid);

    S_current = max(S_current,S_centre_grid);

    % Record governing case
    update_stress = S_current > Stress_grid;

    Stress_case_grid(update_stress) = i;

    Stress_grid = max(Stress_grid,S_current);

    %% SP13.6.3 - Bearing Static Loading

    % Evaluate separate limiting axial load allocations
    % Full external axial load assigned to either bearing.

    Fr1_grid = abs(R1_grid);

    Fr2_grid = abs(R2_grid);

    Fa_grid = abs(Fy_i);

    P01_grid = max(Fr1_grid,...
               0.6.*Fr1_grid + 0.5.*Fa_grid);

    P02_grid = max(Fr2_grid,...
               0.6.*Fr2_grid + 0.5.*Fa_grid);

    % Governing bearing load
    P0_current = max(P01_grid,P02_grid);

    % Record governing case
    update_bearing = P0_current > P0_grid;

    Bearing_case_grid(update_bearing) = i;

    P0_grid = max(P0_grid,P0_current);

    %% SP13.6.4 - Bearing Displacements

    % Inner bearing displacement
    delta1_grid = ...
        R1_grid .* X1_grid.^3 ./ (3*EI_opt) ...
        + R2_grid .* X1_grid.^2 ...
        .* (3.*X2_grid-X1_grid) ./ (6*EI_opt);

    % Outer bearing displacement
    delta2_grid = ...
        R1_grid .* X1_grid.^2 ...
        .* (3.*X2_grid-X1_grid) ./ (6*EI_opt) ...
        + R2_grid .* X2_grid.^3 ./ (3*EI_opt);

    % Maximum absolute bearing centre displacement
    delta_current = max(abs(delta1_grid),...
                        abs(delta2_grid));

    Deflection_grid = max(Deflection_grid,...
                          delta_current);

    %% SP13.6.5 - Bearing Angular Displacement

    % Inner bearing spindle slope
    slope1_grid = ...
        R1_grid .* X1_grid.^2 ./ (2*EI_opt) ...
        + R2_grid .* X1_grid ...
        .* (2.*X2_grid-X1_grid) ./ (2*EI_opt);

    % Outer bearing spindle slope
    slope2_grid = ...
        R1_grid .* X1_grid.^2 ./ (2*EI_opt) ...
        + R2_grid .* X2_grid.^2 ./ (2*EI_opt);

    % Approximate rigid hub slope
    hub_grid = (delta2_grid-delta1_grid) ./ LB_grid;

    % Estimated angular misalignment
    misalign1_grid = abs(slope1_grid-hub_grid);

    misalign2_grid = abs(slope2_grid-hub_grid);

    % Maximum misalignment [arcmin]
    angle_current = rad2deg(...
        max(misalign1_grid,misalign2_grid))*60;

    % Record governing case
    update_alignment = angle_current > Alignment_grid;

    Alignment_case_grid(update_alignment) = i;

    Alignment_grid = max(Alignment_grid,angle_current);

end

%% SP13.7 - Factor of Safety Maps

% Spindle static strength
FoS_grid = Sy_opt ./ Stress_grid;

% Static bearing safety factor
s0_grid = C0_opt ./ P0_grid;

% Convert displacement to millimetres
Deflection_mm_grid = Deflection_grid*1000;

% Convert stress to MPa
Stress_MPa_grid = Stress_grid/1e6;

% Mask infeasible geometries
FoS_grid(~geometry_mask) = NaN;

s0_grid(~geometry_mask) = NaN;

Alignment_grid(~geometry_mask) = NaN;

Deflection_mm_grid(~geometry_mask) = NaN;

Stress_MPa_grid(~geometry_mask) = NaN;

P0_grid(~geometry_mask) = NaN;

%% SP13.8 - Combined Preliminary Feasibility

% Individual constraints
strength_mask = FoS_grid >= FoS_opt_target;

bearing_mask = s0_grid >= s0_opt_target;

alignment_mask = Alignment_grid <= angle_opt_limit;

% Combined screening
feasible_grid = geometry_mask & ...
                strength_mask & ...
                bearing_mask & ...
                alignment_mask;

% Additional comparison against SP12 target
feasible_grid_15 = geometry_mask & ...
                   strength_mask & ...
                   s0_grid >= 1.5 & ...
                   alignment_mask;

% Investigate tighter misalignment reference
feasible_grid_5arcmin = geometry_mask & ...
                        strength_mask & ...
                        bearing_mask & ...
                        Alignment_grid <= 5;

% Count screened configurations
n_feasible = nnz(feasible_grid);

n_feasible_15 = nnz(feasible_grid_15);

n_feasible_5arcmin = nnz(feasible_grid_5arcmin);

% Percentage of geometrically valid design space
feasible_percentage = ...
    100*n_feasible/n_geometry_valid;

%% SP13.9 - Baseline Geometry Verification

% Locate original 50 mm overhang and 60 mm spacing

[~,idx_e_base] = min(abs(e_opt_range-e));

[~,idx_Lb_base] = min(abs(Lb_opt_range-Lb));

% Extract baseline values
FoS_baseline_grid = ...
    FoS_grid(idx_Lb_base,idx_e_base);

s0_baseline_grid = ...
    s0_grid(idx_Lb_base,idx_e_base);

delta_baseline_grid = ...
    Deflection_mm_grid(idx_Lb_base,idx_e_base);

angle_baseline_grid = ...
    Alignment_grid(idx_Lb_base,idx_e_base);

% Comparison against previous calculations
error_s0_grid = abs(s0_baseline_grid ...
                   - s0_min(idx_b_opt));

error_angle_grid = abs(angle_baseline_grid ...
                      - misalignment_arcmin(...
                      idx_mat_opt,idx_d_opt));

error_delta_grid = abs(delta_baseline_grid ...
                      - delta_B2_max(...
                      idx_mat_opt,idx_d_opt)*1000);

% Check consistency for current baseline
% Applicable while earlier sections also contain
% the same four non-braking load cases.

if all(~braking_mask(valid_cases))

    assert(error_s0_grid < 1e-8,...
        'SP12 bearing comparison inconsistent.');

    assert(error_angle_grid < 1e-8,...
        'SP11 misalignment comparison inconsistent.');

    assert(error_delta_grid < 1e-8,...
        'SP11 deflection comparison inconsistent.');

end

%% SP13.10 - Geometric Design Constraints

% Minimum and maximum feasible overhang
% at each bearing separation.

e_min_feasible = NaN(length(Lb_opt_range),1);

e_max_feasible = NaN(length(Lb_opt_range),1);

for k = 1:length(Lb_opt_range)

    idx_feasible = find(feasible_grid(k,:));

    if ~isempty(idx_feasible)

        e_min_feasible(k) = ...
            min(e_opt_range(idx_feasible));

        e_max_feasible(k) = ...
            max(e_opt_range(idx_feasible));

    end

end

% Feasible bearing separation at baseline overhang
idx_valid_spacing = find(feasible_grid(:,idx_e_base));

if ~isempty(idx_valid_spacing)

    Lb_min_feasible = min(...
        Lb_opt_range(idx_valid_spacing));

    Lb_max_feasible = max(...
        Lb_opt_range(idx_valid_spacing));

else

    Lb_min_feasible = NaN;
    Lb_max_feasible = NaN;

end

%% SP13.11 - Candidate Geometry Comparison

% Investigate selected bearing separations
Lb_candidates = [60 64 65 70 75 80 90];

n_candidates = length(Lb_candidates);

candidate_FoS = NaN(n_candidates,1);

candidate_s0 = NaN(n_candidates,1);

candidate_delta = NaN(n_candidates,1);

candidate_angle = NaN(n_candidates,1);

candidate_e_min = NaN(n_candidates,1);

candidate_e_max = NaN(n_candidates,1);

candidate_status = false(n_candidates,1);

for k = 1:n_candidates

    [~,idx_L] = min(abs(...
        Lb_opt_range*1000-Lb_candidates(k)));

    candidate_FoS(k) = FoS_grid(idx_L,idx_e_base);

    candidate_s0(k) = s0_grid(idx_L,idx_e_base);

    candidate_delta(k) = ...
        Deflection_mm_grid(idx_L,idx_e_base);

    candidate_angle(k) = ...
        Alignment_grid(idx_L,idx_e_base);

    candidate_e_min(k) = ...
        e_min_feasible(idx_L)*1000;

    candidate_e_max(k) = ...
        e_max_feasible(idx_L)*1000;

    candidate_status(k) = ...
        feasible_grid(idx_L,idx_e_base);

end

SP13_Candidates = table(...
    Lb_candidates',...
    candidate_FoS,...
    candidate_s0,...
    candidate_delta,...
    candidate_angle,...
    candidate_e_min,...
    candidate_e_max,...
    candidate_status,...
    'VariableNames',{'Separation_mm',...
    'SpindleFoS',...
    'BearingFactor',...
    'Deflection_mm',...
    'Misalignment_arcmin',...
    'MinOverhang_mm',...
    'MaxOverhang_mm',...
    'ScreeningCandidate'});

%% SP13.12 - Results Summary

fprintf('\n');
fprintf('================================================\n');
fprintf(' SP13 - PARAMETRIC GEOMETRY OPTIMISATION\n');
fprintf('================================================\n');

fprintf('\nSELECTED CONFIGURATION\n');
fprintf('------------------------------------------------\n');

fprintf('Material:                 %s\n',...
    Material(idx_mat_opt));

fprintf('Spindle diameter:         %.2f mm\n',...
    d_opt*1000);

fprintf('Bearing:                  %s\n',...
    BearingName(idx_b_opt));

fprintf('Fillet radius:            %.2f mm\n',...
    r_small*1000);

fprintf('Spindle FoS target:       %.2f [-]\n',...
    FoS_opt_target);

fprintf('Bearing s0 target:        %.2f [-]\n',...
    s0_opt_target);

fprintf('Misalignment reference:   %.2f arcmin\n',...
    angle_opt_limit);

fprintf('\nDESIGN SPACE STATISTICS\n');
fprintf('------------------------------------------------\n');

fprintf('Total configurations:     %d\n',...
    n_configurations);

fprintf('Basic geometry valid:     %d\n',...
    n_geometry_valid);

fprintf('Screened candidates:      %d\n',...
    n_feasible);

fprintf('Screened percentage:      %.2f %%\n',...
    feasible_percentage);

fprintf('Candidates at s0 = 1.5:   %d\n',...
    n_feasible_15);

fprintf('Candidates at 5 arcmin:   %d\n',...
    n_feasible_5arcmin);

fprintf('\nBASELINE GEOMETRY\n');
fprintf('------------------------------------------------\n');

fprintf('Spindle overhang:         %.2f mm\n',...
    e*1000);

fprintf('Bearing separation:       %.2f mm\n',...
    Lb*1000);

fprintf('Spindle safety factor:    %.3f [-]\n',...
    FoS_baseline_grid);

fprintf('Bearing safety factor:    %.3f [-]\n',...
    s0_baseline_grid);

fprintf('Bearing displacement:     %.4f mm\n',...
    delta_baseline_grid);

fprintf('Estimated misalignment:   %.4f arcmin\n',...
    angle_baseline_grid);

fprintf('\nGEOMETRIC SCREENING RESULTS\n');
fprintf('------------------------------------------------\n');

fprintf('At baseline overhang:     %.2f mm\n',...
    e*1000);

fprintf('Minimum spacing:          %.2f mm\n',...
    Lb_min_feasible*1000);

fprintf('Maximum spacing:          %.2f mm\n',...
    Lb_max_feasible*1000);

fprintf('\nCANDIDATE GEOMETRY COMPARISON\n');

disp(SP13_Candidates);

fprintf('\nNUMERICAL VERIFICATION\n');
fprintf('------------------------------------------------\n');

fprintf('Bearing factor error:     %.3e [-]\n',...
    error_s0_grid);

fprintf('Misalignment error:       %.3e arcmin\n',...
    error_angle_grid);

fprintf('Deflection error:         %.3e mm\n',...
    error_delta_grid);

fprintf('Evaluated load cases:     %d / %d\n',...
    n_opt_cases,n_cases);

fprintf('\n------------------------------------------------\n');
fprintf('SP13 - GEOMETRIC SCREENING COMPLETED\n');
fprintf('Actual hub geometry requires confirmation.\n');
fprintf('Brake load cases and fatigue outstanding.\n');
fprintf('================================================\n');

%% SP13.13 - Combined Geometric Design Map

fig17 = figure('Color','w',...
    'Position',[100 100 1100 700]);

% Coordinates in millimetres
E_mm = E_grid*1000;
LB_mm = LB_grid*1000;

% Design classifications
% 0 = Geometrically excluded
% 1 = Outside preliminary target
% 2 = Meets preliminary targets

design_class = zeros(size(E_grid));

design_class(geometry_mask) = 1;

design_class(feasible_grid) = 2;

imagesc(e_opt_range*1000,...
        Lb_opt_range*1000,...
        design_class);

set(gca,'YDir','normal');

hold on;

colormap([
    0.85 0.87 0.89
    0.98 0.83 0.82
    0.65 0.89 0.79
]);

clim([-0.5 2.5]);

cb = colorbar;

cb.Ticks = [0 1 2];

cb.TickLabels = {
    'Geometry Excluded'
    'Outside Targets'
    'Preliminary Candidate'
};

% Spindle strength constraint
[~,p1] = contour(E_mm,LB_mm,FoS_grid,...
    [FoS_opt_target FoS_opt_target],...
    'Color',[0.10 0.25 0.42],...
    'LineWidth',2.5);

% Bearing capacity constraint
[~,p2] = contour(E_mm,LB_mm,s0_grid,...
    [s0_opt_target s0_opt_target],...
    'Color',[0.78 0.18 0.18],...
    'LineStyle','--',...
    'LineWidth',2.5);

% Baseline geometry
p3 = plot(e*1000,Lb*1000,'ko',...
    'MarkerSize',9,...
    'MarkerFaceColor','k');

% Example candidate geometry
p4 = plot(50,70,'p',...
    'MarkerSize',15,...
    'MarkerEdgeColor','k',...
    'MarkerFaceColor',[1.00 0.75 0.10]);

% Annotations
text(52,58,'Baseline',...
    'FontSize',11,...
    'FontWeight','bold');

text(52,72,'Candidate',...
    'FontSize',11,...
    'FontWeight','bold');

xlabel('Spindle Overhang [mm]');

ylabel('Bearing Centre Separation [mm]');

title('Spindle and Bearing Geometric Design Space');

subtitle('15 mm EN24V | 6002 Bearing | 0.3 mm Fillet');

legend([p1 p2 p3 p4],...
    {'Spindle FoS = 2',...
    'Bearing s_0 = 2',...
    'Baseline Geometry',...
    'Example Candidate'},...
    'Location','southoutside',...
    'NumColumns',2,...
    'Box','off');

set(gca,...
    'FontName','Arial',...
    'FontSize',13,...
    'LineWidth',1,...
    'Layer','top',...
    'Box','on',...
    'XGrid','on',...
    'YGrid','on',...
    'GridAlpha',0.10);

hold off;

exportgraphics(fig17,...
    'SP13_Geometric_Design_Map.png',...
    'Resolution',600);

exportgraphics(fig17,...
    'SP13_Geometric_Design_Map.pdf',...
    'ContentType','vector');

%% SP13.14 - Engineering Sensitivity Maps

fig18 = figure('Color','w',...
    'Position',[100 100 1300 850]);

tiledlayout(2,2,...
    'TileSpacing','compact',...
    'Padding','compact');

% Panel 1 - Spindle factor of safety
nexttile;

contourf(E_mm,LB_mm,FoS_grid,25,...
    'LineStyle','none');

hold on;

contour(E_mm,LB_mm,FoS_grid,...
    [2 2],'k','LineWidth',2);

plot(50,60,'wo',...
    'MarkerFaceColor','k',...
    'MarkerSize',7);

colorbar;

title('Static Spindle Factor of Safety [-]');

xlabel('Overhang [mm]');
ylabel('Bearing Separation [mm]');

% Panel 2 - Bearing static factor
nexttile;

contourf(E_mm,LB_mm,s0_grid,25,...
    'LineStyle','none');

hold on;

contour(E_mm,LB_mm,s0_grid,...
    [2 2],'k','LineWidth',2);

plot(50,60,'wo',...
    'MarkerFaceColor','k',...
    'MarkerSize',7);

colorbar;

title('Static Bearing Safety Factor [-]');

xlabel('Overhang [mm]');
ylabel('Bearing Separation [mm]');

% Panel 3 - Elastic displacement
nexttile;

contourf(E_mm,LB_mm,...
    Deflection_mm_grid,25,...
    'LineStyle','none');

hold on;

plot(50,60,'wo',...
    'MarkerFaceColor','k',...
    'MarkerSize',7);

colorbar;

title('Maximum Bearing Displacement [mm]');

xlabel('Overhang [mm]');
ylabel('Bearing Separation [mm]');

% Panel 4 - Bearing misalignment
nexttile;

contourf(E_mm,LB_mm,...
    Alignment_grid,25,...
    'LineStyle','none');

hold on;

plot(50,60,'wo',...
    'MarkerFaceColor','k',...
    'MarkerSize',7);

colorbar;

title('Estimated Bearing Misalignment [arcmin]');

xlabel('Overhang [mm]');
ylabel('Bearing Separation [mm]');

colormap(fig18,parula);

sgtitle('Spindle Geometry Sensitivity Analysis',...
    'FontWeight','bold',...
    'FontSize',17);

set(findall(fig18,'Type','axes'),...
    'FontName','Arial',...
    'FontSize',11,...
    'LineWidth',1);

exportgraphics(fig18,...
    'SP13_Engineering_Sensitivity.png',...
    'Resolution',600);

exportgraphics(fig18,...
    'SP13_Engineering_Sensitivity.pdf',...
    'ContentType','vector');

%% SP13.15 - Export Design Space

SP13_DesignSpace = table(...
    E_mm(:),...
    LB_mm(:),...
    Stress_MPa_grid(:),...
    FoS_grid(:),...
    P0_grid(:),...
    s0_grid(:),...
    Deflection_mm_grid(:),...
    Alignment_grid(:),...
    geometry_mask(:),...
    feasible_grid(:),...
    'VariableNames',{...
    'Overhang_mm',...
    'BearingSeparation_mm',...
    'LocalStress_MPa',...
    'SpindleFoS',...
    'EquivalentBearingLoad_N',...
    'BearingStaticFactor',...
    'Deflection_mm',...
    'Misalignment_arcmin',...
    'GeometryValid',...
    'PreliminaryCandidate'});

SP13_FeasibleDesigns = ...
    SP13_DesignSpace(SP13_DesignSpace.PreliminaryCandidate,:);

writetable(SP13_DesignSpace,...
    'SP13_Complete_Design_Space.csv');

writetable(SP13_FeasibleDesigns,...
    'SP13_Preliminary_Candidates.csv');

writetable(SP13_Candidates,...
    'SP13_Candidate_Comparison.csv');