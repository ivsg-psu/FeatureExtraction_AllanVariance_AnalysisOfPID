function [plantOutput, trueError, trackingError, integralValues] = fcn_AnalysisOfPID_simulateLoop(referenceInput, measurementNoise, windowLength, options)
% fcn_AnalysisOfPID_simulateLoop
% Simulates a first order plus dead time (FOPDT) plant under P, PI, windowed
% PI or Clegg PI control, one sample at a time, in plain MATLAB. It gives
% the same results as the Simulink models of this repo, without Simulink.
%
% FORMAT:
%
%       [plantOutput, trueError, trackingError, integralValues] = ...
%           fcn_AnalysisOfPID_simulateLoop(referenceInput, measurementNoise, windowLength, ...
%           (PlantGain=plantGain), (TimeConstant=timeConstant), (DeadTime=deadTime), ...
%           (SampleTime=sampleTime), (FigNum=figNum))
%
%      Optional inputs are given as Name=Value pairs after the required
%      inputs, in any order. Any option not given takes its default.
%
% INPUTS:
%
%      referenceInput: an N x 1 vector, the value the plant should follow
%
%      measurementNoise: an N x 1 vector, added to the plant output where it
%      is measured. The controller sees each measurement one sample late.
%
%      windowLength: which controller is used, a scalar
%
%          0         P control: no integral
%          m >= 1    windowed PI: the integral covers the last m errors
%          Inf       PI: the integral covers all errors so far
%          -1        Clegg PI: the integral starts again from zero when the
%                    tracking error changes sign
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      PlantGain: the gain A of the plant. Default is 1.
%
%      TimeConstant: the time constant tau of the plant, in seconds.
%      Default is 3.
%
%      DeadTime: the delay td of the plant, in seconds. Default is 0.65.
%
%      SampleTime: the time between samples, in seconds. Default is 0.02.
%
%      FigNum: a figure number to plot results. If set to -1, skips any
%      input checking or debugging, no figures will be generated, and sets
%      up code to maximize speed.
%
% OUTPUTS:
%
%      plantOutput: an N x 1 vector, the output of the plant, without noise
%
%      trueError: an N x 1 vector, the reference minus the plant output
%
%      trackingError: an N x 1 vector, the error the controller sees: the
%      reference minus the noisy measurement of the sample before
%
%      integralValues: an N x 1 vector, the integral of the tracking error
%      that the controller used at each sample (before the gain Ki)
%
%      The gains follow the plant, as in the study's scripts:
%      Kp = 0.9*tau/(A*td), and Ki = 0.3*Kp/td.
%
% DEPENDENCIES:
%
%      (none outside base MATLAB)
%
% EXAMPLES:
%
%       See the script:
%       script_test_fcn_AnalysisOfPID_simulateLoop for a full
%       test suite.
%
% This function was written on 2026_12_25 by S. Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% IVSG template: function v1.2 (2026-12-16)

% REVISION HISTORY:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_AnalysisOfPID_simulateLoop
%   % * Wrote the code, for the demos and as the check of the Simulink
%   %   % models. The loop was first a local function of the test script
%   %   % script_test_AnalysisOfPID_models.

% TO-DO:
%
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu
% - (fill in items here)


% Declare the inputs. This block only names the inputs and sets the
% option defaults. The real input checks are in the gated section below,
% which can be skipped with FigNum=-1 or with the
% MATLABFLAG_ANALYSISOFPID_FLAG_CHECK_INPUTS environment variable.
arguments
    referenceInput
    measurementNoise
    windowLength
    options.PlantGain = 1       % the gain A of the plant
    options.TimeConstant = 3    % the time constant tau, in seconds
    options.DeadTime = 0.65     % the delay td, in seconds
    options.SampleTime = 0.02   % the time between samples, in seconds
    options.FigNum = []         % Figure to plot into; [] for no plot, -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to plot the results for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_ANALYSISOFPID_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_ANALYSISOFPID_FLAG_CHECK_INPUTS");
    MATLABFLAG_ANALYSISOFPID_FLAG_DO_DEBUG = getenv("MATLABFLAG_ANALYSISOFPID_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_ANALYSISOFPID_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_ANALYSISOFPID_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_ANALYSISOFPID_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_ANALYSISOFPID_FLAG_CHECK_INPUTS);
    end
end

% flag_do_debug = 1;

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____                   _
%  |_   _|                 | |
%    | |  _ __  _ __  _   _| |_ ___
%    | | | '_ \| '_ \| | | | __/ __|
%   _| |_| | | | |_) | |_| | |_\__ \
%  |_____|_| |_| .__/ \__,_|\__|___/
%              | |
%              |_|
% See: http://patorjk.com/software/taag/#p=display&f=Big&t=Inputs
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if 0==flag_max_speed
    if flag_check_inputs
        % The two signals: columns of finite numbers, of the same length
        if ~isnumeric(referenceInput) || ~iscolumn(referenceInput) || any(~isfinite(referenceInput))
            error('AnalysisOfPID:simulateLoop:badSignal', ...
                'referenceInput must be an N x 1 vector of finite numbers.');
        end
        if ~isnumeric(measurementNoise) || ~isequal(size(measurementNoise),size(referenceInput)) || any(~isfinite(measurementNoise))
            error('AnalysisOfPID:simulateLoop:badSignal', ...
                'measurementNoise must be a vector of finite numbers, of the same size as referenceInput.');
        end

        % The controller: -1, 0, Inf, or a whole number of samples
        if ~isnumeric(windowLength) || ~isscalar(windowLength) || isnan(windowLength) || windowLength<-1 || ...
                (isfinite(windowLength) && windowLength~=round(windowLength))
            error('AnalysisOfPID:simulateLoop:badWindow', ...
                'windowLength must be 0 (P), a whole number of samples (windowed PI), Inf (PI) or -1 (Clegg PI).');
        end

        % The plant and the sample time: positive numbers
        for optionName = {'PlantGain','TimeConstant','DeadTime','SampleTime'}
            optionValue = options.(optionName{1});
            if ~isnumeric(optionValue) || ~isscalar(optionValue) || ~isfinite(optionValue) || optionValue<=0
                error('AnalysisOfPID:simulateLoop:badOption', ...
                    'The %s option must be a positive number.', optionName{1});
            end
        end
    end
