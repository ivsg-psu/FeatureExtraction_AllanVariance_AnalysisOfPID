% script_test_AnalysisOfPID_models.m
% Tests the two Simulink models that the main scripts use:
%     mdl_FOPDTwithPIcontrolNoiseInput.slx
%     mdl_FOPDTwithPIcontrolNoiseInput_v4.slx
% by comparing them with the same control loop written in plain MATLAB, with
% known steady values, and by checking that no controller state is carried
% from one simulation to the next.
%
% Takes about half a minute. Closes all figures at the start.
%
% DEPENDENCIES: Simulink
%
% This script was written on 2026_12_24 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% REVISION HISTORY:
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_AnalysisOfPID_models
%   % * First write of the script

%% Set up the workspace
close all

%% TEST case 20001: each model equals the control loop in plain MATLAB
% Controllers by window length: 0 is P, 64 is windowed PI, 1e30 is PI, and
% -1 is Clegg (only v4 has it: its integral restarts when the error changes sign)
fprintf(1,'Comparing the models with plain MATLAB (about 20 s)...\n');
fcn_INTERNAL_compareWithLoop('mdl_FOPDTwithPIcontrolNoiseInput',   [0 64 1e30],    1e-9);
fcn_INTERNAL_compareWithLoop('mdl_FOPDTwithPIcontrolNoiseInput_v4',[0 64 1e30 -1], 1e-9);
fprintf(1,'Case 20001 passed: models equal the plain MATLAB loop\n');

%% TEST case 20002: steady values after a step, without noise
% P control leaves an error of 1/(1+Kp*A); PI control removes the error
settings = fcn_INTERNAL_defaultSettings(2^12);
settings.noise = zeros(settings.number_of_time_steps,1);
[~,error_P]  = fcn_INTERNAL_simulateModel('mdl_FOPDTwithPIcontrolNoiseInput',settings,0);
[~,error_PI] = fcn_INTERNAL_simulateModel('mdl_FOPDTwithPIcontrolNoiseInput',settings,1e30);
assert(abs(error_P(end)-1/(1+settings.Kp*settings.A))<1e-6,'P control: wrong steady error');
assert(abs(error_PI(end))<1e-6,'PI control: the steady error is not zero');
fprintf(1,'Case 20002 passed: steady errors of P and PI\n');

%% TEST case 20003: nothing is carried over between simulations
% The same controller first and last, with other window lengths between
settings = fcn_INTERNAL_defaultSettings(2^10);
model_name = 'mdl_FOPDTwithPIcontrolNoiseInput_v4';
output_first = fcn_INTERNAL_simulateModel(model_name,settings,64);
[~] = fcn_INTERNAL_simulateModel(model_name,settings,1e30);
[~] = fcn_INTERNAL_simulateModel(model_name,settings,-1);
output_last  = fcn_INTERNAL_simulateModel(model_name,settings,64);
assert(isequal(output_first,output_last),'State was carried over between simulations');
fprintf(1,'Case 20003 passed: repeated simulations are identical\n');

clear settings error_P error_PI model_name output_first output_last
fprintf(1,'script_test_AnalysisOfPID_models: ALL CASES PASSED\n');

%% Functions follow
function settings = fcn_INTERNAL_defaultSettings(number_of_time_steps)
% Plant, controller and signals as in the main scripts, with a fixed noise
settings.number_of_time_steps = number_of_time_steps;
settings.sampling_interval    = 1/50; % [second]
settings.A   = 1;
settings.tau = 3;
settings.td  = 0.65;
settings.Kp  = 0.9*settings.tau/(settings.A*settings.td);
settings.Ki  = 0.3*settings.Kp/settings.td;
h = settings.sampling_interval; tau = settings.tau; td = settings.td;
settings.num_plant = settings.A*h*[h-td, 2*h, h+td];
settings.den_plant = [(h^2 + h*(2*tau + td) + 2*tau*td), ...
                      2*(h^2 - 2*tau*td), ...
                      (h^2 - h*(2*tau + td) + 2*tau*td)];
settings.reference = ones(number_of_time_steps,1);
random_stream      = RandStream('mt19937ar','Seed',1); % leaves rng alone
settings.noise     = 0.1*randn(random_stream,number_of_time_steps,1);
end % Ends fcn_INTERNAL_defaultSettings

