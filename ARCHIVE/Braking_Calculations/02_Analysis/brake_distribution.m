
function distribution = brake_distribution( ...
    vehicle, braking, forces, axle)
% BRAKE_DISTRIBUTION
% Section 04 | Braking Force Distribution
%
% Inputs:
% vehicle - Vehicle parameters
% braking - Braking parameters
% forces  - Section 02 results
% axle    - Section 03 results

%% Parameters

beta = braking.beta_front_fixed;  % Front brake bias [-]
mu = [braking.mu_dry, ...
      braking.mu_wet];             % Tyre adhesion [-]

F_required = forces.F_brake_required_N; % [N]

%% Ideal Braking Force Distribution

% Ideal brake bias follows normal load distribution
Fz_total = axle.front_N + axle.rear_N; % [N]

beta_ideal = axle.front_N ./ Fz_total; % [-]

%% Fixed Braking Force Distribution

% Required front and rear braking forces
F_front = beta*F_required;        % [N]
F_rear = (1-beta)*F_required;     % [N]

% Braking force per wheel
F_front_each = F_front/2;        % [N]
F_rear_each = F_rear/2;          % [N]

%% Tyre Adhesion Capacity

% Rows: braking cases
% Columns: dry and wet surfaces
F_front_capacity = axle.front_N*mu; % [N]
F_rear_capacity = axle.rear_N*mu;    % [N]

% Adhesion utilisation
eta_front = F_front ./ F_front_capacity; % [-]
eta_rear = F_rear ./ F_rear_capacity;    % [-]

% Feasibility of the fixed brake bias
feasible = (eta_front<=1) & (eta_rear<=1);

%% Feasible Brake Bias Range

% The front and rear must both remain within
% their available tyre adhesion capacities.

beta_min = max(0, ...
    1 - F_rear_capacity./F_required); % [-]

beta_max = min(1, ...
    F_front_capacity./F_required);    % [-]

% A feasible interval exists only if
% minimum bias does not exceed maximum bias.
bias_range_feasible = beta_min <= beta_max;

%% Store Results

distribution.ideal_front_pct = ...
    100*beta_ideal;

distribution.ideal_front = beta_ideal;
distribution.fixed_front = beta;

distribution.front_force_N = F_front;
distribution.rear_force_N = F_rear;

distribution.front_each_N = F_front_each;
distribution.rear_each_N = F_rear_each;

distribution.front_capacity_N = F_front_capacity;
distribution.rear_capacity_N = F_rear_capacity;

distribution.eta_front = eta_front;
distribution.eta_rear = eta_rear;

distribution.feasible = feasible;

distribution.beta_min = beta_min;
distribution.beta_max = beta_max;
distribution.bias_range_feasible = bias_range_feasible;

%% Summary

distribution.summary = table( ...
    forces.case_name, ...
    100*beta_ideal, ...
    F_front, ...
    F_rear, ...
    eta_front(:,1), ...
    eta_rear(:,1), ...
    eta_front(:,2), ...
    eta_rear(:,2), ...
    feasible(:,1), ...
    feasible(:,2), ...
    'VariableNames',{ ...
    'Case', ...
    'Ideal_Front_Bias_pct', ...
    'Front_Force_N', ...
    'Rear_Force_N', ...
    'Front_Dry_Utilisation', ...
    'Rear_Dry_Utilisation', ...
    'Front_Wet_Utilisation', ...
    'Rear_Wet_Utilisation', ...
    'Dry_Feasible', ...
    'Wet_Feasible'});

%% Verification

% Front and rear braking force balance
assert(all(abs(F_front+F_rear-F_required)<1e-8), ...
    'Braking force distribution failed.');

% Ideal bias must be between zero and one
assert(all(beta_ideal>=0 & beta_ideal<=1), ...
    'Invalid ideal brake bias.');

% Surface adherence check
assert(isequal(feasible, ...
    (F_front<=F_front_capacity) & ...
    (F_rear<=F_rear_capacity)), ...
    'Adhesion feasibility mismatch.');

end
