
%% WT02 - Tyre Geometry and Rolling Radius
% Warwick Eco Racing | Shell Eco-marathon 2027
% Poland 2026 competition reference

clear; clc; close all;

%% 1. Candidate tyre sizes

Tyre = ["100/90-14"; "90/90-14"; ...
        "80/90-16"; "80/90-17"; "90/90-18"];

Width_mm  = [100; 90; 80; 80; 90];
Aspect_pc = [90; 90; 90; 90; 90];
Rim_in    = [14; 14; 16; 17; 18];

%% 2. Tyre geometry

Sidewall_mm = Width_mm .* Aspect_pc ./ 100;

OD_mm = Rim_in .* 25.4 + 2 .* Sidewall_mm;

Radius_mm = OD_mm ./ 2;

Circumference_m = pi .* OD_mm ./ 1000;

%% 3. Wheel rotational speed

v_mps = 25.03 / 3.6;  % Reference avg speed [m/s]

Wheel_rpm = (v_mps ./ Circumference_m) .* 60;

%% 4. Illustrative wheel braking torque

% These values are provisional, not vehicle design targets
Fwheel_N = 200;     % Longitudinal force per wheel [N]

Torque_Nm = Fwheel_N .* Radius_mm ./ 1000;

%% 5. Results table

Results = table(Tyre, Rim_in, Width_mm, ...
    OD_mm, Radius_mm, Wheel_rpm, Torque_Nm);

disp(Results);

%% 6. Geometry comparison plots

figure('Color','w');
bar(categorical(Tyre), Radius_mm);
xlabel('Nominal Tyre Size');
ylabel('Unloaded Tyre Radius [mm]');
title('Comparison of Nominal Tyre Radius');
grid on;

figure('Color','w');
bar(categorical(Tyre), Torque_Nm);
xlabel('Nominal Tyre Size');
ylabel('Illustrative Wheel Brake Torque [N m]');
title('Effect of Tyre Radius on Braking Torque');
grid on;

%% 7. Save results

writetable(Results, 'WT02_Tyre_Geometry.csv');

% Export figures as high-resolution PNG images
exportgraphics(figure(1), 'WT02_Tyre_Radius.png', ...
    'Resolution', 300);

exportgraphics(figure(2), 'WT02_Brake_Torque.png', ...
    'Resolution', 300);