function fcn_INTERNAL_compareWithLoop(model_name,list_of_window_lengths,tolerance)
% Compares the output and both errors of the model with the plain loop
settings = fcn_INTERNAL_defaultSettings(2^10);
for window_length = list_of_window_lengths
    [output,true_error,tracking_error] = ...
        fcn_INTERNAL_simulateModel(model_name,settings,window_length);
    [output_loop,true_error_loop,tracking_error_loop] = ...
        fcn_INTERNAL_simulateLoop(settings,window_length);
    difference = max(abs([output-output_loop; true_error-true_error_loop; ...
                          tracking_error-tracking_error_loop]));
    assert(numel(output)==settings.number_of_time_steps,'Wrong number of samples');
    assert(difference<tolerance,'%s, window %g: differs from the loop by %g',...
        model_name,window_length,difference);
end
end % Ends fcn_INTERNAL_compareWithLoop

function [output,true_error,tracking_error] = ...
         fcn_INTERNAL_simulateModel(model_name,settings,window_length)
% Runs the model with its variables in this function, not the base workspace
number_of_time_steps = settings.number_of_time_steps;
sampling_interval = settings.sampling_interval; %#ok<*NASGU>
time_vector  = sampling_interval*(0:number_of_time_steps-1)';
num_plant    = settings.num_plant;
den_plant    = settings.den_plant;
initial_condition = [0 0];
Kp = settings.Kp;
Ki = settings.Ki*(0~=window_length); % P control has no integral part
flag_input  = 4; % The reference comes from input_prbs
final_step  = 1;
time_period = 30;
simulation_duration = time_vector(end);
input_prbs        = timeseries(settings.reference,time_vector);
input_random_walk = timeseries(0*time_vector,time_vector);
input_disturbance = timeseries(0*time_vector,time_vector);
measurement_noise = timeseries(settings.noise,time_vector);

% Simulink's own files go to a temporary folder, not into the repo
old_path          = path; % before fileGenControl, which also changes the path
old_configuration = Simulink.fileGenControl('getConfig');
cleanup_object    = onCleanup(@() fcn_INTERNAL_cleanUp(old_configuration,old_path));
temporary_folder  = fullfile(tempdir,'AnalysisOfPID_simulinkCache');
Simulink.fileGenControl('set','CacheFolder',temporary_folder,...
    'CodeGenFolder',temporary_folder,'createDir',true);

sim(model_name,simulation_duration,simset('SrcWorkspace','current'));
output         = FOPDT_PIoutput;
true_error     = FOPDT_PIerror;
tracking_error = FOPDT_PITerror;
end % Ends fcn_INTERNAL_simulateModel

function fcn_INTERNAL_cleanUp(old_configuration,old_path)
% Puts Simulink's folders and the path back
Simulink.fileGenControl('setConfig','config',old_configuration);
path(old_path); % last, since the line above also changes the path
end % Ends fcn_INTERNAL_cleanUp

function [output,true_error,tracking_error] = fcn_INTERNAL_simulateLoop(settings,window_length)
% The control loop in plain MATLAB, one sample at a time. The controller sees
% the measured output (plant output plus noise) of the sample before.
N  = settings.number_of_time_steps;
dt = settings.sampling_interval;
b  = settings.num_plant/settings.den_plant(1);
a  = settings.den_plant/settings.den_plant(1);
Ki = settings.Ki*(0~=window_length);
output = zeros(N,1); tracking_error = zeros(N,1); control = zeros(N,1);
integral = 0; last_measurement = 0;
for k = 1:N
    tracking_error(k) = settings.reference(k)-last_measurement;
    if 0<window_length && window_length<1e30 % the last window_length errors
        integral = dt*sum(tracking_error(max(1,k-window_length):k-1));
    elseif k>1
        integral = integral + dt*tracking_error(k-1);
        flag_sign_changed = (tracking_error(k-1)<0) ~= (tracking_error(k)<0);
        if -1==window_length && flag_sign_changed
            integral = 0;
        end
    end
    control(k) = settings.Kp*tracking_error(k) + Ki*integral;
    output(k)  = b(1)*control(k);
    if k>1, output(k) = output(k) + b(2)*control(k-1) - a(2)*output(k-1); end
    if k>2, output(k) = output(k) + b(3)*control(k-2) - a(3)*output(k-2); end
    last_measurement = output(k)+settings.noise(k);
end
true_error = settings.reference-output;
end % Ends fcn_INTERNAL_simulateLoop
