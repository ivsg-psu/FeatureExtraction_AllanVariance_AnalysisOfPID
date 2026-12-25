%% script_demo_AnalysisOfPID_varianceOfError
% Demo: the Allan variance of the error compares P, windowed PI and PI
% control when the measurement holds white noise and a random walk.
%
% DRAFT, not yet seen by Sean Brennan (2026_12_25).
%
% How to run: first run script_demo_AnalysisOfPID from the repo root (it
% puts this repo's folders on the path), then either choose this demo from
% its menu, or type:
%       script_demo_AnalysisOfPID_varianceOfError
% To open it at a chosen panel, set demoStartPanel first:
%       demoStartPanel = 5; script_demo_AnalysisOfPID_varianceOfError
%
% It shows its work as panels in one figure, played by
% fcn_AnalysisOfPID_demoPanels: the text at the top narrates each panel,
% and the buttons along the bottom go back and forward, pause, and change
% speed. It prints nothing to the Command Window. It ends when the reader
% presses Close (or q, or Escape) or closes the figure.
%
% This script was written on 2026_12_25 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: demo script v2.1 (2026-12-22)

% REVISION HISTORY:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - First write of the script, as a draft

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Settings for this demo
secondsPerStep = 4;             % how long each panel shows while playing
powerOfSamples = 16;            % 2^16 samples are simulated (22 minutes)
powerSpectralDensity = 0.0004;  % of the white noise [unit^2 s]
randomWalkCoefficient = 0.002;  % of the random walk [unit/sqrt(s)]
sampleTime = 0.02;              % seconds between samples
noiseSeeds = [2 1 3];           % each seed gives another noise; the first is shown in panels 2 to 5

%% Check that this repo is set up
% Demo scripts use the repo's functions, so the path must be set first.
if ~exist('fcn_AnalysisOfPID_simulateLoop','file') || ~exist('fcn_AnalysisOfPID_demoPanels','file')
	error('Run script_demo_AnalysisOfPID first, from the repo root: it puts this repo''s folders on the path.');
end

%% The goal, and the panel to start at
% The menu sets demoMenuChoice just before it runs this script, so the
% figure carries the option's number. A reader (or an explanation file)
% may set demoStartPanel to open the demo at that panel.
if exist('demoMenuChoice','var')
	demoLabel = sprintf('Demo %s', demoMenuChoice);
	clear demoMenuChoice
else
	demoLabel = 'Demo';
end
goalText = sprintf('%s: compare controllers by the Allan variance of their error', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
numberOfSamples = 2^powerOfSamples;
timeValues = sampleTime*(0:numberOfSamples-1)';

% The controllers: P, windows of 1, 2, 4, ... samples, and PI
correlationIntervals = 2.^(0:powerOfSamples-3)';
controllerList = [0; correlationIntervals; Inf];
numberOfNoises = numel(noiseSeeds);
areaOfVariance = zeros(numberOfNoises, numel(controllerList));
bestWindows = zeros(1, numberOfNoises);

for ith_noise = 1:numberOfNoises
	% The reference and the noise. A random stream of its own, so every run
	% shows the same and the user's own random numbers are left alone.
	noiseStream = RandStream('mt19937ar', 'Seed', noiseSeeds(ith_noise));
	referenceInput = fcn_INTERNAL_makeReference(noiseStream, numberOfSamples);
	measurementNoise = fcn_INTERNAL_makeNoise(noiseStream, numberOfSamples, powerSpectralDensity, randomWalkCoefficient, sampleTime);

	% The measure is the study's: the Allan variance of the integral of the
	% true error, and the area under that curve
	allanVariance = zeros(numel(correlationIntervals), numel(controllerList));
	outputs = zeros(numberOfSamples, numel(controllerList));
	for ith_controller = 1:numel(controllerList)
		[outputs(:,ith_controller), trueError] = ...
			fcn_AnalysisOfPID_simulateLoop(referenceInput, measurementNoise, controllerList(ith_controller), SampleTime=sampleTime);
		allanVariance(:,ith_controller) = fcn_AVAR_favar([sampleTime*cumsum(trueError); 0], correlationIntervals);
	end
	areaOfVariance(ith_noise,:) = 0.5*sum(allanVariance(1:end-1,:) + allanVariance(2:end,:), 1);
	[~, bestIndex] = min(areaOfVariance(ith_noise,:));
	bestWindows(ith_noise) = controllerList(bestIndex);

	% The first noise is the one the panels show in detail
	if 1==ith_noise
		sceneData.TimeValues = timeValues;
		sceneData.ReferenceInput = referenceInput;
		sceneData.MeasurementNoise = measurementNoise;
		sceneData.Outputs = outputs(:,[1, bestIndex, end]);
		sceneData.AllanVariance = allanVariance(:,[1, bestIndex, end]);
	end
end

% What else the drawing function needs
sceneData.CorrelationIntervals = correlationIntervals;
sceneData.AreaOfVariance = areaOfVariance;
sceneData.BestWindows = bestWindows;
bestNames = arrayfun(@(m) sprintf('%.0f samples', m), bestWindows, 'UniformOutput', false);
bestNames(isinf(bestWindows)) = {'PI control'};
bestNames(0==bestWindows) = {'P control'};
sceneData.BestNames = bestNames;

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): choose how much past error the controller should add up when its measurement is noisy'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): the noise on the measurement is white noise plus a random walk, which drifts slowly'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: the output under P, PI, and windowed PI control with a window of %.0f samples (%.1f s)', bestWindows(1), bestWindows(1)*sampleTime)}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({'Panel 4: the Allan variance of the integral of the error, over longer and longer intervals. Lower is better.'}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: the area under such a curve sums it up in one number. It is smallest for a window of %.0f samples.', bestWindows(1))}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): with two other noises of the same size, the best is %s and %s.', bestNames{2:3}); ...
	'Notice: a window can beat both P and PI control, but one noise is not enough to say which window is best.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_AnalysisOfPID_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnalysisOfPID_varianceOfError', StartPanel=startPanel);


