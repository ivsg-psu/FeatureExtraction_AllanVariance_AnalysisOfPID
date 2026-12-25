%%%%%%%%%%%%%%%%%%%%%%%% script_AVAR_analyzePI.m %%%%%%%%%%%%%%%%%%%%%%%%%
%% Purpose:
%   The purpose of this script is to demonstrate FOPDT with P, PI, and
%   Windowed PI controllers.
%
% Author:  Satya Prasad
% Updated: 2025/04/19
%
% REVISION HISTORY:
% 2026_12_24 - Sean Brennan (drafted with Claude)
% - Restored the plant values A = 1, tau = 3, td = 0.65; they were commented
%   % out, so the script stopped at the plant definition
% - PRBS input: no longer changes number_of_time_steps after time_vector is
%   % made, which stopped the script
% - Header now names this file
% 2026_12_25 - Sean Brennan (drafted with Claude)
% - Figure 1: each curve is labeled by its controller or window length
% - PRBS input: removed a leftover plot and a leftover printed sum

%% Prepare the workspace
clearvars
close all
clc

rng('default')

%% Define inputs and other parameters
% '0': Zero input, '1': Random walk input, '2': Square input, '3': Sinusoid
% input, '4': PRBS input, '5': Step input
flag_input = 2;
% '0': Zero noise, '1': White noise, '2': White noise+Random walk
flag_noise = 0;

number_of_iterations = 1;
time_period = 40;
% Noise parameters
power_spectral_density  = 0.0004; % [unit^2 s]
random_walk_coefficient = 0.02; % [unit/sqrt(s)]

final_step    = 1; % Final value of the step response. Initial value is zero
list_of_ICs   = 0;%10.^(0:3:16)-1;
number_of_ICs = numel(list_of_ICs);

sampling_frequency   = 50; % [Hz]
sampling_interval    = 1/sampling_frequency; % [second]
number_of_time_steps = 2^12;
simulation_duration  = sampling_interval*(number_of_time_steps-1);

p = floor(log2(number_of_time_steps));
list_of_correlation_intervals = 2.^(0:p-3)'; % List of correlation intervals

list_of_window_lengths   = [0; list_of_correlation_intervals; 1e30];
number_of_window_lengths = numel(list_of_window_lengths);

%% Plant definition
h = sampling_interval; % To create discrete model (Tustin transform)
% FOPDT parameters
A   = 1;
tau = 3;
td  = 0.65;
% A   = 1;
% tau = 2;
% td  = 0.32;
% FOPDT in discrete domain using Tustin transform
num_plant = A*h*[h-td, 2*h, h+td];
den_plant = [(h^2 + h*(2*tau + td) + 2*tau*td), ...
             2*(h^2 - 2*tau*td), ...
             (h^2 - h*(2*tau + td) + 2*tau*td)];

