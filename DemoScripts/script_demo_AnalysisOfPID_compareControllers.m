%% script_demo_AnalysisOfPID_compareControllers
% Demo: P, PI and windowed PI control follow the same step, and the error
% each one leaves is compared with its formula.
%
% DRAFT, not yet seen by Sean Brennan (2026_12_25).
%
% How to run: first run script_demo_AnalysisOfPID from the repo root (it
% puts this repo's folders on the path), then either choose this demo from
% its menu, or type:
%       script_demo_AnalysisOfPID_compareControllers
% To open it at a chosen panel, set demoStartPanel first:
%       demoStartPanel = 4; script_demo_AnalysisOfPID_compareControllers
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
secondsPerStep = 3;      % how long each panel shows while playing
windowLengths = [16 64]; % the two windows shown, in samples
endTime = 40;            % seconds simulated; long enough for these windows to settle
sampleTime = 0.02;       % seconds between samples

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
goalText = sprintf('%s: how P, PI and windowed PI control follow a step', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The step to follow, and no noise
timeValues = (0:sampleTime:endTime)';
referenceInput = ones(size(timeValues));
noNoise = zeros(size(timeValues));

% The same plant under four controllers: P, two windows, and PI
controllerList = [0, windowLengths, Inf];
outputs = zeros(numel(timeValues), numel(controllerList));
for ith_controller = 1:numel(controllerList)
	outputs(:,ith_controller) = fcn_AnalysisOfPID_simulateLoop(referenceInput, noNoise, controllerList(ith_controller), SampleTime=sampleTime);
end

% The error each leaves in the end, and the formula for it: once all errors
% in the window are equal, the integral is (window length)*(sample time)
% times the error
gainKp = 0.9*3/0.65;
gainKi = 0.3*gainKp/0.65;
finalErrors = 1 - outputs(end,:);
formulaErrors = 1./(1 + gainKp + gainKi*[0, windowLengths, Inf]*sampleTime);

% What the drawing function needs, in one structure
sceneData.TimeValues = timeValues;
sceneData.ReferenceInput = referenceInput;
sceneData.Outputs = outputs;
sceneData.ControllerNames = [{'P'}, arrayfun(@(m) sprintf('Windowed PI, %.0f samples (%.1f s)', m, m*sampleTime), windowLengths, 'UniformOutput', false), {'PI'}];
sceneData.FinalErrors = finalErrors;

%% The panels: one per step of the story
% Each panel's drawing function draws the whole scene up to that panel
% (its "stage"), from scratch, so any panel can be shown again.
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): make the output of a plant follow a step from 0 to 1'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): the plant has gain 1, a time constant of 3 s and a delay of 0.65 s. There is no noise.'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: P control acts only on the present error. It stops short: an error of %.3f stays.', finalErrors(1))}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: PI control also adds up all past errors. The error goes to %.3f.', abs(finalErrors(end)))}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 5: windowed PI control adds up only the last %.0f errors. It lies between the two: %.3f stays.', windowLengths(1), finalErrors(2))}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6: a longer window, %.0f errors, leaves less, %.3f, but the output swings for longer.', windowLengths(2), finalErrors(3))}, ...
	1, secondsPerStep, drawStage(5)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 7 (summary): the error that stays is 1/(1 + Kp + Ki x window time): %.3f, %.3f, %.3f and %.0f.', formulaErrors); ...
	'Notice: a window of the errors trades this lasting error against the time the output keeps swinging.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(6))];

%% Play the panels
fcn_AnalysisOfPID_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnalysisOfPID_compareControllers', StartPanel=startPanel);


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

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage)
% Draws the scene up to a stage (1 the step to follow, 2 P control, 3 PI
% control, 4 the short window, 5 the long window, 6 the errors that stay)
% into cleared axes.
stepLines = {};
grid(demoAxes,'on');
xlim(demoAxes,[0 sceneData.TimeValues(end)]);
ylim(demoAxes,[0 1.6]);
xlabel(demoAxes,'time (s)');
ylabel(demoAxes,'output');

plot(demoAxes, sceneData.TimeValues, sceneData.ReferenceInput, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 2, ...
	'DisplayName', 'The step to follow');

% The order the controllers appear in: P, PI, then the two windows
appearOrder = [1 4 2 3];
lineColors = [0 0 0; 0.1 0.6 0.2; 0.2 0.4 0.8; 0.8 0.2 0.1];
for ith_line = appearOrder(1:min(stage-1,4))
	plot(demoAxes, sceneData.TimeValues, sceneData.Outputs(:,ith_line), '-', 'Color', lineColors(ith_line,:), 'LineWidth', 2, ...
		'DisplayName', sceneData.ControllerNames{ith_line});
end

% Stage 6: the error each controller leaves
if stage >= 6
	errorLines = cell(1,4);
	for ith_line = 1:4
		errorLines{ith_line} = sprintf('%s: %.3f', sceneData.ControllerNames{ith_line}, abs(sceneData.FinalErrors(ith_line)));
	end
	text(demoAxes, 0.98, 0.05, [{'Error after 40 s'}, errorLines], 'Units', 'normalized', ...
		'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'BackgroundColor', 'w', 'EdgeColor', 'k');
end
legend(demoAxes); % fcn_AnalysisOfPID_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawScene
