%% script_demo_AnalysisOfPID_cleggReset
% Demo: Clegg PI control, whose integral starts again from zero each time
% the tracking error changes sign, beside plain PI control.
%
% DRAFT, not yet seen by Sean Brennan (2026_12_25).
%
% How to run: first run script_demo_AnalysisOfPID from the repo root (it
% puts this repo's folders on the path), then either choose this demo from
% its menu, or type:
%       script_demo_AnalysisOfPID_cleggReset
% To open it at a chosen panel, set demoStartPanel first:
%       demoStartPanel = 4; script_demo_AnalysisOfPID_cleggReset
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
endTime = 40;            % seconds simulated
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
goalText = sprintf('%s: an integral that starts again when the error changes sign', demoLabel);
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

% PI control (Inf) and Clegg PI control (-1)
[outputPI, errorPI, ~, integralPI] = fcn_AnalysisOfPID_simulateLoop(referenceInput, noNoise, Inf, SampleTime=sampleTime);
[outputClegg, errorClegg, ~, integralClegg] = fcn_AnalysisOfPID_simulateLoop(referenceInput, noNoise, -1, SampleTime=sampleTime);

% What the summary compares: how far the output rises past 1, and when it
% comes within 5% of 1 for good
overshootPI = max(outputPI)-1;
overshootClegg = max(outputClegg)-1;
settleTimePI = timeValues(find(abs(errorPI)>0.05, 1, 'last'));
settleTimeClegg = timeValues(find(abs(errorClegg)>0.05, 1, 'last'));

% What the drawing function needs, in one structure
sceneData.TimeValues = timeValues;
sceneData.ReferenceInput = referenceInput;
sceneData.OutputPI = outputPI;
sceneData.OutputClegg = outputClegg;
sceneData.IntegralPI = integralPI;
sceneData.IntegralClegg = integralClegg;
sceneData.ResultLines = {'                PI   Clegg PI'; ...
	sprintf('rises past 1  %.2f       %.2f', overshootPI, overshootClegg); ...
	sprintf('within 5%%   %4.1f s     %4.1f s', settleTimePI, settleTimeClegg)};

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): see what changes when a PI controller drops its integral at each change of the error''s sign'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({'Panel 2 (setup): the plant has gain 1, a time constant of 3 s and a delay of 0.65 s. There is no noise.'}, ...
	1, secondsPerStep, drawStage(1)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 3: plain PI control rises past 1 by %.2f, and is within 5%% of 1 after %.1f s', overshootPI, settleTimePI)}, ...
	1, secondsPerStep, drawStage(2)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: Clegg PI control rises a little less, %.2f, but needs %.1f s', overshootClegg, settleTimeClegg)}, ...
	1, secondsPerStep, drawStage(3)); ...
	fcn_INTERNAL_makePanel({'Panel 5: why: each time the error changes sign, the Clegg integral drops to zero and must build up again'}, ...
	1, secondsPerStep, drawStage(4)); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 6 (summary): here Clegg PI rises %.2f past 1 in place of %.2f, and settles %.1f s later.', overshootClegg, overshootPI, settleTimeClegg-settleTimePI); ...
	'Notice: this plant needs a steady input to stay at 1. PI control keeps it in its integral; Clegg PI loses it at each reset.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(5))];

%% Play the panels
fcn_AnalysisOfPID_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnalysisOfPID_cleggReset', StartPanel=startPanel);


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
% Draws one panel into cleared axes: stage 1 the step to follow, 2 PI
% control, 3 Clegg PI control too, 4 the two integrals, 5 both outputs
% with the results.
stepLines = {};
grid(demoAxes,'on');
xlim(demoAxes,[0 sceneData.TimeValues(end)]);
xlabel(demoAxes,'time (s)');
colorPI = [0.1 0.6 0.2];
colorClegg = [0.8 0.2 0.1];
if 4==stage
	ylabel(demoAxes,'integral (unit x s)');
	plot(demoAxes, sceneData.TimeValues, sceneData.IntegralPI, '-', 'Color', colorPI, 'LineWidth', 2, 'DisplayName', 'Integral, PI');
	plot(demoAxes, sceneData.TimeValues, sceneData.IntegralClegg, '-', 'Color', colorClegg, 'LineWidth', 2, 'DisplayName', 'Integral, Clegg PI');
else
	ylim(demoAxes,[0 1.6]);
	ylabel(demoAxes,'output');
	plot(demoAxes, sceneData.TimeValues, sceneData.ReferenceInput, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 2, 'DisplayName', 'The step to follow');
	if stage >= 2
		plot(demoAxes, sceneData.TimeValues, sceneData.OutputPI, '-', 'Color', colorPI, 'LineWidth', 2, 'DisplayName', 'PI');
	end
	if stage >= 3
		plot(demoAxes, sceneData.TimeValues, sceneData.OutputClegg, '-', 'Color', colorClegg, 'LineWidth', 2, 'DisplayName', 'Clegg PI');
	end
	if stage >= 5
		text(demoAxes, 0.98, 0.05, sceneData.ResultLines, 'Units', 'normalized', 'FontName', 'FixedWidth', ...
			'HorizontalAlignment', 'right', 'VerticalAlignment', 'bottom', 'BackgroundColor', 'w', 'EdgeColor', 'k');
	end
end
legend(demoAxes); % fcn_AnalysisOfPID_demoPanels places it under the plot, centered
end % Ends fcn_INTERNAL_drawScene