%% PI Simulation
time_vector     = sampling_interval*(0:number_of_time_steps-1)';
time_samples    = (1:number_of_time_steps)';
% Initialize variables to store MSE and AVAR
plant_output    = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
% MSE of actual & tracking error
estimated_mse   = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
estimated_Tmse  = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
% AVAR of actual & tracking error
estimated_avar  = zeros(p-2,number_of_window_lengths,number_of_ICs);
estimated_Tavar = zeros(p-2,number_of_window_lengths,number_of_ICs);
for index_ic = 1:number_of_ICs
    initial_condition = list_of_ICs(index_ic)*ones(1,2);
    
    for index_iter = 1:number_of_iterations
        if 1==flag_input % Random walk as reference input
            random_walk = fcn_AVAR_generateRandomWalk(random_walk_coefficient,...
                sampling_frequency,number_of_time_steps); % Random walk
            random_walk = random_walk - random_walk(1);
            input_random_walk = timeseries(random_walk,time_vector);
            input_prbs        = timeseries(zeros(number_of_time_steps,1),time_vector);
        elseif 4==flag_input % PRBS as reference input
            coin_toss   = rand(number_of_time_steps,1)';
            flip_sign   = coin_toss>.95;
            total_flips = cumsum(flip_sign);
            reference_input = mod(total_flips,2)'; % Desired trajectory to be tracked
            imin = 5*sampling_frequency;
            imax = 2*imin;
            max_flips = ceil(2*number_of_time_steps/(imin+imax));
            length_of_flips = randi([imin,imax],max_flips,1);
            delta = sum(length_of_flips,'all')-number_of_time_steps;
            if 0<delta
                [~,ind] = max(length_of_flips);
                length_of_flips(ind) = length_of_flips(ind)-delta;
            elseif 0>delta
                [~,ind] = max(length_of_flips);
                length_of_flips(ind) = length_of_flips(ind)-delta;
            end
            reference_input = NaN(number_of_time_steps,1);
            index_prbs = 1;
            for index_flip = 1:numel(length_of_flips)
                if 1==mod(index_flip,2)
                    reference_input(index_prbs:index_prbs+length_of_flips(index_flip)-1) = ...
                        ones(length_of_flips(index_flip),1);
                else
                    reference_input(index_prbs:index_prbs+length_of_flips(index_flip)-1) = ...
                        zeros(length_of_flips(index_flip),1);
                end
                index_prbs = index_prbs+length_of_flips(index_flip);
            end
            input_prbs        = timeseries(reference_input,time_vector);
            input_random_walk = timeseries(zeros(number_of_time_steps,1),time_vector);
        else
            input_random_walk = timeseries(zeros(number_of_time_steps,1),time_vector);
            input_prbs        = timeseries(zeros(number_of_time_steps,1),time_vector);
        end % NOTE: END IF statement 'flag_input'
        
        if 0==flag_noise % Zero noise
            measurement_noise = timeseries(zeros(number_of_time_steps,1),time_vector);
        elseif 1==flag_noise % White noise
            white_noise = fcn_AVAR_generateWhiteNoise(power_spectral_density,...
                sampling_frequency,number_of_time_steps); % White noise
            measurement_noise = timeseries(white_noise,time_vector);
        elseif 2==flag_noise % White noise + Random walk
            white_noise = fcn_AVAR_generateWhiteNoise(power_spectral_density,...
                sampling_frequency,number_of_time_steps); % White noise
            random_walk = fcn_AVAR_generateRandomWalk(random_walk_coefficient,...
                sampling_frequency,number_of_time_steps); % Random walk
            random_walk = random_walk - random_walk(1);
            measurement_noise = timeseries(white_noise+random_walk,time_vector);
        end % NOTE: END IF statement 'flag_noise'
        
        for index_window = 1:number_of_window_lengths
            clear persistent
            window_length = list_of_window_lengths(index_window);
            if 0==window_length % P Controller
                Kp = 0.9*tau/(A*td);
                Ki = 0;
            else % Windowed PI or PI Controller
                Kp = 0.9*tau/(A*td);
                Ki = 0.3*Kp/td;
            end % NOTE: END IF statement '0==window_length'
            
            %% Run the simulation
            sim('mdl_FOPDTwithPIcontrolNoiseInput',simulation_duration);
            
            %% Estimate MSE and AVAR
            estimated_mse(:,index_window,index_ic) = ...
                estimated_mse(:,index_window,index_ic) + FOPDT_PIerror.^2;
            estimated_Tmse(:,index_window,index_ic) = ...
                estimated_Tmse(:,index_window,index_ic) + FOPDT_PITerror.^2;
            if 1==index_iter
                plant_output(:,index_window,index_ic)    = FOPDT_PIoutput;
                estimated_avar(:,index_window,index_ic)  = ...
                    fcn_AVAR_favar([FOPDT_PIerror; 0],list_of_correlation_intervals);
                estimated_Tavar(:,index_window,index_ic) = ...
                    fcn_AVAR_favar([FOPDT_PITerror; 0],list_of_correlation_intervals);
            end % NOTE: END IF statement '1==index_iter'
        end % NOTE: END FOR loop 'number_of_window_lengths'
    end % NOTE: END FOR loop 'number_of_iterations'
end % NOTE: END FOR loop 'number_of_ICs'
estimated_mse = estimated_mse/number_of_iterations;

%% MSE of P and PI controllers
mag_lb    = min(estimated_mse(:,[1,number_of_window_lengths],1),[],'all');
mag_ub    = max(estimated_mse(:,[1,number_of_window_lengths],1),[],'all');
mag_range = mag_ub-mag_lb;
figure(01)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
for index_window = 1:number_of_window_lengths
    plot(time_samples,estimated_mse(:,index_window,1))
end
% plot(time_samples,estimated_Tmse(:,number_of_window_lengths,1),'g')
window_labels = compose('$m_{i} =$ %d',list_of_window_lengths);
window_labels(0==list_of_window_lengths)    = {'P'};
window_labels(1e30==list_of_window_lengths) = {'PI'};
legend(window_labels,'Interpreter','latex','Location','best','FontSize',13)
set(gca,'XScale','log','FontSize',13)
ylabel('Mean Squared Error $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel('$[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
xlim([time_samples(1) time_samples(end)])
% ylim([mag_lb-0.1*mag_range mag_ub+0.1*mag_range])

figure(02)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
for index_window = 1:number_of_window_lengths
    plot(list_of_correlation_intervals,estimated_avar(:,index_window,1))
end
% plot(list_of_correlation_intervals,estimated_Tavar(:,number_of_window_lengths,1),'g')
% legend('True','Tracking','Interpreter','latex','FontSize',13)
set(gca,'XScale','log','YScale','log','FontSize',13)
ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel('Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)

figure(03)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
for i = 4:p
    plot(list_of_correlation_intervals(1:i-2),...
        fcn_AVAR_favar([FOPDT_PIerror(1:2^i); 0],list_of_correlation_intervals(1:i-2)),...
        'LineWidth',1.2)
end
set(gca,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel('Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)

figure(04)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
for i = 4:p
    plot(list_of_correlation_intervals(1:i-2),...
        fcn_AVAR_favar([FOPDT_PITerror(1:2^i); 0],list_of_correlation_intervals(1:i-2)),...
        'LineWidth',1.2)
end
set(gca,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel('Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)

figure(05)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(time_vector,FOPDT_PIinput,'r')
plot(time_vector,FOPDT_PIoutput,'g')
set(gca,'FontSize',13)