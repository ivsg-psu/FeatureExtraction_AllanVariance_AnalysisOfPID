% script_test_fcn_AnalysisOfPID_simulateLoop.m
% tests fcn_AnalysisOfPID_simulateLoop.m
%
% The comparison with the Simulink models is in
% script_test_AnalysisOfPID_models.m, since it needs Simulink.
%
% IVSG template: test script v1.2 (2026-12-12)

% REVISION HISTORY:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_fcn_AnalysisOfPID_simulateLoop
%   % * First write of the script

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


%% Set up the workspace
close all

%% Code demos start here
% Figures start with 1
%
% Each DEMO case is written to be copied: the call is on its own line,
% exactly as a person would type it, with a comment explaining each input.

close all;
fprintf(1,'Figure: 1XXXXXX: DEMO cases\n');

%% DEMO case: PI control follows a step
figNum = 10001;
titleString = sprintf('DEMO case: PI control follows a step');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The value to follow, one row per sample (50 samples a second), and the
% noise on the measurement, here none
referenceInput   = ones(3000,1);
measurementNoise = zeros(3000,1);

% The call, exactly as you would type it:
%   referenceInput   - the value the plant should follow, defined above
%   measurementNoise - the noise on the measurement, defined above
%   Inf              - the integral covers all errors so far: PI control
%   FigNum           - the figure to plot into (omit it for no plot)
[plantOutput, trueError] = fcn_AnalysisOfPID_simulateLoop(referenceInput, measurementNoise, Inf, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
assert(isequal(size(plantOutput),[3000 1]));
assert(isequal(trueError,referenceInput-plantOutput));
assert(abs(trueError(end))<1e-6); % PI control removes the error
assert(~isempty(findobj(figHandle,'Type','axes')));

%% DEMO case: Windowed PI control of another plant, with noise
figNum = 10002;
titleString = sprintf('DEMO case: Windowed PI control of another plant, with noise');
fprintf(1,'Figure %.0f: %s\n',figNum, titleString);
figHandle = figure(figNum); clf(figHandle);

% The value to follow, and noise that is the same in every run
referenceInput   = ones(3000,1);
noiseStream      = RandStream('mt19937ar','Seed',1);
measurementNoise = 0.1*randn(noiseStream,3000,1);

% The call, exactly as you would type it:
%   referenceInput   - the value the plant should follow, defined above
%   measurementNoise - the noise on the measurement, defined above
%   256              - the integral covers the last 256 errors
%   TimeConstant     - the time constant of the plant, in seconds
%   DeadTime         - the delay of the plant, in seconds
%   FigNum           - the figure to plot into (omit it for no plot)
[plantOutput, trueError, trackingError] = fcn_AnalysisOfPID_simulateLoop(referenceInput, measurementNoise, 256, ...
    TimeConstant=2, DeadTime=0.32, FigNum=figNum);

sgtitle(figHandle, titleString, 'Interpreter','none');

% For automatic testing only: check the results
assert(isequal(trueError,referenceInput-plantOutput));
% The controller sees the noisy measurement of the sample before
assert(max(abs(trackingError(2:end)-(referenceInput(2:end)-plantOutput(1:end-1)-measurementNoise(1:end-1))))<1e-12);
assert(~isempty(findobj(figHandle,'Type','axes')));


%% Check assertions for basic operations and function testing
% Figures start with 2

close all;
fprintf(1,'Figure: 2XXXXXX: TEST cases\n');

%% TEST case: Steady errors after a step have known values
figNum = 20001;
fprintf(1,'Figure %.0f: TEST case: Steady errors after a step have known values\n',figNum);

% With the errors all equal at the end, the integral of a window of m
% samples is m*h times the error, so the error is 1/(1 + A*(Kp + Ki*m*h))
A = 1; tau = 3; td = 0.65; h = 0.02;
Kp = 0.9*tau/(A*td); Ki = 0.3*Kp/td;
for windowLength = [0 16 64]
    [~, trueError] = fcn_AnalysisOfPID_simulateLoop(ones(5000,1), zeros(5000,1), windowLength);
    expectedError = 1/(1+A*(Kp+Ki*windowLength*h));
    assert(abs(trueError(end)-expectedError)<1e-6,'window %g: error %g, expected %g',windowLength,trueError(end),expectedError);
end

%% TEST case: The integral covers the errors it should
figNum = 20002;
fprintf(1,'Figure %.0f: TEST case: The integral covers the errors it should\n',figNum);

noiseStream = RandStream('mt19937ar','Seed',2);
noise = 0.1*randn(noiseStream,400,1);
reference = [ones(200,1); zeros(200,1)];
k = 300; % any sample
[~, ~, e, integral] = fcn_AnalysisOfPID_simulateLoop(reference, noise, 50);
assert(abs(integral(k)-h*sum(e(k-50:k-1)))<1e-12); % the last 50 errors
[~, ~, e, integral] = fcn_AnalysisOfPID_simulateLoop(reference, noise, Inf);
assert(abs(integral(k)-h*sum(e(1:k-1)))<1e-12);    % all errors before
[~, ~, e, integral] = fcn_AnalysisOfPID_simulateLoop(reference, noise, -1);
signChange = find((e(1:end-1)<0) ~= (e(2:end)<0))+1;
assert(~isempty(signChange) && all(integral(signChange)==0)); % Clegg: starts again

%% TEST case: A window longer than the data is PI control
figNum = 20003;
fprintf(1,'Figure %.0f: TEST case: A window longer than the data is PI control\n',figNum);
assert(isequal(fcn_AnalysisOfPID_simulateLoop(reference, noise, 400), ...
               fcn_AnalysisOfPID_simulateLoop(reference, noise, Inf)));

%% TEST case: One sample is enough
figNum = 20004;
fprintf(1,'Figure %.0f: TEST case: One sample is enough\n',figNum);
[plantOutput, trueError, trackingError, integralValues] = fcn_AnalysisOfPID_simulateLoop(1, 0, 10);
assert(isscalar(plantOutput) && isequal(trueError,1-plantOutput) && 1==trackingError && 0==integralValues);

%% TEST case: Wrong inputs are errors, each with its own ID
figNum = 20005;
fprintf(1,'Figure %.0f: TEST case: Wrong inputs are errors, each with its own ID\n',figNum);
badCases = {
    {[1 1], [0 0], 0},                          'AnalysisOfPID:simulateLoop:badSignal'; % rows, not columns
    {[1; NaN], [0; 0], 0},                      'AnalysisOfPID:simulateLoop:badSignal'; % a NaN
    {[1; 1], 0, 0},                             'AnalysisOfPID:simulateLoop:badSignal'; % different sizes
    {[1; 1], [0; 0], 2.5},                      'AnalysisOfPID:simulateLoop:badWindow'; % not a whole number
    {[1; 1], [0; 0], -2},                       'AnalysisOfPID:simulateLoop:badWindow'; % no such controller
    {[1; 1], [0; 0], 0, 'DeadTime', 0},         'AnalysisOfPID:simulateLoop:badOption'; % not positive
    {[1; 1], [0; 0], 0, 'TimeConstant', [1 2]}, 'AnalysisOfPID:simulateLoop:badOption'};% not one value
for ith_case = 1:size(badCases,1)
    flag_errored = false;
    try
        fcn_AnalysisOfPID_simulateLoop(badCases{ith_case,1}{:});
    catch ME
        flag_errored = true;
        assert(strcmp(ME.identifier, badCases{ith_case,2}), 'case %.0f: error ID %s', ith_case, ME.identifier);
    end
    assert(flag_errored, 'case %.0f did not error', ith_case);
end


%% Fast Mode Tests
% Figures start with 8

close all;
fprintf(1,'Figure: 8XXXXXX: FAST mode cases\n');

%% Basic example - NO FIGURE, and the same result in fast mode
figNum = 80001;
fprintf(1,'Figure: %.0f: FAST mode, empty figNum and figNum=-1\n',figNum);
resultNormal = fcn_AnalysisOfPID_simulateLoop(reference, noise, 50, FigNum=[]);
resultFast   = fcn_AnalysisOfPID_simulateLoop(reference, noise, 50, FigNum=-1);
assert(isequal(resultNormal,resultFast));
assert(isempty(findall(groot,'Type','figure')));

%% Compare speeds of normal mode, checks off by environment variable, and fast mode
figNum = 80003;
fprintf(1,'Figure: %.0f: FAST mode comparisons\n',figNum);
Niterations = 200;
fprintf(1,'Timing %.0f calls in each of three modes (about 1 s)...\n', Niterations);
tic;
for ith_test = 1:Niterations
    fcn_AnalysisOfPID_simulateLoop(reference, noise, 50, FigNum=[]);
end
slow_method = toc;
tic;
for ith_test = 1:Niterations
    fcn_AnalysisOfPID_simulateLoop(reference, noise, 50, FigNum=-1);
end
fast_method = toc;

% Checks turned off by environment variable; the user's settings are put
% back afterward, even if a call errors
old_check_inputs = getenv("MATLABFLAG_ANALYSISOFPID_FLAG_CHECK_INPUTS");
old_do_debug     = getenv("MATLABFLAG_ANALYSISOFPID_FLAG_DO_DEBUG");
setenv("MATLABFLAG_ANALYSISOFPID_FLAG_CHECK_INPUTS","0");
setenv("MATLABFLAG_ANALYSISOFPID_FLAG_DO_DEBUG","0");
try
    tic;
    for ith_test = 1:Niterations
        fcn_AnalysisOfPID_simulateLoop(reference, noise, 50, FigNum=[]);
    end
    env_method = toc;
catch ME
    setenv("MATLABFLAG_ANALYSISOFPID_FLAG_CHECK_INPUTS",old_check_inputs);
    setenv("MATLABFLAG_ANALYSISOFPID_FLAG_DO_DEBUG",old_do_debug);
    rethrow(ME);
end
setenv("MATLABFLAG_ANALYSISOFPID_FLAG_CHECK_INPUTS",old_check_inputs);
setenv("MATLABFLAG_ANALYSISOFPID_FLAG_DO_DEBUG",old_do_debug);
fprintf(1,'Average time per call (ms): normal %.3f, checks off by environment variable %.3f, fast mode %.3f\n', ...
    [slow_method env_method fast_method]*1000/Niterations);


%% BUG cases
% All bug case figures start with the number 9

%% BUG
% (none yet)

%% Fail conditions
if 1==0

    %% Fails because the noise is not of the same size as the reference
    fcn_AnalysisOfPID_simulateLoop(ones(10,1), 0, 0);

    %% Fails because the window is not a whole number of samples
    fcn_AnalysisOfPID_simulateLoop(ones(10,1), zeros(10,1), 2.5);

end

fprintf(1,'script_test_fcn_AnalysisOfPID_simulateLoop: ALL CASES PASSED\n');
