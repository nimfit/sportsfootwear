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