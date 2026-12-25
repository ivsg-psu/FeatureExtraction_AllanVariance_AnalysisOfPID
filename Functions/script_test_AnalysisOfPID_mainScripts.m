% script_test_AnalysisOfPID_mainScripts.m
% Tests that the four main scripts run to their end, and checks their numbers:
%     script_AVAR_analyzePI.m
%     script_AVAR_resetPI.m
%     script_comparePandWindowedPIcontrollers.m
%     script_comparePandWindowedPIcontrollers_v3.m
% Each script is copied to a temporary folder with shorter settings, and the
% copy is run, so the scripts themselves are not changed.
%
% Takes about a minute. Closes all figures at the start and at the end.
%
% DEPENDENCIES: Simulink, Statistics and Machine Learning Toolbox
%
% This script was written on 2026_12_24 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% REVISION HISTORY:
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_AnalysisOfPID_mainScripts
%   % * First write of the script
% 2026_12_25 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_test_AnalysisOfPID_mainScripts
%   % * Added cases 20008 (other noise choices) and 20009 (two short scripts)
%   % * Added case 20010 (script_AnalysisOfPID_averageNoiseDraws)

%% Set up the workspace
close all
fprintf(1,'Running short copies of the main scripts (about 1 minute)...\n');

%% TEST case 20001: script_AVAR_analyzePI, step input without noise
% P control leaves an error of 1/(1+Kp*A); PI control removes the error
results = fcn_INTERNAL_runCopy('script_AVAR_analyzePI',...
    {'flag_input = 2;','flag_input = 5;'; ...
     'list_of_window_lengths   = [0; list_of_correlation_intervals; 1e30];', ...
     'list_of_window_lengths   = [0; 64; 1e30];'},...
    {'plant_output','Kp','A','estimated_avar','FOPDT_PIerror'});
steady_error = 1-results.plant_output(end,:);
assert(abs(steady_error(1)-1/(1+results.Kp*results.A))<1e-6,'P control: wrong steady error');
assert(abs(steady_error(end))<1e-6,'PI control: the steady error is not zero');
fcn_INTERNAL_checkAVAR(results.estimated_avar(1,end),results.FOPDT_PIerror);
fprintf(1,'Case 20001 passed: analyzePI, step input\n');

%% TEST case 20002: script_AVAR_analyzePI, PRBS input
results = fcn_INTERNAL_runCopy('script_AVAR_analyzePI',...
    {'flag_input = 2;','flag_input = 4;'; ...
     'list_of_window_lengths   = [0; list_of_correlation_intervals; 1e30];', ...
     'list_of_window_lengths   = [0; 1e30];'},...
    {'FOPDT_PIinput','number_of_time_steps'});
assert(numel(results.FOPDT_PIinput)==results.number_of_time_steps,'Wrong number of samples');
assert(isequal(unique(results.FOPDT_PIinput),[0; 1]),'The PRBS input did not reach the model');
fprintf(1,'Case 20002 passed: analyzePI, PRBS input\n');

%% TEST case 20003: script_AVAR_resetPI as committed, one iteration
one_iteration = {'number_of_iterations = 100;','number_of_iterations = 1;'};
results = fcn_INTERNAL_runCopy('script_AVAR_resetPI',one_iteration,...
    {'mat_plant_output','estimated_MSE','estimated_AVAR','actual_error'});
assert(~any(isnan(results.mat_plant_output),'all'),'Missing output samples');
assert(isequal(results.estimated_MSE(:,end),results.actual_error.^2),'Wrong squared error');
fcn_INTERNAL_checkAVAR(results.estimated_AVAR(1,end),results.actual_error);
fprintf(1,'Case 20003 passed: resetPI as committed\n');

%% TEST case 20004: script_AVAR_resetPI, every input and noise choice
for flag_input = 0:5
    flag_noise = mod(flag_input,3); % each noise choice is used twice
    results = fcn_INTERNAL_runCopy('script_AVAR_resetPI',...
        [one_iteration; ...
         {'flag_input = 5;',sprintf('flag_input = %d;',flag_input); ...
          'flag_noise = 2;',sprintf('flag_noise = %d;',flag_noise)}],...
        {'mat_reference_input','reference_random_walk','reference_prbs'});
    if 1==flag_input
        assert(isequal(results.mat_reference_input,results.reference_random_walk) && ...
            any(results.reference_random_walk),'The random walk input did not reach the model');
    elseif 4==flag_input
        assert(isequal(results.mat_reference_input,results.reference_prbs) && ...
            any(results.reference_prbs),'The PRBS input did not reach the model');
    else
        assert(any(results.mat_reference_input)==(0~=flag_input),'Wrong reference input');
    end
