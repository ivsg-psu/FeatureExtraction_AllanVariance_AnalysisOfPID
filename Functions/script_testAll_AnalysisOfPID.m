% script_testAll_AnalysisOfPID.m
% Runs every test script of this repo, one after the other, and says at the
% end which passed. Run script_demo_AnalysisOfPID first: it installs the
% libraries and sets the path. Then:
%     script_testAll_AnalysisOfPID
% Takes about 4 minutes. Closes all figures.
%
% The shared fcn_AVAR_ functions are tested in their own repo,
% AllanVarianceClassLibrary, not here.
%
% This script was written on 2026_12_24 by Sean Brennan (drafted with Claude)
% Questions or comments? sbrennan@psu.edu
%
% REVISION HISTORY:
% 2026_12_24 by Sean Brennan, sbrennan@psu.edu (drafted with Claude)
% - In script_testAll_AnalysisOfPID
%   % * First write of the script

fcn_INTERNAL_runTests({ ...            % EDIT HERE: the list of test scripts
    'script_test_fcn_AnalysisOfPID_simulateLoop', ...
    'script_test_fcn_AnalysisOfPID_demoIcon', ...
    'script_test_fcn_AnalysisOfPID_demoPanels', ...
    'script_test_fcn_AnalysisOfPID_demoMenu', ...
    'script_test_AnalysisOfPID_models', ...
    'script_test_AnalysisOfPID_mainScripts'});

%% Functions follow
function fcn_INTERNAL_runTests(test_names)
% Runs each test, goes on after a failure, and stops with an error at the
% end when any test failed
flag_passed = false(1,numel(test_names));
for index_test = 1:numel(test_names)
    fprintf(1,'\n===== %s =====\n',test_names{index_test});
    flag_passed(index_test) = fcn_INTERNAL_runOneTest(test_names{index_test});
end
fprintf(1,'\n%d of %d test scripts passed\n',sum(flag_passed),numel(test_names));
if ~all(flag_passed)
    error('AnalysisOfPID:testsFailed','Failed: %s',strjoin(test_names(~flag_passed),', '));
end
end % Ends fcn_INTERNAL_runTests

function flag_passed = fcn_INTERNAL_runOneTest(test_name)
% Kept apart, so that a test's variables cannot overwrite the runner's
flag_passed = true;
try
    run(which(test_name));
catch ME
    flag_passed = false;
    fprintf(1,'FAILED: %s\n',ME.message);
end
end % Ends fcn_INTERNAL_runOneTest
