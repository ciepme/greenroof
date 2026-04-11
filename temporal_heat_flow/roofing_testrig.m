%% Residential Roof Thermal Impact Simulator
% Compares Cool Roofs, PCM, and Green Roofs against a Standard Roof.

clear; clc; close all;

%% 1. Simulation Parameters
time_days = 7;
time_hrs = 0:0.1:(24*time_days);          % 24-hour simulation
T_ext_max = 35;               % Peak outdoor temperature (°C)
T_ext_min = 20;               % Minimum outdoor temperature (°C)
Solar_max = 1000;             % Peak Solar Radiation (W/m^2)
T_indoor_set = 22;            % Indoor AC setpoint (°C)
num_hours_light = 12;         % Hours of sunlight per day
solar_offset = 100;           % vertical offset in sinusoid to create longer days
melt_error = 2;

%switch for location
location = 3;
if location == 1 % Las Vegas
    T_ext_max = 41.7; % https://www.8newsnow.com/weather/what-is-the-weather-in-las-vegas-like-in-july/
    T_ext_min = 28.3;
    num_hours_light = 14;
    suffix = "_vegas";
elseif location == 2
    T_ext_max = 28.9; % https://www.accuweather.com/en/us/ann-arbor-charter-township/48105/july-weather/2637321
    T_ext_min = 15.6;
    num_hours_light = 14.9;
    suffix = "_ann_arbor";
elseif location == 3 % Atlanta
    T_ext_max = 31.1; % https://weatherspark.com/m/15598/7/Average-Weather-in-July-in-Atlanta-Georgia-United-States
    T_ext_min = 21.7;
    num_hours_light = 14.1;
    suffix = "_atlanta";
end

% Sunrise/Sunset Timing
sunrise = 12 - (num_hours_light / 2); % 5 AM
sunset  = 12 + (num_hours_light / 2); % 7 PM

% mod(time_hrs, 24) ensures every day follows the same pattern
t_daily = mod(time_hrs, 24); 

% Temperature Profile
T_ext = (T_ext_max - T_ext_min)/2 * -cos(2*pi*(t_daily-4)/24) + (T_ext_max + T_ext_min)/2;

% Solar Profile (Corrected Sine for 14 hrs of light)
Solar = Solar_max * sin(pi * (t_daily - sunrise) / num_hours_light);
Solar(t_daily < sunrise | t_daily > sunset) = 0; % Night is zero

%% 2. Define Material Strategies
% Properties: [Solar Reflectance (0-1), R-Value (m^2K/W), Thermal Mass (J/kgK)]
% https://en.wikipedia.org/wiki/Table_of_specific_heat_capacities#:~:text=Table_title:%20Mass%20heat%20capacity%20of%20building%20materials,Phase:%20liquid%20%7C%20cP%20J%E2%8B%85g%E2%88%921%E2%8B%85K%E2%88%921:%200.840%20%7C
% https://www.energy.gov/energysaver/cool-roofs
% https://coolcalifornia.arb.ca.gov/roof-product-comparison
% https://www.sciencedirect.com/science/article/pii/S0360132306001752
strategies = struct(...
    'Standard',  struct('alpha', 0.1, 'R', 2.0, 'Cp', 920,  'name', 'Standard Roof', 'melt', 100, 'Qmelt', 1000), ...
    'CoolRoof',  struct('alpha', 0.75, 'R', 2.0, 'Cp', 920,  'name', 'Cool Roof (High Albedo)', 'melt', 100, 'Qmelt', 1000), ...
    'PCM',       struct('alpha', 0.1, 'R', 2.5, 'Cp', 4000, 'name', 'Phase Change Material', 'melt', 28, 'Qmelt', 140000/4), ...
    'GreenRoof', struct('alpha', 0.15, 'R', 3.5, 'Cp', 800, 'name', 'Green Roof (Soil + Veg)',  'melt', 100, 'Qmelt', 1000) ...
);

fields = fieldnames(strategies);
results = zeros(length(fields), length(time_hrs));

%% 3. Simulation Loop (Heat Transfer Calculation)
for i = 1:length(fields)
    s = strategies.(fields{i});
    
    for t = 1:length(time_hrs)
        % Calculate External Surface Temperature (Simplified Energy Balance)
        % T_surf = T_ext + (Solar gain absorbed) * R_surface_air
        h_outer = 25; % Convection coefficient
        T_surf = T_ext(t) + (Solar(t) * (1 - s.alpha)) / h_outer;
        
        % Calculate Heat Flux into the building (Q = Delta_T / R)
        % For PCM, we simulate the 'thermal lag' by damping the flux 
        % based on its higher effective heat capacity.
        heat_flux = (T_surf - T_indoor_set) / s.R;
        
        % Apply damping effect of thermal mass (Cp)
        % Higher Cp reduces the peak heat flux entering the room
        Cp_now = s.Cp;
        if s.melt > (T_surf - melt_error) && s.melt < (T_surf + melt_error)
            %Cp_now = s.Qmelt;
            Cp_now = s.Cp;
        end
        results(i, t) = heat_flux * (800 / Cp_now); 
    end
end

data_name =  "data" + suffix + ".mat";
save(data_name);

%% 4. Graphing the Results
fig1 = figure('Color', 'w', 'Name', 'Roof Strategy Comparison');

% Plot Outdoor Conditions
subplot(2,1,1);
yyaxis left
plot(time_hrs, T_ext, 'r-', 'LineWidth', 2); ylabel('Outdoor Temp (°C)');
yyaxis right
area(time_hrs, Solar, 'FaceColor', [1 0.9 0], 'FaceAlpha', 0.3); ylabel('Solar (W/m^2)');
yyaxis left
ylim([10 45]);
title('Environmental Forcing (Input)', 'Color', 'k');
grid on; xlabel('Time (hr)', 'Color', 'k');
ax = gca; ax.YAxis(1).Color = 'k';
ax.YAxis(2).Color = 'k';
ax.XColor = 'k';

% Plot Heat Gain into Building
subplot(2,1,2);
hold on;
colors = {'#7f8c8d', '#3498db', '#9b59b6', '#27ae60'};
for i = 1:length(fields)
    plot(time_hrs, results(i,:), 'Color', colors{i}, 'LineWidth', 2.5, 'DisplayName', strategies.(fields{i}).name);
end
ylim([-5 30]);
ax = gca; ax.YAxis(1).Color = 'k';
ax.XColor = 'k';

title('Heat Flux Entering Living Space', 'Color', 'k');
xlabel('Time (hr)', 'Color', 'k');
ylabel('Heat Flux Entering Home (W/m^2)');
legend('Location', 'northeast');

figure_name = "heat_flow" + suffix + ".png";
saveas(fig1, figure_name);
grid on;