%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_makePanel
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction)
% One panel, with the fields fcn_AnalysisOfPID_demoPanels reads
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_makeReference
function referenceInput = fcn_INTERNAL_makeReference(noiseStream, numberOfSamples)
% The reference: 2, then 1, then 2, ..., each held for a random 5 to 20 s
% (250 to 1000 samples), as in the study's v3 script
holdLengths = randi(noiseStream, [250 1000], ceil(numberOfSamples/250)+1, 1);
holdStarts = cumsum([1; holdLengths]);
referenceInput = ones(numberOfSamples,1);
for ith_hold = 1:2:numel(holdLengths)
	referenceInput(holdStarts(ith_hold):min(numberOfSamples, holdStarts(ith_hold+1)-1)) = 2;
end
end % Ends fcn_INTERNAL_makeReference

%% fcn_INTERNAL_makeNoise
function measurementNoise = fcn_INTERNAL_makeNoise(noiseStream, numberOfSamples, powerSpectralDensity, randomWalkCoefficient, sampleTime)
% White noise plus a random walk that starts at zero. The random walk is
% the sum over time of another white noise, as in fcn_AVAR_generateRandomWalk
whiteNoise = sqrt(powerSpectralDensity/sampleTime)*randn(noiseStream, numberOfSamples, 1);
randomWalk = cumsum(randomWalkCoefficient*sqrt(sampleTime)*randn(noiseStream, numberOfSamples, 1));
measurementNoise = whiteNoise + randomWalk - randomWalk(1);
end % Ends fcn_INTERNAL_makeNoise

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws one panel into cleared axes: stage 1 the noise, 2 the outputs, 3
% the Allan variance curves, 4 the area for every window, 5 the same for
% every noise.
stepLines = {};
grid(demoAxes,'on');
lineColors = [0 0 0; 0.8 0.2 0.1; 0.1 0.6 0.2];
lineNames = {'P', sprintf('Windowed PI, %.0f samples', sceneData.BestWindows(1)), 'PI'};
switch stage
	case 1
		plot(demoAxes, sceneData.TimeValues, sceneData.MeasurementNoise, '-', 'Color', [0.2 0.4 0.8], 'DisplayName', 'Noise on the measurement');
		xlim(demoAxes,[0 sceneData.TimeValues(end)]);
		xlabel(demoAxes,'time (s)');
		ylabel(demoAxes,'noise');
	case 2
		plot(demoAxes, sceneData.TimeValues, sceneData.ReferenceInput, '-', 'Color', [0.7 0.7 0.7], 'LineWidth', 5, 'DisplayName', 'Reference');
		for ith_line = 1:3
			plot(demoAxes, sceneData.TimeValues, sceneData.Outputs(:,ith_line), '-', 'Color', lineColors(ith_line,:), 'LineWidth', 1.5, 'DisplayName', lineNames{ith_line});
		end
		xlim(demoAxes, sceneData.TimeValues(end)-[60 0]); % the last minute, where the random walk has had time to drift
		ylim(demoAxes,[0 3]);
		xlabel(demoAxes,'time (s)');
		ylabel(demoAxes,'output');
	case 3
		for ith_line = 1:3
			plot(demoAxes, sceneData.CorrelationIntervals, sceneData.AllanVariance(:,ith_line), '.-', 'Color', lineColors(ith_line,:), 'LineWidth', 2, 'MarkerSize', 14, ...
				'DisplayName', lineNames{ith_line});
		end
		set(demoAxes, 'XScale', 'log', 'YScale', 'log');
		xlabel(demoAxes,'correlation interval (samples)');
		ylabel(demoAxes,'Allan variance');
	case 4
		windowLimits = sceneData.CorrelationIntervals([1 end]);
		areaValues = sceneData.AreaOfVariance(1,:);
		plot(demoAxes, windowLimits, areaValues(1)*[1 1], '--', 'Color', lineColors(1,:), 'LineWidth', 2, 'DisplayName', 'P');
		plot(demoAxes, windowLimits, areaValues(end)*[1 1], '--', 'Color', lineColors(3,:), 'LineWidth', 2, 'DisplayName', 'PI');
		plot(demoAxes, sceneData.CorrelationIntervals, areaValues(2:end-1), '.-', 'Color', [0.2 0.4 0.8], 'LineWidth', 2, 'MarkerSize', 14, 'DisplayName', 'Windowed PI');
		plot(demoAxes, sceneData.BestWindows(1), min(areaValues), 'p', 'MarkerSize', 16, 'MarkerFaceColor', lineColors(2,:), 'MarkerEdgeColor', 'k', ...
			'DisplayName', sprintf('Smallest: %.0f samples', sceneData.BestWindows(1)));
		set(demoAxes, 'XScale', 'log', 'YScale', 'log');
		xlim(demoAxes, windowLimits);
		xlabel(demoAxes,'window of the integral (samples)');
		ylabel(demoAxes,'area under the Allan variance');
	case 5
		noiseColors = [0.2 0.4 0.8; 0.85 0.55 0; 0.5 0.2 0.6];
		for ith_noise = 1:numel(sceneData.BestWindows)
			plot(demoAxes, sceneData.CorrelationIntervals, sceneData.AreaOfVariance(ith_noise,2:end-1), '.-', 'Color', noiseColors(ith_noise,:), ...
				'LineWidth', 2, 'MarkerSize', 14, 'DisplayName', sprintf('Noise %.0f: best is %s', ith_noise, sceneData.BestNames{ith_noise}));
		end
		set(demoAxes, 'XScale', 'log', 'YScale', 'log');
		xlim(demoAxes, sceneData.CorrelationIntervals([1 end]));
		xlabel(demoAxes,'window of the integral (samples)');
		ylabel(demoAxes,'area under the Allan variance');
end
legend(demoAxes); % fcn_AnalysisOfPID_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawScene
