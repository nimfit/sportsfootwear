%% Import the footwear dataset
data = readtable("footwear_dataset.csv");
%% Explore the first few rows of the dataset
head(data);
size(data);
data.Properties.VariableNames
%% Clean data
%Remove future order_dates
future = data.order_date > datetime('today');
numfuture = sum(future);
futurepct = 100 * numfuture / height(data);
%% Validate Dataset
% Check for missing values
missingCount = sum(ismissing(data));
%Check date range
min(data.order_date)
max(data.order_date)
%Identify future orders
futureRows = data.order_date > datetime('today');

%Calculate number and percentage of future orders
numFuture = sum(futureRows);
futurePct = 100 * numFuture / height(data);
%Filter out the rows that are dated in the future
%With a cutoff for 8/16/2026, only consider on or before the cutoff date
validrows = data.order_date <= datetime(2026,8,16);
filtereddata = data(validrows, :);
max(filtereddata.order_date);
%Remove duplicates
[~, idx] = unique(data.order_id, 'stable');
validrows = validrows & ismember((1:height(data))', idx);
cleandata = data(validrows, :);
writetable(cleandata, 'cleaned_shoesdataset.csv')
%% Form hypothesis and steps 1-2 of the hypothesis test
%Significance level 
alpha = 0.05;
%Descriptive statistics about discount
mean_discount = mean(cleandata.discount_percent);
median_discount = median(cleandata.discount_percent);
range_discount = max(cleandata.discount_percent) - min(cleandata.discount_percent);
var_discount = var(cleandata.discount_percent);
std_discount = std(cleandata.discount_percent);
%Descriptive statistics about units sold
mean_units = mean(cleandata.units_sold);
median_units = median(cleandata.units_sold);
range_units = max(cleandata.units_sold) - min(cleandata.units_sold);
var_units = var(cleandata.units_sold);
std_units = std(cleandata.discount_percent);
%Grab sample size
n = height(cleandata);
%Print out the statistics
fprintf('--- Descriptive Statistics ---\n');
fprintf('Discount Percentage:\n');
fprintf('  Mean: %.2f\n', mean_discount);
fprintf('  Median: %.2f\n', median_discount);
fprintf('  Range: %.2f\n', range_discount);
fprintf('  Variance: %.2f\n', var_discount);
fprintf('  Standard Deviation: %.2f\n\n', std_discount);
fprintf('Units Sold:\n');
fprintf('  Mean: %.2f\n', mean_units);
fprintf('  Median: %.2f\n', median_units);
fprintf('  Range: %.2f\n', range_units);
fprintf('  Variance: %.2f\n', var_units);
fprintf('  Standard Deviation: %.2f\n', std_units);
fprintf('\nSample Size: %d\n', n);
%% Analysis on Discount - Bar Graph
discount_levels = [0 5 10 15 20 30];
avgunits = zeros(size(discount_levels));
for i = 1:length(discount_levels)
    rows = cleandata.discount_percent == discount_levels(i);
    avgunits(i) = mean(cleandata.units_sold(rows));
end
discount_table = table(discount_levels', avgunits', ...
    'VariableNames', {'DiscountPercent', 'AverageUnitsSold'});
bar(discount_table.DiscountPercent, discount_table.AverageUnitsSold);
xlabel('Discount Percentage');
ylabel('Average Units Sold');
title('Average Units Sold by Discount Percentage');
%% Analysis on Discount - Box Plot
boxplot(cleandata.units_sold, cleandata.discount_percent);
xlabel('Discount Percentage');
ylabel('Units Sold');
title('Distribution of Units Sold by Discount Percentage');
%% Analysis on Discount - Scatter Plot
scatter(cleandata.discount_percent, cleandata.units_sold, 10, 'filled', ...
    'MarkerFaceAlpha', 0.2, 'MarkerEdgeAlpha', 0.2);
xlabel('Discount Percentage');
ylabel('Units Sold');
title('Discount Percentage vs. Units Sold');
grid on
%% Finding correlation
r = corr(cleandata.discount_percent, cleandata.units_sold);
%% Hypothesis Test
%We are testing where null hypothesis H0: rho = 0, HA: rho != 0
[r,p] = corr(cleandata.discount_percent, cleandata.units_sold);
fprintf('Correlation coefficient (r): %.4f\n', r);
fprintf('P-value: %.4f\n', p);
fprintf('Significance level (alpha): %.2f\n', alpha);
if p < alpha
    fprintf('Result: Reject the null hypothesis.\n');
    fprintf('There is statistically significant evidence of a linear association.\n');
else
    fprintf('Result: Fail to reject the null hypothesis.\n');
    fprintf('There is not sufficient evidence of a linear association.\n');
end
z = atanh(r);
se = 1 / sqrt(n - 3);

zLower = z - 1.96 * se;
zUpper = z + 1.96 * se;

rLower = tanh(zLower);
rUpper = tanh(zUpper);
fprintf('95%% Confidence Interval for population correlation: [%.4f, %.4f]\n', rLower, rUpper);
