% script_AnalysisOfPID_averageNoiseDraws.m
% Finds the best integral window from many draws of the noise, not from one.
%
% The study (script_comparePandWindowedPIcontrollers_v3) compares P, Clegg
% PI, windowed PI and PI control by the area under the Allan variance curve
% of the integral of the true error, for ONE draw of the random noise. This
% script repeats that comparison for many draws, with the same plant, input
% and noise levels, and averages the areas and the mean squared errors.
%
% Every controller gets the same noise in the same draw. So two controllers
% are compared by their difference in each draw, which is much steadier than
% comparing their two averages.
%
% Run script_demo_AnalysisOfPID first: it installs the libraries and sets
% the path. Then:
%     script_AnalysisOfPID_averageNoiseDraws
% Takes about 2 minutes per setting for 100 draws. No Simulink is needed.
% It saves nothing. It leaves its results in the variable drawResults, one
% element per setting, and plots one figure per setting.
%
% DEPENDENCIES: AllanVarianceClassLibrary (fcn_AVAR_favar), Statistics and
% Machine Learning Toolbox (used by the two noise functions)
%
% This script was written on 2026_12_25 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% REVISION HISTORY:
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_AnalysisOfPID_averageNoiseDraws
%   % * First write of the script

%% Settings (EDIT HERE)
numberOfDraws        = 100;    % how many draws of the noise to average
numberOfTimeSteps    = 2^18;   % keep this a power of 2
samplingFrequency    = 50;     % [Hz]
powerSpectralDensity = 0.0004; % white noise [unit^2 s]

% The settings to compare, one row each. The marked window is the one that
% the study's saved figures mark as the best.
%             tau [s], td [s], random walk coefficient [unit/sqrt(s)], marked window [samples]
settingRows = [3,      0.65,   0.002,                                  512; ...
               3,      0.65,   0.01,                                   32; ...
               2,      0.32,   0.002,                                  256];

%% Run the draws
powerOfTwo           = round(log2(numberOfTimeSteps));
correlationIntervals = 2.^(0:powerOfTwo-3)';
windowLengths        = [0; -1; correlationIntervals; Inf]; % 0 for P, -1 for Clegg PI, Inf for PI
oldRandomState       = rng; % put back at the end

clear drawResults
for indexSetting = size(settingRows,1):-1:1 % from last to first, so that drawResults gets its full size at once
    fprintf(1,'Setting %d of %d: %d draws, %d controllers each...\n',...
        indexSetting,size(settingRows,1),numberOfDraws,numel(windowLengths));
    drawResults(indexSetting) = fcn_INTERNAL_runSetting(settingRows(indexSetting,:),numberOfDraws,...
        numberOfTimeSteps,samplingFrequency,powerSpectralDensity,windowLengths,correlationIntervals);
end
rng(oldRandomState);

%% Print and plot the results
for indexSetting = 1:numel(drawResults)
    fcn_INTERNAL_printSetting(drawResults(indexSetting));
    fcn_INTERNAL_plotSetting(drawResults(indexSetting),300000+indexSetting);
end

%% Functions follow
function result = fcn_INTERNAL_runSetting(settingRow,numberOfDraws,numberOfTimeSteps,...
    samplingFrequency,powerSpectralDensity,windowLengths,correlationIntervals)
