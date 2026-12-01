
function track = track_geometry(filename)
% TRACK_GEOMETRY
% Section 01 | Track Geometry and Braking Conditions
%
% Input:
% filename - Track CSV filepath
%
% Output:
% track - Track geometry and road gradient
%
% Source: Shell Eco-marathon Europe 2025 track data

%% Import Data

data = readtable(filename, ...
    'VariableNamingRule','preserve');

s = data.("Distance from Lap Line (m)"); % [m]
z = data.("Elevation (m)");              % [m]
x = data.("UTMX");                       % [m]
y = data.("UTMY");                       % [m]

% Relative coordinates
s = s - s(1);
z = z - z(1);
x = x - x(1);
y = y - y(1);

%% Track Geometry

% Cumulative horizontal distance
ds = hypot(diff(x),diff(y));  % [m]
s_xy = [0;cumsum(ds)];        % [m]

% Smooth elevation
z_smooth = smoothdata(z,'movmean',21); % [m]

% Road gradient
gradient_track = gradient(z_smooth,s); % [-]

% Road inclination
theta = atan(gradient_track);         % [rad]

%% Store Results

track.distance_m = s;
track.distance_xy_m = s_xy;

track.x_m = x;
track.y_m = y;

track.elevation_m = z;
track.elevation_smooth_m = z_smooth;

track.gradient = gradient_track;
track.gradient_pct = 100*gradient_track;

track.inclination_rad = theta;

track.max_uphill_pct = max(track.gradient_pct);
track.max_downhill_pct = min(track.gradient_pct);

%% Summary

track.summary = table( ...
    s(end), ...
    max(z)-min(z), ...
    track.max_uphill_pct, ...
    track.max_downhill_pct, ...
    'VariableNames',{ ...
    'Track_Length_m', ...
    'Elevation_Range_m', ...
    'Max_Uphill_pct', ...
    'Max_Downhill_pct'});

%% Verification

assert(all(diff(s)>0), ...
    'Track distance must increase.');

assert(all(isfinite(gradient_track)), ...
    'Invalid road gradient.');

end