end
fprintf(1,'Case 20004 passed: resetPI, all inputs and noises\n');

%% TEST case 20005: script_AVAR_resetPI, P, windowed and PI together
% Without noise and with a constant input, every window repeats the first one
results = fcn_INTERNAL_runCopy('script_AVAR_resetPI',...
    [one_iteration; {'flag_noise = 2;','flag_noise = 0;'; '[1e30];','[0, 4096, 1e30];'}],...
    {'mat_plant_output','window_labels'});
windows = reshape(results.mat_plant_output(:,2),4096,[]);
assert(isequal(windows,repmat(windows(:,1),1,size(windows,2))),'The windows differ');
% Up to rounding: the model adds the errors up in another order for PI
difference = max(abs(windows(:,1)-results.mat_plant_output(1:4096,3)));
assert(difference<1e-9,'First window differs from PI by %g',difference);
assert(strcmp(results.window_labels{1},'P') && strcmp(results.window_labels{3},'PI') && ...
    contains(results.window_labels{2},'4,096'),'Wrong window labels');
fprintf(1,'Case 20005 passed: resetPI, three controllers (rounding %.1g)\n',difference);

%% TEST case 20006: script_comparePandWindowedPIcontrollers, shortened
short_run = {'number_of_time_steps = 2^18;','number_of_time_steps = 2^12;'};
results = fcn_INTERNAL_runCopy('script_comparePandWindowedPIcontrollers',short_run,...
    {'plant_output','estimated_AVAR','FOPDT_PIerror'});
assert(all(isfinite(results.plant_output),'all'),'Output is not finite');
fcn_INTERNAL_checkAVAR(results.estimated_AVAR(1,end),results.FOPDT_PIerror);
fprintf(1,'Case 20006 passed: comparePandWindowedPIcontrollers\n');

%% TEST case 20007: script_comparePandWindowedPIcontrollers_v3, shortened
results = fcn_INTERNAL_runCopy('script_comparePandWindowedPIcontrollers_v3',short_run,...
    {'plant_output','plant_error','estimated_Eavar'});
assert(all(isfinite(results.plant_output),'all'),'Output is not finite');
fcn_INTERNAL_checkAVAR(results.estimated_Eavar(1,end),results.plant_error(:,end));
fprintf(1,'Case 20007 passed: comparePandWindowedPIcontrollers_v3\n');

%% TEST case 20008: script_comparePandWindowedPIcontrollers, other noise choices
for flag_noise = 0:1 % both stopped the script until 2026_12_25 (B002)
    results = fcn_INTERNAL_runCopy('script_comparePandWindowedPIcontrollers',...
        [short_run; {'flag_noise = 2;',sprintf('flag_noise = %d;',flag_noise)}],...
        {'avar_noise'});
    assert(any(results.avar_noise)==(0~=flag_noise),'Wrong noise curve');
end
fprintf(1,'Case 20008 passed: comparePandWindowedPIcontrollers, other noises\n');

%% TEST case 20009: the two short scripts
results = fcn_INTERNAL_runCopy('script_AVAR_analyzeNoiseIntegral',cell(0,2),{'white_noise'});
assert(numel(results.white_noise)==2^18,'Wrong number of samples');
% script_AVAR_plotErrorAndOutput plots results of the v3 script; small ones here
time_vector = (0:9)';
plant_error = ones(10,2);
plant_output = 2*ones(10,2);
number_of_window_lengths = 2;
script_AVAR_plotErrorAndOutput
figure_handle = findall(groot,'Type','figure','Number',12345);
assert(4==numel(findall(figure_handle,'Type','line')),'Wrong number of curves');
fprintf(1,'Case 20009 passed: the two short scripts\n');

%% TEST case 20010: script_AnalysisOfPID_averageNoiseDraws, shortened
% Its draw 0 is the study's own noise, so it must equal the v3 script, which
% runs the Simulink model. The third setting has the plant and noise of v3.
results = fcn_INTERNAL_runCopy('script_comparePandWindowedPIcontrollers_v3',short_run,...
    {'estimated_avar','plant_error','FOPDT_PIinput'});
average_results = fcn_INTERNAL_runCopy('script_AnalysisOfPID_averageNoiseDraws',...
    {'numberOfTimeSteps    = 2^18;','numberOfTimeSteps    = 2^12;'; ...
     'numberOfDraws        = 100;','numberOfDraws        = 4;'},{'drawResults'});