end

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed)
    temp = options.FigNum;
    if ~isempty(temp) % Did the user NOT give an empty figure number?
        figNum = temp;
        flag_do_plots = 1;
    end
end

%% Main code
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _
%  |  \/  |     (_)
%  | \  / | __ _ _ _ __
%  | |\/| |/ _` | | '_ \
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

% The plant as a discrete transfer function (Tustin transform), written so
% that the first denominator value is 1
A   = options.PlantGain;
tau = options.TimeConstant;
td  = options.DeadTime;
h   = options.SampleTime;
numerator   = A*h*[h-td, 2*h, h+td];
denominator = [(h^2 + h*(2*tau + td) + 2*tau*td), ...
               2*(h^2 - 2*tau*td), ...
               (h^2 - h*(2*tau + td) + 2*tau*td)];
numerator   = numerator/denominator(1);
denominator = denominator/denominator(1);

% The gains
Kp = 0.9*tau/(A*td);
if 0==windowLength
    Ki = 0; % P control
else
    Ki = 0.3*Kp/td;
end

% The loop, one sample at a time. Each value depends on the ones before it,
% so this cannot be written without a loop.
numberOfSamples = numel(referenceInput);
plantOutput     = zeros(numberOfSamples,1);
trackingError   = zeros(numberOfSamples,1);
integralValues  = zeros(numberOfSamples,1);
controlInput    = zeros(numberOfSamples,1);
lastMeasurement = 0;
for k = 1:numberOfSamples
    trackingError(k) = referenceInput(k) - lastMeasurement;

    % The integral of the errors before this sample
    if k>1
        integralValues(k) = integralValues(k-1) + h*trackingError(k-1);
        if windowLength>=1 && k-1>windowLength
            % Take off the error that has just left the window
            integralValues(k) = integralValues(k) - h*trackingError(k-1-windowLength);
        elseif -1==windowLength && (trackingError(k-1)<0) ~= (trackingError(k)<0)
            integralValues(k) = 0;
        end
    end

    % The controller, then the plant
    controlInput(k) = Kp*trackingError(k) + Ki*integralValues(k);
    plantOutput(k)  = numerator(1)*controlInput(k);
    if k>1
        plantOutput(k) = plantOutput(k) + numerator(2)*controlInput(k-1) - denominator(2)*plantOutput(k-1);
    end
    if k>2
        plantOutput(k) = plantOutput(k) + numerator(3)*controlInput(k-2) - denominator(3)*plantOutput(k-2);
    end
    lastMeasurement = plantOutput(k) + measurementNoise(k);
end
trueError = referenceInput - plantOutput;

%% Plot the results (for debugging)?
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   _____       _
%  |  __ \     | |
%  | |  | | ___| |__  _   _  __ _
%  | |  | |/ _ \ '_ \| | | |/ _` |
%  | |__| |  __/ |_) | |_| | (_| |
%  |_____/ \___|_.__/ \__,_|\__, |
%                            __/ |
%                           |___/
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
if flag_do_plots

    % Every plotting call below is given the figure or axes handle, so
    % nothing can land in another figure
    timeValues = h*(0:numberOfSamples-1)';
    figHandle = figure(figNum);
    clf(figHandle);

    axesHandle = subplot(2,1,1,'Parent',figHandle);
    hold(axesHandle,'on');
    grid(axesHandle,'on');
    plot(axesHandle,timeValues,referenceInput,'-','Color',[0.7 0.7 0.7],'LineWidth',3,'DisplayName','Reference');
    plot(axesHandle,timeValues,plantOutput,'b-','LineWidth',1.5,'DisplayName','Plant output');
    ylabel(axesHandle,'output (unit)');
    legend(axesHandle,'Location','best');

    axesHandle = subplot(2,1,2,'Parent',figHandle);
    hold(axesHandle,'on');
    grid(axesHandle,'on');
    plot(axesHandle,timeValues,trueError,'r-','LineWidth',1.5,'DisplayName','True error');
    xlabel(axesHandle,'time (s)');
    ylabel(axesHandle,'error (unit)');
    legend(axesHandle,'Location','best');

end

if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function
