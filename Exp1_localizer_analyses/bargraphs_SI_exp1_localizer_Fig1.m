% Visualize SI changes Localizer
baseDir = '/mnt/AD_dalski_l/projekt-lw_grotheer/projects/emojiKids/Alexia/newPreprocPipeline/Betas_sems_extracted';
roiName = "lh_pOTS_words";
categories = {'words','limbs','faces','houses','objects'};
timepoints = {'loc1','loc2'};     % t1 = loc1, t2 = loc2

%% Preallocate struct for all SI
SI = struct();

for c = 1:length(categories)
    for t = 1:length(timepoints)
        varName = sprintf('SI_%s_vs_all_%s', categories{c}, timepoints{t});
        fileName = sprintf('%s_%s.mat', roiName, varName);

        tmp = load(fullfile(baseDir, fileName));
        SI.(categories{c}).(timepoints{t}) = tmp.(varName);
    end
end
% === Means for each category/timepoint ===
% After the for-loop that builds SI. (keep this block!)
% === Means for each category/timepoint ===
mean_words_loc1   = mean(SI.words.loc1);
mean_words_loc2   = mean(SI.words.loc2);
mean_limbs_loc1   = mean(SI.limbs.loc1);
mean_limbs_loc2   = mean(SI.limbs.loc2);
mean_faces_loc1   = mean(SI.faces.loc1);
mean_faces_loc2   = mean(SI.faces.loc2);
mean_houses_loc1  = mean(SI.houses.loc1);
mean_houses_loc2  = mean(SI.houses.loc2);
mean_objects_loc1 = mean(SI.objects.loc1);
mean_objects_loc2 = mean(SI.objects.loc2);

%% === Collect data matrix and means in correct order ===
data = [ ...
    SI.words.loc1(:),   SI.words.loc2(:), ...
    SI.limbs.loc1(:),   SI.limbs.loc2(:), ...
    SI.faces.loc1(:),   SI.faces.loc2(:), ...
    SI.houses.loc1(:),  SI.houses.loc2(:), ...
    SI.objects.loc1(:), SI.objects.loc2(:) ...
    ];
nSubj   = size(data,1);
nConds  = size(data,2);

xvalues = mean(data,1);                    % means per condition
xerror  = std(data,[],1) ./ sqrt(nSubj);   % SEM per condition

labels = {'W1','W2','L1','L2','F1','F2','H1','H2','O1','O2'};

%% === Figure and colors ===
figHandle = figure('Color','w'); hold on

cols = [ ...
    160 202 120;   % W1
    94 179 66;     % W2
    251 188 125;   % L1
    233 105 0;     % L2
    246 220 135;   % F1
    202 155 35;    % F2
    155 202 233;   % H1
    84 150 206;    % H2
    211 169 206;   % O1
    183 120 179    % O2
] / 255;

%% === Figure ===
figHandle = figure('Color','w'); hold on

%% Bars (color-per-bar)
usedMyBar = false;
if exist('mybar','file') == 2
    try
        cap = char(labels);   % char array for mybar
        mybar(xvalues, cap, [], cols, 2);
        usedMyBar = true;
    catch
        % fall back to built-in bar if mybar fails
    end
end

if ~usedMyBar
    b = bar(1:nConds, xvalues, 'FaceAlpha',0.6, 'FaceColor','flat');
    for k = 1:nConds
        b.CData(k,:) = cols(k,:);   % assign condition-specific color
    end
end

b = bar(1:nConds, xvalues, 'FaceAlpha', 1.0, 'FaceColor','flat');
for k = 1:nConds
    b.CData(k,:) = cols(k,:);   % original full color
end

%% Overlay subject dots
dotSize    = 35;
darkFactor = 0.7;   % slightly darker than bar color
alphaVal   = 0.7;   % transparency

for k = 1:nConds
    x = repmat(k, nSubj, 1);   % no jitter (can add if you want)
    dotColor = cols(k,:) * darkFactor;
    scatter(x, data(:,k), dotSize, ...
        'filled', ...
        'MarkerFaceColor', dotColor, ...
        'MarkerFaceAlpha', alphaVal, ...
        'MarkerEdgeColor', 'none');
end

%% Error bars (SEM)
errorbar(1:nConds, xvalues, xerror, 'k', ...
    'LineStyle','none', 'LineWidth',1.5);

%% Axes styling 
set(gca, 'XTick', 1:nConds, 'XTickLabel', labels, ...
    'FontSize',16, 'FontName','Arial', 'FontWeight','bold', 'LineWidth',2);

ylim([-0.2 0.35]);              % adjust if needed
yticks(-0.2:0.1:0.3);
ylabel('Selectivity index','FontSize',16, ...
       'FontName','Arial','FontWeight','bold');

pbaspect([1 1 2]);
box off
%% --- Save the figure ---
outputFolder = baseDir;
fileBase     = sprintf('%s_SI_loc1_loc2_%s', roiName);

print(figHandle, fullfile(outputFolder, fileBase + "scatter"), '-dtiff', '-r600');
print(figHandle, fullfile(outputFolder, fileBase + "scatter"), '-djpeg', '-r600');
print(figHandle, fullfile(outputFolder, fileBase + "scatter"), '-dpdf', '-r600');

%% Paired t-tests: t1 vs t2 for each category

% Category order
cats = {'words','limbs','faces','houses','objects'};

t1 = {SI_words_loc1,  SI_limbs_loc1,  SI_faces_loc1,  SI_houses_loc1,  SI_objects_loc1};
t2 = {SI_words_loc2,  SI_limbs_loc2,  SI_faces_loc2,  SI_houses_loc2,  SI_objects_loc2};

nCats = numel(cats);
p_raw  = zeros(1,nCats);
tstat  = zeros(1,nCats);
dz     = zeros(1,nCats);

% Paired tests + effect sizes
for i = 1:nCats
    [~, p_raw(i), ~, stats] = ttest(t1{i}, t2{i});
    tstat(i) = stats.tstat;

    % Cohen’s dz (within-subject effect size)
    diffVals = t2{i} - t1{i};
    dz(i)     = mean(diffVals) / std(diffVals);
end

%% Holm–Bonferroni correction
[p_sorted, idx] = sort(p_raw); % ascending order
m = nCats;

sig_holm_sorted = false(1,m);
for k = 1:m
    alpha_k = 0.05 / (m - k + 1);
    if p_sorted(k) < alpha_k
        sig_holm_sorted(k) = true;
    else
        break
    end
end

% Map back to original category order
sig_holm = false(1,m);
sig_holm(idx) = sig_holm_sorted;

%% Results table
results = table(cats', tstat', p_raw', sig_holm', dz',...
    'VariableNames', {'Category','t','p_uncorrected','Significant_Holm','Cohens_dz'})

disp('Alpha Holm-corrected family-wise = 0.05')