% Runs every controller for the study's own draw and for each new draw
result.timeConstant          = settingRow(1);
result.deadTime              = settingRow(2);
result.randomWalkCoefficient = settingRow(3);
result.markedWindow          = settingRow(4);
result.windowLengths         = windowLengths;
result.areas              = zeros(numberOfDraws,numel(windowLengths));
result.meanSquaredErrors  = zeros(numberOfDraws,numel(windowLengths));
timerValue = tic;
for indexDraw = 0:numberOfDraws
    % The input is made first, from the same random numbers as in the study,
    % so it is the same in every draw. Draw 0 goes on with those numbers and
    % so gets the study's own noise. It is kept apart from the averages.
    rng('default');
    referenceInput = fcn_INTERNAL_makeStudyInput(numberOfTimeSteps,samplingFrequency);
    if indexDraw>0
        rng(indexDraw);
    end
    whiteNoise = fcn_AVAR_generateWhiteNoise(powerSpectralDensity,samplingFrequency,numberOfTimeSteps);
    randomWalk = fcn_AVAR_generateRandomWalk(result.randomWalkCoefficient,samplingFrequency,numberOfTimeSteps);
    measurementNoise = whiteNoise + randomWalk - randomWalk(1);

    areas  = zeros(1,numel(windowLengths));
    errors = zeros(1,numel(windowLengths));
    for indexWindow = 1:numel(windowLengths)
        [~,trueError] = fcn_AnalysisOfPID_simulateLoop(referenceInput,measurementNoise,...
            windowLengths(indexWindow),TimeConstant=result.timeConstant,...
            DeadTime=result.deadTime,SampleTime=1/samplingFrequency,FigNum=-1);
        errorIntegral = cumsum(trueError)/samplingFrequency;
        allanVariance = fcn_AVAR_favar([errorIntegral; 0],correlationIntervals);
        areas(indexWindow)  = 0.5*sum(allanVariance(1:end-1)+allanVariance(2:end)); % as in the study
        errors(indexWindow) = mean(trueError.^2);
    end

    if 0==indexDraw
        result.studyAreas             = areas;
        result.studyMeanSquaredErrors = errors;
    else
        result.areas(indexDraw,:)             = areas;
        result.meanSquaredErrors(indexDraw,:) = errors;
        if 0==mod(indexDraw,20)
            fprintf(1,'  %d draws done, %.0f s\n',indexDraw,toc(timerValue));
        end
    end
end
result.referenceInput = referenceInput;
result.areaSummary    = fcn_INTERNAL_summarize(result.areas);
result.errorSummary   = fcn_INTERNAL_summarize(result.meanSquaredErrors);
end % Ends fcn_INTERNAL_runSetting

