%% Load Data
load("data_ann_arbor.mat", "results", "Solar", "T_ext");
results_ann_arbor = results;
Solar_ann_arbor = Solar;
T_ext_ann_arbor = T_ext;
load("data_vegas.mat", "results", "Solar", "T_ext");
results_vegas = results;
Solar_vegas = Solar;
T_ext_vegas = T_ext;
load("data_atlanta.mat", "results", "Solar", "T_ext");
results_atlanta = results;
Solar_atlanta = Solar;
T_ext_atlanta = T_ext;

%% Graph Data
fig1 = figure('Color', 'w', 'Name', 'Roof Strategy Comparison');

% Plot Outdoor Conditions
subplot(1,2,1);
yyaxis left
plot(time_hrs, T_ext_ann_arbor, 'r-', 'LineWidth', 2); ylabel('Outdoor Temp (°C)');
hold on;
plot(time_hrs, T_ext_atlanta, 'r--', 'LineWidth', 2); ylabel('Outdoor Temp (°C)');
plot(time_hrs, T_ext_vegas, 'r-.', 'LineWidth', 2); ylabel('Outdoor Temp (°C)');
yyaxis right
area(time_hrs, Solar, 'FaceColor', [1 0.9 0], 'FaceAlpha', 0.3); ylabel('Solar (W/m^2)');
yyaxis left
legend('Ann Arbor', 'Atlanta', 'Las Vegas', 'Solar Radiation', 'Location', 'northeast');
ylim([10 45]);
xlim([0 24]);
title('Environmental Forcing (Input)', 'Color', 'k');
grid on; xlabel('Time (hr)', 'Color', 'k');
ax = gca; ax.YAxis(1).Color = 'k';
ax.YAxis(2).Color = 'k';
ax.XColor = 'k';
hold off;

% Plot Heat Gain into Building
subplot(1,2,2);
hold on;
colors = {'#7f8c8d', '#3498db', '#9b59b6', '#27ae60'};
for i = 1:length(fields)
    plot(time_hrs, results_ann_arbor(i,:), 'Color', colors{i}, 'LineWidth', 2.5, 'DisplayName', strategies.(fields{i}).name);
end
for i = 1:length(fields)
    plot(time_hrs, results_atlanta(i,:), '--', 'Color', colors{i}, 'LineWidth', 2.5, 'DisplayName', strategies.(fields{i}).name);
end
for i = 1:length(fields)
    plot(time_hrs, results_vegas(i,:), '-.', 'Color', colors{i}, 'LineWidth', 2.5, 'DisplayName', strategies.(fields{i}).name);
end
ylim([-5 30]);
xlim([0 24]);
ax = gca; ax.YAxis(1).Color = 'k';
ax.XColor = 'k';

title('Heat Flux Entering Living Space', 'Color', 'k');
xlabel('Time (hr)', 'Color', 'k');
ylabel('Heat Flux Entering Home (W/m^2)');
legend('Standard Roof', 'Cool Roof (High Albedo)', 'Phase Change Material', ...
    'Green Roof (Soil + Veg)', 'Location', 'northeast');

figure_name = "heat_flow" + suffix + ".png";
saveas(fig1, "combined_data.png");
grid on;