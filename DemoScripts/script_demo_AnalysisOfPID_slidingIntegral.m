%% script_demo_AnalysisOfPID_slidingIntegral
% Demo: what the integral of a windowed PI controller adds up. A window
% slides along the tracking error, and the area inside it is the integral.
%
% DRAFT, not yet seen by Sean Brennan (2026_12_25).
%
% How to run: first run script_demo_AnalysisOfPID from the repo root (it
% puts this repo's folders on the path), then either choose this demo from
% its menu, or type:
%       script_demo_AnalysisOfPID_slidingIntegral
% To open it at the animation, panel 5, set demoStartPanel first:
%       demoStartPanel = 5; script_demo_AnalysisOfPID_slidingIntegral
%
% It shows its work as panels in one figure, played by
% fcn_AnalysisOfPID_demoPanels: the text at the top narrates each panel,
% and the buttons along the bottom go back and forward, pause, and change
% speed. Panel 5 is an animation, with a blue tick on the progress bar at
% each change of the reference. It prints nothing to the Command Window.
% It ends when the reader presses Close (or q, or Escape) or closes the
% figure.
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
secondsPerFrame = 0.15;  % how long each step of the animation shows
frameStepTime = 0.5;     % the window moves this many seconds per step
windowLength = 128;      % errors the integral covers, in samples
endTime = 40;            % seconds simulated
changeTime = 20;         % the reference goes from 1 to 0 at this time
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
goalText = sprintf('%s: what the integral of a windowed PI controller adds up', demoLabel);
if exist('demoStartPanel','var')
	startPanel = demoStartPanel;
	clear demoStartPanel
else
	startPanel = 1;
end

%% The work: every result the panels show, computed first
% The reference: 1, then 0; no noise
timeValues = (0:sampleTime:endTime)';
referenceInput = double(timeValues < changeTime);
noNoise = zeros(size(timeValues));

% Windowed PI control, and PI control to compare with
[plantOutput, ~, trackingError, windowedIntegral] = ...
	fcn_AnalysisOfPID_simulateLoop(referenceInput, noNoise, windowLength, SampleTime=sampleTime);
[~, ~, ~, fullIntegral] = ...
	fcn_AnalysisOfPID_simulateLoop(referenceInput, noNoise, Inf, SampleTime=sampleTime);

% The frames of the animation: the time of the controller in each, and the
% frames where the reference changes
frameTimes = (0:frameStepTime:endTime)';
[~, changeFrame] = min(abs(frameTimes - changeTime));

% What the drawing function needs, in one structure
sceneData.TimeValues = timeValues;
sceneData.ReferenceInput = referenceInput;
sceneData.PlantOutput = plantOutput;
sceneData.TrackingError = trackingError;
sceneData.WindowedIntegral = windowedIntegral;
sceneData.FullIntegral = fullIntegral;
sceneData.WindowTime = windowLength*sampleTime;
sceneData.FrameTimes = frameTimes;
sceneData.OneTime = 4; % the moment panel 4 shows

%% The panels: one per step of the story
drawStage = @(stage) @(demoAxes, stepIndex) fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex);
moveWindow = @(demoAxes, stepIndex, fraction) fcn_INTERNAL_moveWindow(demoAxes, sceneData, stepIndex, fraction);
panels = [ ...
	fcn_INTERNAL_makePanel({'Panel 1 (goal): see which errors a windowed PI controller remembers, and which it forgets'}, ...
	1, secondsPerStep, drawStage(1), [], []); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 2 (setup): the reference is 1, then 0 from t = %.0f s. The controller remembers %.1f s (%.0f samples).', ...
	changeTime, sceneData.WindowTime, windowLength)}, 1, secondsPerStep, drawStage(2), [], []); ...
	fcn_INTERNAL_makePanel({'Panel 3: the tracking error, the reference minus the measured output, is what the controller sees'}, ...
	1, secondsPerStep, drawStage(3), [], []); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 4: at t = %.0f s, the integral is the shaded area: the errors of the last %.1f s', sceneData.OneTime, sceneData.WindowTime)}, ...
	1, secondsPerStep, drawStage(4), [], []); ...
	fcn_INTERNAL_makePanel({'Panel 5: the window slides along with time. The blue tick on the progress bar is the change of the reference.'}, ...
	numel(frameTimes), secondsPerFrame, drawStage(5), changeFrame, moveWindow); ...
	fcn_INTERNAL_makePanel({'Panel 6: the integral over time, for the window and for PI control, which remembers every error'}, ...
	1, secondsPerStep, drawStage(6), [], []); ...
	fcn_INTERNAL_makePanel({sprintf('Panel 7 (summary): just before the change the windowed integral is %.2f, the full one %.2f.', ...
	windowedIntegral(find(timeValues<changeTime,1,'last')), fullIntegral(find(timeValues<changeTime,1,'last'))); ...
	'Notice: the full integral stays up with no error left to add; the window can stay up only while some error remains.'; ...
	['Press the ' char(215) ' button (or q) to end the demo; the arrow keys step back and forward through it.']}, ...
	1, secondsPerStep, drawStage(6), [], [])];

%% Play the panels
fcn_AnalysisOfPID_demoPanels(panels, Goal=goalText, FigureTag='script_demo_AnalysisOfPID_slidingIntegral', StartPanel=startPanel);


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
function panel = fcn_INTERNAL_makePanel(lines, numSteps, secondsPerStep, drawFunction, markSteps, frameFunction)
% One panel, with the fields fcn_AnalysisOfPID_demoPanels reads. markSteps
% lists the steps worth jumping to ([] for none); frameFunction draws the
% moments between steps while playing ([] for none).
panel.Lines = lines;
panel.Nsteps = numSteps;
panel.Seconds = secondsPerStep;
panel.DrawFcn = drawFunction;
panel.Marks = markSteps;
panel.FrameFcn = frameFunction;
end % Ends fcn_INTERNAL_makePanel