function referenceInput = fcn_INTERNAL_makeStudyInput(numberOfTimeSteps,samplingFrequency)
% The random on/off (PRBS) input of the v3 script, between 1 and 2, with the
% same use of random numbers. Holds are 5 to 20 s long, except one: as in the
% v3 script, the longest hold takes up the whole difference to the wanted
% length (at 2^18 samples it is 50 s long).
shortestHold = 5*samplingFrequency;
longestHold  = 20*samplingFrequency;
holdLengths  = randi([shortestHold,longestHold],ceil(2*numberOfTimeSteps/(shortestHold+longestHold)),1);
[~,indexLongest] = max(holdLengths);
holdLengths(indexLongest) = holdLengths(indexLongest) - (sum(holdLengths)-numberOfTimeSteps);
rand(numel(holdLengths),1); % the v3 script draws these too, for a disturbance it does not use
holdValues     = 1 + mod((1:numel(holdLengths))',2); % 2, 1, 2, 1, ...
referenceInput = repelem(holdValues,holdLengths);
end % Ends fcn_INTERNAL_makeStudyInput

function summary = fcn_INTERNAL_summarize(values)
% values: one row per draw, one column per controller; PI is the last column.
% A standard error says how far an average may be off, given the number of
% draws; about 2 of them are taken as the limit of what can be told apart.
numberOfDraws = size(values,1);
summary.average       = mean(values,1);
summary.standardError = std(values,0,1)/sqrt(numberOfDraws);
[~,summary.indexBest] = min(summary.average);

% How much worse than the best, and than PI, compared draw by draw
differences = values - values(:,summary.indexBest);
summary.aboveBest              = mean(differences,1);
summary.aboveBestStandardError = std(differences,0,1)/sqrt(numberOfDraws);
summary.flagTiedWithBest       = summary.aboveBest <= 2*summary.aboveBestStandardError;
differences = values - values(:,end);
summary.abovePI              = mean(differences,1);
summary.abovePIStandardError = std(differences,0,1)/sqrt(numberOfDraws);

% In how many draws each controller was the best one
[~,indexBestOfDraw] = min(values,[],2);
summary.timesBest   = accumarray(indexBestOfDraw,1,[size(values,2) 1])';
end % Ends fcn_INTERNAL_summarize

function label = fcn_INTERNAL_windowLabel(windowLength)
% The name of a controller, from its window length
if 0==windowLength
    label = 'P';
elseif -1==windowLength
    label = 'Clegg';
elseif isinf(windowLength)
    label = 'PI';
else
    label = sprintf('%d',windowLength);
end
end % Ends fcn_INTERNAL_windowLabel

function fcn_INTERNAL_printSetting(result)
% A table with one row per controller. A star marks the controllers that
% these draws cannot tell apart from the best one.
fprintf(1,'\ntau = %g s, td = %g s, random walk %g: averages of %d draws\n',...
    result.timeConstant,result.deadTime,result.randomWalkCoefficient,size(result.areas,1));
fprintf(1,'%8s | %10s %9s  %10s %9s %5s | %10s %10s %5s\n','window','area','+/-',...
    'minus PI','+/-','best','mean sq.','+/-','best');
for indexWindow = 1:numel(result.windowLengths)
    area         = result.areaSummary;
    squaredError = result.errorSummary;
    stars = {' ','*'};
    fprintf(1,'%8s | %10.4g %9.2g%s %10.4g %9.2g %5d | %10.5g %10.2g%s %4d\n',...
        fcn_INTERNAL_windowLabel(result.windowLengths(indexWindow)),...
        area.average(indexWindow),area.standardError(indexWindow),stars{1+area.flagTiedWithBest(indexWindow)},...
        area.abovePI(indexWindow),area.abovePIStandardError(indexWindow),area.timesBest(indexWindow),...
        squaredError.average(indexWindow),squaredError.standardError(indexWindow),...
        stars{1+squaredError.flagTiedWithBest(indexWindow)},squaredError.timesBest(indexWindow));
end
fprintf(1,'Smallest average area: %s. Smallest average squared error: %s. Marked in the study: %d.\n',...
    fcn_INTERNAL_windowLabel(result.windowLengths(result.areaSummary.indexBest)),...
    fcn_INTERNAL_windowLabel(result.windowLengths(result.errorSummary.indexBest)),result.markedWindow);
fprintf(1,'(+/- is one standard error; * is not told apart from the smallest, within 2 standard errors)\n');
end % Ends fcn_INTERNAL_printSetting

function fcn_INTERNAL_plotSetting(result,figNum)
% The average area against the window length, with the study's one draw
figureHandle = figure(figNum);
clf(figureHandle);
set(figureHandle,'Units','inches','Position',[1 1 6 4.5]);
axesHandle = axes('Parent',figureHandle);
hold(axesHandle,'on');
grid(axesHandle,'on');
flagWindow = isfinite(result.windowLengths) & result.windowLengths>=1;
average    = result.areaSummary.average;
plot(axesHandle,result.windowLengths(flagWindow),result.studyAreas(flagWindow),':',...
    'Color',[0.5 0.5 0.5],'LineWidth',1.5,'DisplayName','Windowed PI, the study''s draw');
errorbar(axesHandle,result.windowLengths(flagWindow),average(flagWindow),...
    2*result.areaSummary.standardError(flagWindow),'m.-','LineWidth',1.5,'MarkerSize',14,...
    'DisplayName','Windowed PI, average \pm 2 std. errors');
yline(axesHandle,average(1),'k-','LineWidth',1.5,'DisplayName','P, average');
yline(axesHandle,average(end),'r-','LineWidth',1.5,'DisplayName','PI, average');
yline(axesHandle,average(2),'b--','LineWidth',1.5,'DisplayName','Clegg PI, average');
xline(axesHandle,result.markedWindow,'--','Color',[0 0.6 0],'LineWidth',1.5,'DisplayName','Marked in the study');
set(axesHandle,'XScale','log','YScale','log');
xlabel(axesHandle,'integral window (samples)');
ylabel(axesHandle,'area under the AVAR curve (unit^2)');
title(axesHandle,sprintf('tau = %g s, random walk %g: %d draws',...
    result.timeConstant,result.randomWalkCoefficient,size(result.areas,1)));
legend(axesHandle,'Location','southoutside','NumColumns',2);
end % Ends fcn_INTERNAL_plotSetting
