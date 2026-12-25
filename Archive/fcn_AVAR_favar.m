function allan_variance = fcn_AVAR_favar(data,list_of_correlation_intervals,...
                          varargin)
%% fcn_AVAR_favar
%   This function computes allan variance of regularly sampled data 'data'
%   for all the correlation intervals in 'list_of_correlation_intervals'.
%   It uses a recursive algorithm, inspired from FFT, over simple averages 
%   along correlation intervals.
%
% FORMAT:
%   allan_variance = fcn_AVAR_favar(data,list_of_correlation_intervals)
%
% INPUTS:
%   data: A Nx1 vector of data points. N should be of form 2^p+1 (p >= 2).
%   list_of_correlation_intervals: A Mx1 vector containing list of 
%   correlation intervals. Each interval must be of the form 2^p (p >= 0),
%   and each must be twice the one before it. The list may start at any 2^p.
%   varargin: figure number for debugging.
%
% OUTPUTS:
%   allan_variance: A Mx1 vector containing allan variance corresponding to 
%   the correlation intervals.
%
% EXAMPLES:
%   See the script:
%       script_test_fcn_AVAR_favar.m
%
% Author:  Satya Prasad (spmaddipatla@gmail.com)
% Updated: 2026/01/19

% REVISION HISTORY:
%
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In fcn_AVAR_favar
%   % * Fixed wrong values when the interval list starts above 2
%   % * Fixed the expected error text, so bad data gives a clear message

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the fig_num variable input
% argument (varargin) is given a number of -1, which is not a valid figure
% number.
MIN_NARGIN = 2; % The smallest Number of argument inputs to the function
MAX_NARGIN = 3; % The largest Number of argument inputs to the function
flag_max_speed = 0; % The default. This runs code with all error checking
flag_do_debug  = 0; % The default. This runs code with no plotting
if (nargin==MAX_NARGIN && isequal(varargin{end},-1))
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_LAPS_FLAG_DO_DEBUG = getenv("MATLABFLAG_AVAR_FLAG_DO_DEBUG");
    MATLABFLAG_LAPS_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_AVAR_FLAG_CHECK_INPUTS");
    if ~isempty(MATLABFLAG_LAPS_FLAG_DO_DEBUG) && ~isempty(MATLABFLAG_LAPS_FLAG_CHECK_INPUTS)
        flag_do_debug = str2double(MATLABFLAG_LAPS_FLAG_DO_DEBUG);
        flag_check_inputs = str2double(MATLABFLAG_LAPS_FLAG_CHECK_INPUTS);
    end % NOTE: END IF statment '~isempty(MATLABFLAG_LAPS_FLAG_DO_DEBUG) && ~isempty(MATLABFLAG_LAPS_FLAG_CHECK_INPUTS)'
end % NOTE: END IF statment '(nargin==MAX_NARGIN && isequal(varargin{end},-1))'

if 1==flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1, 'STARTING function: %s, in file: %s\n', st(1).name, st(1).file);
end % NOTE: END IF statment 'flag_do_debug'

%% Check input arguments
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
if (0==flag_max_speed && 1==flag_check_inputs)
    % Are there the right number of inputs?
    narginchk(MIN_NARGIN,MAX_NARGIN);
    
    try
        fcn_AVAR_checkInputsToFunctions(data,'favar dataT');
    catch ME
        assert(strcmp(ME.message,...
            'The data input must be a N x 1 vector of real numbers, where N >= 3'));
        fprintf(1, '%s\n\n', ME.message)
        return;
    end
    try
        fcn_AVAR_checkInputsToFunctions(list_of_correlation_intervals,'favar interval');
    catch ME
        assert(strcmp(ME.message,...
            'The list_of_correlation_intervals input must be a M x 1 vector of increasing numbers of form 2^p (p >= 0)'));
        fprintf(1, '%s\n\n', ME.message)
        return;
    end
end % NOTE: END IF statement '(0==flag_max_speed && 1==flag_check_inputs)'

% Does user want to show the plots?
flag_do_plots = 0; % Default is to NOT show plots
if (0==flag_max_speed && nargin==MAX_NARGIN)
    temp = varargin{end};
    if ~isempty(temp) % Did the user NOT give an empty figure number?
        fig_num = temp;
        flag_do_plots = 1;
    end % NOTE: END IF statement '~isempty(temp)'
end % NOTE: END IF statement '(0==flag_max_speed && nargin==MAX_NARGIN)'

p = floor(log2(numel(data)-1));
if 2^p+1 ~= numel(data)
    data = data(1:2^p+1);
    list_of_correlation_intervals = 2.^(0:p-2)';
    warning('Data is trimmed to the nearest power of 2 before estimating AVAR using FAVAR.')
end
%% Calculate Allan Variance using FAVAR
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   __  __       _       
%  |  \/  |     (_)      
%  | \  / | __ _ _ _ __  
%  | |\/| |/ _` | | '_ \ 
%  | |  | | (_| | | | | |
%  |_|  |_|\__,_|_|_| |_|
% 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% number of data points in the INPUT data
number_of_datapoints = numel(data);
% number of correlation intervals
number_of_correlation_intervals = numel(list_of_correlation_intervals);

vector_of_means = data(1:number_of_datapoints-1); % intialize vector of means with the data
length_of_vector_of_means = numel(vector_of_means); % length of vector_of_means
interval_of_means = 1; % number of data points averaged in each element of vector_of_means

% initialize variable to store allan variance
allan_variance = nan(number_of_correlation_intervals, 1);
for i = 1:number_of_correlation_intervals  % loop over the list of correlation_intervals
    correlation_interval = list_of_correlation_intervals(i); % correlation_interval
    
    % Recurring step: double the averaging length until it reaches the
    % requested interval. Each pass averages pairs of the previous means,
    % so no length may be skipped, even when the list starts above 2.
    while interval_of_means<correlation_interval
        vector_of_means = 0.5*(vector_of_means(1:(length_of_vector_of_means-interval_of_means))+...
                               vector_of_means((1+interval_of_means):length_of_vector_of_means));
        length_of_vector_of_means = numel(vector_of_means); % length of vector_of_means
        interval_of_means = 2*interval_of_means;
    end % NOTE: END WHILE loop 'interval_of_means<correlation_interval'
    vector_of_means_front = vector_of_means((1+correlation_interval):length_of_vector_of_means);
    vector_of_means_back  = vector_of_means(1:(length_of_vector_of_means-correlation_interval));
    
    allan_variance_sum = sum((vector_of_means_front-vector_of_means_back).^2);
    
    % write Allan Variance to the output
    allan_variance(i) = 0.5*allan_variance_sum/...
                        (number_of_datapoints-2*correlation_interval);
end % NOTE: END FOR loop 'number_of_correlation_intervals'

%% Any debugging?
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
    figure_title = inputname(1);
    figure_title('_' == figure_title) = ' ';
    figure(fig_num)
    clf
    width = 540; height = 400; right = 100; bottom = 200;
    set(gcf, 'position', [right, bottom, width, height])
    hold on
    grid on
    plot(list_of_correlation_intervals,allan_variance,'b','Linewidth',1.2)
    set(gca,'XScale','log','YScale','log','FontSize',13)
    ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel('Correlation Interval [Number of Samples]','Interpreter','latex','FontSize',18)
    title(figure_title,'Interpreter','latex','FontSize',18)    
end % NOTE: END IF statement 'flag_do_plots'

if flag_do_debug
    fprintf(1, 'ENDING function: %s, in file: %s\n\n', st(1).name, st(1).file);
end % NOTE: END IF statement 'flag_do_debug'

end % NOTE: END function 'fcn_AVAR_favar'