%% fcn_INTERNAL_drawScene
function stepLines = fcn_INTERNAL_drawScene(demoAxes, sceneData, stage, stepIndex)
% Draws one panel into cleared axes: stage 1 empty axes, 2 the reference
% and the output, 3 the tracking error, 4 one window on it, 5 the window
% sliding along it (stepIndex is the frame), 6 the two integrals.
stepLines = {};
errorBlue = [0.2 0.4 0.8];
grid(demoAxes,'on');
xlim(demoAxes,[0 sceneData.TimeValues(end)]);
xlabel(demoAxes,'time (s)');
switch stage
	case {1,2}
		ylim(demoAxes,[-0.4 1.4]);
		ylabel(demoAxes,'output');
		if 2==stage
			plot(demoAxes, sceneData.TimeValues, sceneData.ReferenceInput, '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 2, 'DisplayName', 'Reference');
			plot(demoAxes, sceneData.TimeValues, sceneData.PlantOutput, '-', 'Color', [0.8 0.2 0.1], 'LineWidth', 2, 'DisplayName', 'Output, windowed PI');
			legend(demoAxes);
		end
	case {3,4,5}
		ylim(demoAxes,[-1.2 1.2]);
		ylabel(demoAxes,'tracking error');
		plot(demoAxes, sceneData.TimeValues([1 end]), [0 0], '-', 'Color', [0.4 0.4 0.4], 'HandleVisibility', 'off');
		if stage >= 4
			if 4==stage
				timeNow = sceneData.OneTime;
			else
				timeNow = sceneData.FrameTimes(stepIndex);
			end
			[shadeX, shadeY] = fcn_INTERNAL_findShade(sceneData, timeNow);
			patch(demoAxes, shadeX, shadeY, [1 0.8 0.4], 'FaceAlpha', 0.7, 'EdgeColor', 'none', 'Tag', 'windowShade', ...
				'DisplayName', 'The errors in the window');
			plot(demoAxes, timeNow*[1 1], [-1.2 1.2], '-', 'Color', [0.85 0.55 0], 'LineWidth', 2, 'Tag', 'windowNow', 'DisplayName', 'Now');
			stepLines = fcn_INTERNAL_describeWindow(sceneData, timeNow);
		end
		plot(demoAxes, sceneData.TimeValues, sceneData.TrackingError, '-', 'Color', errorBlue, 'LineWidth', 2, 'DisplayName', 'Tracking error');
		if stage <= 4
			legend(demoAxes); % none in the animation: building one is slow
		end
	case 6
		ylabel(demoAxes,'integral (unit x s)');
		plot(demoAxes, sceneData.TimeValues, sceneData.FullIntegral, '-', 'Color', [0.1 0.6 0.2], 'LineWidth', 2, 'DisplayName', 'All errors: PI');
		plot(demoAxes, sceneData.TimeValues, sceneData.WindowedIntegral, '-', 'Color', [0.8 0.2 0.1], 'LineWidth', 2, ...
			'DisplayName', sprintf('The last %.1f s: windowed PI', sceneData.WindowTime));
		legend(demoAxes);
end
end % Ends fcn_INTERNAL_drawScene

%% fcn_INTERNAL_moveWindow
function frameLines = fcn_INTERNAL_moveWindow(demoAxes, sceneData, stepIndex, fraction)
% Moves the window to a moment between frame stepIndex and the next, while
% the animation plays. Only the shade and the "now" line change.
nextIndex = min(stepIndex+1, numel(sceneData.FrameTimes));
timeNow = sceneData.FrameTimes(stepIndex) + fraction*(sceneData.FrameTimes(nextIndex)-sceneData.FrameTimes(stepIndex));
[shadeX, shadeY] = fcn_INTERNAL_findShade(sceneData, timeNow);
set(findobj(demoAxes, 'Tag', 'windowShade'), 'XData', shadeX, 'YData', shadeY);
set(findobj(demoAxes, 'Tag', 'windowNow'), 'XData', timeNow*[1 1]);
frameLines = fcn_INTERNAL_describeWindow(sceneData, timeNow);
end % Ends fcn_INTERNAL_moveWindow

%% fcn_INTERNAL_findShade
function [shadeX, shadeY] = fcn_INTERNAL_findShade(sceneData, timeNow)
% The outline of the area between the error and zero, inside the window
% that ends at timeNow. Always two points at least, so there is an outline.
inWindow = sceneData.TimeValues >= timeNow-sceneData.WindowTime-1e-9 & sceneData.TimeValues <= timeNow+1e-9;
windowTimes = sceneData.TimeValues(inWindow);
shadeX = [windowTimes(1); windowTimes; windowTimes(end)];
shadeY = [0; sceneData.TrackingError(inWindow); 0];
end % Ends fcn_INTERNAL_findShade

%% fcn_INTERNAL_describeWindow
function windowLines = fcn_INTERNAL_describeWindow(sceneData, timeNow)
% The narration for the window at one moment
[~, indexNow] = min(abs(sceneData.TimeValues-timeNow));
windowLines = {sprintf('t = %.1f s: the errors since t = %.1f s add up to an integral of %.2f', ...
	timeNow, max(0,timeNow-sceneData.WindowTime), sceneData.WindowedIntegral(indexNow))};
end % Ends fcn_INTERNAL_describeWindow
