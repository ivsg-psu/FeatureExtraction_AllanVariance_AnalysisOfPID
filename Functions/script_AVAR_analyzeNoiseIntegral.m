%%%%%%%%%%%%%%%%%%% script_AVAR_analyzeNoiseIntegral.m %%%%%%%%%%%%%%%%%%%%
%% Purpose:
%   Plots the Allan variance of white noise, of a random walk, and of both
%   together, each next to the Allan variance of its integral over time.
%
% REVISION HISTORY:
% 2026_12_25 - Sean Brennan (drafted with Claude)
% - Renamed from Untitlednew.m, and wrote this header

%% Define inputs and other
power_spectral_density  = 0.0004; % [unit^2 s]
random_walk_coefficient = 0.002; % [unit/sqrt(s)]

number_of_time_steps = 2^18;
p = floor(log2(number_of_time_steps));
list_of_correlation_intervals = 2.^(0:p-3)'; % List of correlation intervals
sampling_frequency   = 50; % [Hz]
sampling_interval    = 1/sampling_frequency; % [second]

%% Synthesize noise
white_noise = fcn_AVAR_generateWhiteNoise(power_spectral_density,...
    sampling_frequency,number_of_time_steps); % White noise
random_walk = fcn_AVAR_generateRandomWalk(random_walk_coefficient,...
    sampling_frequency,number_of_time_steps); % Random walk

%% Estimate AVAR
figure(01)
clf
subplot(3,1,1)
hold on
grid on
plot(list_of_correlation_intervals, fcn_AVAR_favar([white_noise; 0],list_of_correlation_intervals),'b')
plot(list_of_correlation_intervals, fcn_AVAR_favar([cumsum(white_noise*sampling_interval); 0],list_of_correlation_intervals),'r')
legend('WN','Integral of WN','Location','best')
set(gca,'XScale','log','YScale','log')

subplot(3,1,2)
hold on
grid on
plot(list_of_correlation_intervals, fcn_AVAR_favar([random_walk; 0],list_of_correlation_intervals),'b')
plot(list_of_correlation_intervals, fcn_AVAR_favar([cumsum(random_walk*sampling_interval); 0],list_of_correlation_intervals),'r')
legend('RW','Integral of RW','Location','best')
set(gca,'XScale','log','YScale','log')

subplot(3,1,3)
hold on
grid on
plot(list_of_correlation_intervals, fcn_AVAR_favar([random_walk+white_noise; 0],list_of_correlation_intervals),'b')
plot(list_of_correlation_intervals, fcn_AVAR_favar([cumsum((random_walk+white_noise)*sampling_interval); 0],list_of_correlation_intervals),'r')
legend('RW+WN','Integral of RW+WN','Location','best')
set(gca,'XScale','log','YScale','log')