average_results = average_results.drawResults(3);
assert(isequal(average_results.referenceInput,results.FOPDT_PIinput(:)),'The input differs from v3');
v3_areas  = 0.5*sum(results.estimated_avar(1:end-1,:)+results.estimated_avar(2:end,:),1);
v3_errors = mean(results.plant_error.^2,1);
difference = max(abs([average_results.studyAreas./v3_areas, average_results.studyMeanSquaredErrors./v3_errors]-1));
assert(difference<1e-6,'The study''s own draw differs from v3 by %g',difference);
% The summary, against its definition
draw_areas = average_results.areas;
assert(isequal(size(draw_areas),[4 numel(v3_areas)]) && 4==size(unique(draw_areas,'rows'),1),'The draws are not different');
[~,index_best] = min(mean(draw_areas,1));
assert(index_best==average_results.areaSummary.indexBest,'Wrong best window');
assert(4==sum(average_results.areaSummary.timesBest),'Wrong number of best windows');
assert(max(abs(average_results.areaSummary.abovePI-(mean(draw_areas,1)-mean(draw_areas(:,end)))))<1e-9*max(draw_areas,[],'all'),...
    'Wrong difference to PI');
fprintf(1,'Case 20010 passed: averageNoiseDraws, equal to v3 within %.1g\n',difference);

close all
clear time_vector plant_error plant_output number_of_window_lengths figure_handle
clear width height right bottom axis_position
clear average_results v3_areas v3_errors draw_areas index_best
clear results steady_error one_iteration flag_input flag_noise windows difference short_run
fprintf(1,'script_test_AnalysisOfPID_mainScripts: ALL CASES PASSED\n');

%% Functions follow
function fcn_INTERNAL_checkAVAR(allan_variance,data)
% At an interval of 1 sample, AVAR is half the mean squared step of the data
expected = 0.5*mean(diff(data).^2);
assert(abs(allan_variance-expected)<=1e-9*expected,'Wrong Allan variance at interval 1');
end % Ends fcn_INTERNAL_checkAVAR

function results = fcn_INTERNAL_runCopy(script_name,replacements,names_to_return)
% Runs a changed copy of a script inside this function, so that the caller's
% variables are not touched, and returns the variables asked for.
% replacements: one row per change, {text in the script, new text}
script_text = fileread(which(script_name));
if contains(script_text,'clearvars') % a main script, not a short one
    replacements = [replacements; ...
        {'clearvars',''; 'close all',''; [newline 'clc'],newline; ... % would clear this function
         ',simulation_duration);',',simulation_duration,simset(''SrcWorkspace'',''current''));'}];
end
for index_replacement = 1:size(replacements,1)
    assert(contains(script_text,replacements{index_replacement,1}),...
        '%s no longer holds the text: %s',script_name,replacements{index_replacement,1});
    script_text = strrep(script_text,replacements{index_replacement,1},replacements{index_replacement,2});
end
copy_folder = tempname;
mkdir(copy_folder);
old_path = path; % before fileGenControl, which also changes the path
old_configuration = Simulink.fileGenControl('getConfig');
temporary_folder  = fullfile(tempdir,'AnalysisOfPID_simulinkCache');
Simulink.fileGenControl('set','CacheFolder',temporary_folder,...
    'CodeGenFolder',temporary_folder,'createDir',true);
cleanup_object = onCleanup(@() fcn_INTERNAL_cleanUp(copy_folder,old_configuration,old_path));
addpath(fileparts(which(script_name))); % "run" leaves this folder
copy_file = fullfile(copy_folder,['copy_of_' script_name '.m']);
file_id = fopen(copy_file,'w','n','UTF-8');
fprintf(file_id,'%s',script_text);
fclose(file_id);

results = fcn_INTERNAL_runInFunction(copy_file,names_to_return);
end % Ends fcn_INTERNAL_runCopy

function results_of_copy = fcn_INTERNAL_runInFunction(copy_file,names_to_return)
% Kept apart, so that the script's variables cannot overwrite the test's own
run(copy_file);
for index_name = 1:numel(names_to_return)
    results_of_copy.(names_to_return{index_name}) = eval(names_to_return{index_name});
end
end % Ends fcn_INTERNAL_runInFunction

function fcn_INTERNAL_cleanUp(copy_folder,old_configuration,old_path)
% Puts the path and Simulink's folders back and removes the temporary copy
Simulink.fileGenControl('setConfig','config',old_configuration);
path(old_path); % last, since the line above also changes the path
rmdir(copy_folder,'s');
end % Ends fcn_INTERNAL_cleanUp
