%%%%%%%%%%%%%% script_comparePandWindowedPIcontrollers_v3.m %%%%%%%%%%%%%%%
%% Purpose:
%   The purpose of this script is to demonstrate FOPDT with P, PI, and 
%   Windowed PI controllers.
%
% Author:  Satya Prasad
% Updated: 2025/04/19
%
% REVISION HISTORY:
% 2026_12_25 - Sean Brennan (drafted with Claude)
% - Header now names this file
% - Two plots used figure 100001, so the first was erased; the second is now
%   % figure 100004
% - The Clegg PI controller is named in the legend, not shown as m_i = -1

%% Prepare the workspace
clearvars
close all
clc

rng('default')

%% Define inputs and other parameters
% '0': Zero input, '1': Random walk input, '2': Square input, '3': Sinusoid
% input, '4': PRBS input, '5': Step input
flag_input = 4;
% '0': Zero noise, '1': White noise, '2': White noise+Random walk
flag_noise = 2;

number_of_iterations = 1;
% Noise parameters
power_spectral_density  = 0.0004; % [unit^2 s]
random_walk_coefficient = 0.002; % [unit/sqrt(s)]

final_step  = 1; % Final value of the step response. Initial value is zero
time_period = 30;
tmin = 5; % Minimum duration of a value in PRBS
tmax = 20; % Maximum duration of a value in PRBS

list_of_ICs   = 0;%10.^(0:3:16)-1;
number_of_ICs = numel(list_of_ICs);

sampling_frequency   = 50; % [Hz]
sampling_interval    = 1/sampling_frequency; % [second]
number_of_time_steps = 2^18;
simulation_duration  = sampling_interval*(number_of_time_steps-1);

p = floor(log2(number_of_time_steps));
list_of_correlation_intervals = 2.^(0:p-3)'; % List of correlation intervals
list_of_correlation_time      = sampling_interval*list_of_correlation_intervals;

list_of_window_lengths   = [0; -1; 2.^(0:p-3)'; intmax()]; % 0 for P, -1 for Clegg PI, and intmax() for PI controller
number_of_window_lengths = numel(list_of_window_lengths);

target_points = [floor(number_of_time_steps/4), 2*floor(number_of_time_steps/4), ...
                 4*floor(number_of_time_steps/4)];
number_of_target_points = numel(target_points);

%% Plant definition
h = sampling_interval; % To create discrete model (Tustin transform)
% FOPDT parameters
% A   = 1;
% tau = 3;
% td  = 0.65;
A   = 1;
tau = 2;
td  = 0.32;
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
plant_error     = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
plant_Terror    = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
estimated_mse   = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
estimated_Tmse  = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
estimated_avar  = zeros(p-2,number_of_window_lengths,number_of_ICs);
estimated_Eavar = zeros(p-2,number_of_window_lengths,number_of_ICs);
for index_ic = 1:number_of_ICs
    initial_condition = list_of_ICs(index_ic)*ones(1,2);
    
    for index_iter = 1:number_of_iterations
        if 1==index_iter
            if 1==flag_input % Random walk as reference input
                random_walk = fcn_AVAR_generateRandomWalk(random_walk_coefficient,...
                    sampling_frequency,number_of_time_steps); % Random walk
                random_walk = random_walk - random_walk(1);
                input_random_walk = timeseries(random_walk,time_vector);
                input_prbs        = timeseries(zeros(number_of_time_steps,1),time_vector);
            elseif 4==flag_input % PRBS as reference input
                imin = tmin*sampling_frequency;
                imax = tmax*sampling_frequency;
                max_flips = ceil(2*number_of_time_steps/(imin+imax));
                length_of_flips = randi([imin,imax],max_flips,1);
                delta     = sum(length_of_flips,'all')-number_of_time_steps;
                if 0<delta
                    [~,ind] = max(length_of_flips);
                    length_of_flips(ind) = length_of_flips(ind)-delta;
                elseif 0>delta
                    [~,ind] = max(length_of_flips);
                    length_of_flips(ind) = length_of_flips(ind)-delta;
                end
                mag_offset = 0.5*rand(numel(length_of_flips),1);
                reference_input = NaN(number_of_time_steps,1);
                disturbance     = NaN(number_of_time_steps,1);
                index_prbs = 1;
                for index_flip = 1:numel(length_of_flips)
                    if 1==mod(index_flip,2)
                        reference_input(index_prbs:index_prbs+length_of_flips(index_flip)-1) = ...
                            ones(length_of_flips(index_flip),1);
                        disturbance(index_prbs:index_prbs+length_of_flips(index_flip)-1) = ...
                            mag_offset(index_flip)*ones(length_of_flips(index_flip),1);
                    else
                        reference_input(index_prbs:index_prbs+length_of_flips(index_flip)-1) = ...
                            zeros(length_of_flips(index_flip),1);
                        disturbance(index_prbs:index_prbs+length_of_flips(index_flip)-1) = ...
                            mag_offset(index_flip)*ones(length_of_flips(index_flip),1);
                    end
                    index_prbs = index_prbs+length_of_flips(index_flip);
                end
                disturbance = [disturbance(251:end); 0.1*ones(250,1)];
%                 input_disturbance = timeseries(disturbance,time_vector);
%                 reference_input = 1.7*reference_input-0.7;
%                 coin_toss   = rand(number_of_time_steps,1)';
%                 flip_sign   = coin_toss>.95;
%                 total_flips = cumsum(flip_sign);
%                 reference_input = mod(total_flips,2)'; % Desired trajectory to be tracked
                input_prbs        = timeseries(1+reference_input,time_vector);
                input_random_walk = timeseries(zeros(number_of_time_steps,1),time_vector);
            else
                input_random_walk = timeseries(zeros(number_of_time_steps,1),time_vector);
                input_prbs        = timeseries(zeros(number_of_time_steps,1),time_vector);
            end % NOTE: END IF statement 'flag_input'
            input_disturbance = timeseries(zeros(number_of_time_steps,1),time_vector);
        end % NOTE: END IF statement '1==index_iter'
        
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
                Kp = 0.9*tau/(A*td);%tau/(A*td);
                Ki = 0;
            else % Windowed PI or PI Controller
                Kp = 0.9*tau/(A*td);
                Ki = 0.3*Kp/td;
            end % NOTE: END IF statement '0==window_length'
            
            %% Run the simulation
            sim('mdl_FOPDTwithPIcontrolNoiseInput_v4',simulation_duration);
            
            %% Estimate MSE and AVAR
            estimated_mse(:,index_window,index_ic)  = ...
                estimated_mse(:,index_window,index_ic) + FOPDT_PIerror.^2;
            estimated_Tmse(:,index_window,index_ic) = ...
                estimated_Tmse(:,index_window,index_ic) + FOPDT_PITerror.^2;
            if 1==index_iter
                plant_output(:,index_window,index_ic) = FOPDT_PIoutput;
                plant_error(:,index_window,index_ic)  = FOPDT_PIerror;
                plant_Terror(:,index_window,index_ic) = FOPDT_PITerror;
                estimated_avar(:,index_window,index_ic)  = ...
                    fcn_AVAR_favar([FOPDT_PIerrorIntegral; 0],list_of_correlation_intervals);
                estimated_Eavar(:,index_window,index_ic) = ...
                    fcn_AVAR_favar([FOPDT_PIerror; 0],list_of_correlation_intervals);
            end % NOTE: END IF statement '1==index_iter'
%             if 1==index_window
%                 figure(99999)
%                 clf
%                 subplot(2,1,1)
%                 hold on
%                 grid on
%                 plot(FOPDT_PItime,FOPDT_PIerror,'k','LineWidth',1.2)
%                 
%                 subplot(2,1,2)
%                 hold on
%                 grid on
%                 plot(FOPDT_PItime,sampling_interval*cumsum(FOPDT_PIerror),'k','LineWidth',1.2)
%             elseif number_of_window_lengths==index_window
%                 figure(99999)
%                 subplot(2,1,1)
%                 plot(FOPDT_PItime,FOPDT_PIerror,'r--','LineWidth',1.2)
%                 set(gca,'FontSize',13)
%                 ylabel('True Error $[Unit]$','Interpreter','latex','FontSize',13)
%                 legend('P','PI','Interpreter','latex','Location','best','FontSize',13)
%                 title('$(a)$','Interpreter','latex','FontSize',18)
%                 xlim([0, 40])
%                 
%                 subplot(2,1,2)
%                 plot(FOPDT_PItime,sampling_interval*cumsum(FOPDT_PIerror),'r--','LineWidth',1.2)
%                 xlim([0, 40])
%                 set(gca,'FontSize',13)
%                 ylabel('Integral of True Error $[Unit]$','Interpreter','latex','FontSize',13)
%                 legend('P','PI','Interpreter','latex','Location','best','FontSize',13)
%                 xlabel('Time $[s]$','Interpreter','latex','FontSize',13)
%                 title('$(b)$','Interpreter','latex','FontSize',18)
%             end
        end % NOTE: END FOR loop 'number_of_window_lengths'
    end % NOTE: END FOR loop 'number_of_iterations'
end % NOTE: END FOR loop 'number_of_ICs'
estimated_mse  = estimated_mse/number_of_iterations;
estimated_Tmse = estimated_Tmse/number_of_iterations;

%% MSE of P and PI controllers
index_window = find(list_of_window_lengths==512);
figure(100001)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(time_vector,estimated_mse(:,1,1),'k.')
plot(time_vector,estimated_mse(:,2,1),'b.')
plot(time_vector,estimated_mse(:,end,1),'r.')
plot(time_vector,estimated_mse(:,index_window,1),'m.')
legend('P','Clegg','PI','AVAR','Interpreter','latex','FontSize',13)
set(gca,'YScale','log','FontSize',13)
ylabel('Mean Squared Error $[Unit^2]$','Interpreter','latex','FontSize',18)

figure(100002)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(time_vector,estimated_Tmse(:,1,1),'k.')
plot(time_vector,estimated_Tmse(:,2,1),'b.')
plot(time_vector,estimated_Tmse(:,end,1),'r.')
plot(time_vector,estimated_Tmse(:,index_window,1),'m.')
legend('P','Clegg','PI','AVAR','Interpreter','latex','FontSize',13)
set(gca,'YScale','log','FontSize',13)
ylabel('Mean Squared Error $[Unit^2]$','Interpreter','latex','FontSize',18)

list_of_window_lengths1 = list_of_window_lengths;
% list_of_window_lengths1(1) = eps;
figure(100003)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(list_of_window_lengths1',squeeze(estimated_mse(target_points(1),:,1)),'r*')
plot(list_of_window_lengths1',squeeze(estimated_mse(target_points(2),:,1)),'b*')
plot(list_of_window_lengths1',squeeze(estimated_mse(target_points(3),:,1)),'g*')
set(gca,'XScale','log','FontSize',13)
ylabel('Mean Squared Error $[Unit^2]$','Interpreter','latex','FontSize',18)

%%
mag_lb    = min(estimated_mse(:,[1,number_of_window_lengths],1),[],'all');
mag_ub    = max(estimated_mse(:,[1,number_of_window_lengths],1),[],'all');
mag_range = mag_ub-mag_lb;
figure(01)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(time_samples,estimated_mse(:,1,1),'r')
plot(time_samples,estimated_mse(:,number_of_window_lengths,1),'g')
legend('P','PI','Interpreter','latex','Location','best','FontSize',13)
set(gca,'XScale','log','FontSize',13)
ylabel('Mean Squared Error $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel('$[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
xlim([time_samples(1) time_samples(end)])
ylim([mag_lb-0.1*mag_range mag_ub+0.1*mag_range])

list_of_window_lengths1 = list_of_window_lengths;
% list_of_window_lengths1(1) = eps;
figure(100004)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(list_of_window_lengths1',squeeze(estimated_mse(target_points(1),:,1)),'r*')
plot(list_of_window_lengths1',squeeze(estimated_mse(target_points(2),:,1)),'b*')
plot(list_of_window_lengths1',squeeze(estimated_mse(target_points(3),:,1)),'g*')
set(gca,'XScale','log','FontSize',13)
ylabel('Mean Squared Error $[Unit^2]$','Interpreter','latex','FontSize',18)

%% Area under the AVAR curve of error for P, Windowed PI, and PI controllers
default_color_map = jet(256);
custom_color_map  = default_color_map(1:floor(256/number_of_window_lengths):256,:);
legend_cell       = cell(number_of_window_lengths,1);
jf = java.text.DecimalFormat; % To add comma to numbers
for index_ic = 1:number_of_ICs
    figure(1+index_ic)
    clf
    width = 1056.2+25; height = 400; right = 100; bottom = 100;
    set(gcf, 'position', [right, bottom, width, height])
    subplot(1,2,1)
    axis_position = [75/width, 0.1567, 415.6/width, 0.7683];
    hold on
    grid on
    for i = 1:number_of_window_lengths
        if i==1
            plot(list_of_correlation_intervals,estimated_avar(:,i,index_ic),'--',...
            'Color',custom_color_map(i,:),'Linewidth',1.2)
            legend_cell{i} = 'P';
        elseif i==number_of_window_lengths
            plot(list_of_correlation_intervals,estimated_avar(:,i,index_ic),'--',...
            'Color',custom_color_map(i,:),'Linewidth',1.2)
            legend_cell{i} = 'PI';
        else
            plot(list_of_correlation_intervals,estimated_avar(:,i,index_ic),...
            'Color',custom_color_map(i,:),'Linewidth',1.2)
            legend_cell{i} = ['$m_{i} =$ ' char(jf.format(list_of_window_lengths(i)))];
            if -1==list_of_window_lengths(i)
                legend_cell{i} = 'Clegg PI';
            end
        end % NOTE: END IF statement
    end % NOTE: END FOR loop 'number_of_window_lengths'
    legend(legend_cell,'NumColumns',3,'Location','best','Interpreter','latex','FontSize',13)
    set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
    ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel('Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
    title('$(a)$','Interpreter','latex','FontSize',18)
    
    subplot(1,2,2)
    axis_position = [(75+100+415.584)/width, 0.1567, 415.6/width, 0.7683];
    hold on
    grid on
    yline(0.5*(sum(estimated_avar(1:p-3,1,index_ic) + ...
                   estimated_avar(2:p-2,1,index_ic))),'b','Linewidth',1.2);
    yline(0.5*(sum(estimated_avar(1:p-3,number_of_window_lengths,index_ic) + ...
                   estimated_avar(2:p-2,number_of_window_lengths,index_ic))),'g','Linewidth',1.2);
    plot(list_of_window_lengths(2:end-1),...
         0.5*(sum(estimated_avar(1:p-3,2:number_of_window_lengths-1,index_ic) + ...
                  estimated_avar(2:p-2,2:number_of_window_lengths-1,index_ic),1)),'m','Linewidth',1.2)
    legend('P','PI','Windowed PI','Interpreter','latex','Location','best','FontSize',13)
    set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
    ylabel('Area of AVAR $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel('Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
    title('$(b)$','Interpreter','latex','FontSize',18)
end % NOTE: END FOR loop 'number_of_ICs'

%% Area under the AVAR curve of error for P, Windowed PI, and PI controllers
windows_to_plot = [0, intmax(), 512];
number_of_windows_to_plot = numel(windows_to_plot);
default_color_map = jet(256);
custom_color_map  = {'b','#FF8800','c','#8000FF','m','g'};%{'g','y','m','#FF8800','b'};
legend_cell       = cell(number_of_windows_to_plot,1);
jf = java.text.DecimalFormat; % To add comma to numbers
for index_ic = 1:number_of_ICs
    figure(1+number_of_ICs+index_ic)
    clf
    width = 1501.8+42.5; height = 400; right = 100; bottom = 100;
    set(gcf, 'position', [right, bottom, width, height])
    subplot(1,3,1)
    axis_position = [85/width, 0.1567, 415.6/width, 0.7683];
    hold on
    grid on
    for i = 1:number_of_windows_to_plot
        index_window = find(list_of_window_lengths==windows_to_plot(i));
        if 1==mod(i,2)
            line_style = "--";
        elseif 0==mod(i,2)
            line_style = "-";
        end % NOTE: END IF statement
        
        if index_window==1
            plot(list_of_correlation_intervals,estimated_avar(:,index_window,index_ic),...
                'Color','k','Linewidth',1.8)
            legend_cell{i} = 'P';
        elseif index_window==number_of_window_lengths
            plot(list_of_correlation_intervals,estimated_avar(:,index_window,index_ic),...
                'Color','r','Linewidth',1.8)
            legend_cell{i} = 'PI';
        else
            plot(list_of_correlation_intervals,estimated_avar(:,index_window,index_ic),...
                'g--','Linewidth',1.2)
            legend_cell{i} = ['$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))];
        end % NOTE: END IF statement
    end % NOTE: END FOR loop 'number_of_window_lengths'
    legend(legend_cell,'NumColumns',3,'Location','best','Interpreter','latex','FontSize',13)
    set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
    ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel('Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
    title('$(a)$','Interpreter','latex','FontSize',18)
%     ylim([1e-7 1e-2])
    
    subplot(1,3,2)
    axis_position = [(85+85+415.584)/width, 0.1567, 415.6/width, 0.7683];
    hold on
    grid on
    yline(0.5*(sum(estimated_avar(1:p-3,1,index_ic) + ...
                   estimated_avar(2:p-2,1,index_ic))),'k','Linewidth',1.5);
    yline(0.5*(sum(estimated_avar(1:p-3,number_of_window_lengths,index_ic) + ...
                   estimated_avar(2:p-2,number_of_window_lengths,index_ic))),'r','Linewidth',1.5);
    plot(list_of_window_lengths(2:number_of_window_lengths-1),...
         0.5*(sum(estimated_avar(1:p-3,2:number_of_window_lengths-1,index_ic) + ...
                  estimated_avar(2:p-2,2:number_of_window_lengths-1,index_ic),1)),'g','Linewidth',1.5)
    legend('P','PI','$W_{PI}$','Interpreter','latex','Location','best','FontSize',13)
    set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
    ylabel('Area of AVAR $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel('Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
    title('$(b)$','Interpreter','latex','FontSize',18)
%     ylim([1e2 10^4.5])

%     index_window = find(list_of_window_lengths==windows_to_plot(2));
    axis_position = [(85+2*(85+415.584))/width, 0.1567, 415.6/width, 0.7683];
    subplot(1,3,3)
    hold on
    grid on
    plot(FOPDT_PItime,FOPDT_PIinput,'Color',[0.7 0.7 0.7],'Linewidth',7)
    plot(FOPDT_PItime,plant_output(:,1,index_ic),'k','Linewidth',1.2)
    plot(FOPDT_PItime,plant_output(:,number_of_window_lengths,index_ic),'r','Linewidth',1.2)
    plot(FOPDT_PItime,plant_output(:,index_window,index_ic),'g--','Linewidth',1.2)
    legend('Reference Input','Output @P','Output @PI',...
        ['Output @$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],...
        'Location','best','Interpreter','latex','Fontsize',13)
    set(gca,'Position',axis_position,'Fontsize',13)
    ylabel('Amplitude $[Unit]$','Interpreter','latex','Fontsize',18)
    xlabel('Time $[s]$','Interpreter','latex','Fontsize',18)
    title('$(c)$','Interpreter','latex','FontSize',18)
%     ylim([0 3.5])
    xlim([5000 5200])
end % NOTE: END FOR loop 'number_of_ICs'

%% Area under the AVAR curve of error for P, Windowed PI, and PI controllers
windows_to_plot = [0, intmax(), 512];
number_of_windows_to_plot = numel(windows_to_plot);
legend_cell     = cell(number_of_windows_to_plot,1);
jf = java.text.DecimalFormat; % To add comma to numbers
for index_ic = 1:number_of_ICs
    figure(12345)
    clf
    width = 1056.2+25; height = 400; right = 100; bottom = 100;
    set(gcf, 'position', [right, bottom, width, height])
    subplot(1,2,1)
    axis_position = [75/width, 0.1567, 415.6/width, 0.7683];
    hold on
    grid on
    for i = 1:number_of_windows_to_plot
        index_window = find(list_of_window_lengths==windows_to_plot(i));
        if 1==mod(i,2)
            line_style = "--";
        elseif 0==mod(i,2)
            line_style = "-";
        end % NOTE: END IF statement
        
        if index_window==1
            plot(list_of_correlation_intervals,estimated_avar(:,index_window,index_ic),...
                'Color','k','Linewidth',1.5)
            legend_cell{i} = 'P';
        elseif index_window==number_of_window_lengths
            plot(list_of_correlation_intervals,estimated_avar(:,index_window,index_ic),...
                'Color','r','Linewidth',1.5)
            legend_cell{i} = 'PI';
        else
            plot(list_of_correlation_intervals,estimated_avar(:,index_window,index_ic),...
                'g--','Linewidth',1.8)
            legend_cell{i} = ['$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))];
        end % NOTE: END IF statement
    end % NOTE: END FOR loop 'number_of_window_lengths'
    legend(legend_cell,'Location','best','Interpreter','latex','FontSize',13)
    set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
    ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel('Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
    title('$(a)$','Interpreter','latex','FontSize',18)
%     ylim([1e-7 1e-2])
    
    subplot(1,2,2)
    axis_position = [(75+100+415.584)/width, 0.1567, 415.6/width, 0.7683];
    hold on
    grid on
    yline(0.5*(sum(estimated_avar(1:p-3,1,index_ic) + ...
                   estimated_avar(2:p-2,1,index_ic))),'k','Linewidth',1.5);
    yline(0.5*(sum(estimated_avar(1:p-3,number_of_window_lengths,index_ic) + ...
                   estimated_avar(2:p-2,number_of_window_lengths,index_ic))),'r','Linewidth',1.5);
    plot(list_of_window_lengths(2:number_of_window_lengths-1),...
         0.5*(sum(estimated_avar(1:p-3,2:number_of_window_lengths-1,index_ic) + ...
                  estimated_avar(2:p-2,2:number_of_window_lengths-1,index_ic),1)),'m','Linewidth',1.5)
    xline(list_of_window_lengths(index_window),'g--','Linewidth',1.8)
    legend('P','PI','$W_{PI}$',['$m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],'Interpreter','latex','Location','best','FontSize',13)
    set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
    ylabel('Area of AVAR $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel('PI Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
    title('$(b)$','Interpreter','latex','FontSize',18)
%     ylim([1e3 1e5])
%     ylim([1e2 10^4.5])
    
    figure(12346)
    width = 540; height = 400; right = 100; bottom = 100;
    set(gcf, 'position', [right, bottom, width, height])
    hold on
    grid on
    yline(0.5*(sum(estimated_avar(1:p-3,1,index_ic) + ...
                   estimated_avar(2:p-2,1,index_ic))),'k','Linewidth',1.5);
    yline(0.5*(sum(estimated_avar(1:p-3,number_of_window_lengths,index_ic) + ...
                   estimated_avar(2:p-2,number_of_window_lengths,index_ic))),'r','Linewidth',1.5);
    plot(list_of_window_lengths(2:number_of_window_lengths-1),...
         0.5*(sum(estimated_avar(1:p-3,2:number_of_window_lengths-1,index_ic) + ...
                  estimated_avar(2:p-2,2:number_of_window_lengths-1,index_ic),1)),'m','Linewidth',1.5)
    xline(list_of_window_lengths(index_window),'g--','Linewidth',1.8)
    legend('P','PI','$W_{PI}$',['$m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],'Interpreter','latex','Location','best','FontSize',13)
    set(gca,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
    ylabel('Area of AVAR $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel('PI Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
%     ylim([1e3 1e5])
%     ylim([10^-1 10^4.5])
%     ylim([1e2 10^4.5])

%     index_window = find(list_of_window_lengths==windows_to_plot(2));
    figure(12347)
    width = 540; height = 400; right = 100; bottom = 100;
    set(gcf, 'position', [right, bottom, width, height])
    hold on
    grid on
    plot(FOPDT_PItime,FOPDT_PIinput,'Color',[0.7 0.7 0.7],'Linewidth',7)
    plot(FOPDT_PItime,plant_output(:,1,index_ic),'k','Linewidth',1.2)
    plot(FOPDT_PItime,plant_output(:,number_of_window_lengths,index_ic),'r','Linewidth',1.2)
    plot(FOPDT_PItime,plant_output(:,index_window,index_ic),'g--','Linewidth',1.2)
    legend('Reference Input','Output @P','Output @PI',...
        ['Output @$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],...
        'Location','best','Interpreter','latex','Fontsize',13)
    set(gca,'Fontsize',13)
    ylabel('Amplitude $[Unit]$','Interpreter','latex','Fontsize',18)
    xlabel('Time $[s]$','Interpreter','latex','Fontsize',18)
%     ylim([0 3.5])
    xlim([5000 5200])
    
    figure(90000)
    width = 540; height = 400; right = 100; bottom = 100;
    set(gcf, 'position', [right, bottom, width, height])
    hold on
    grid on
    plot(FOPDT_PItime,plant_Terror(:,1,index_ic),'k','Linewidth',1.2)
    plot(FOPDT_PItime,plant_Terror(:,number_of_window_lengths,index_ic),'r','Linewidth',1.2)
    plot(FOPDT_PItime,plant_Terror(:,index_window,index_ic),'g--','Linewidth',1.2)
    legend('P','PI',...
        ['$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],...
        'Location','best','Interpreter','latex','Fontsize',13)
    set(gca,'Fontsize',13)
    ylabel('Tracking Error $[Unit]$','Interpreter','latex','Fontsize',18)
    xlabel('Time $[s]$','Interpreter','latex','Fontsize',18)
    xlim([5000 5200])
    
    figure(90001)
    width = 540; height = 400; right = 100; bottom = 100;
    set(gcf, 'position', [right, bottom, width, height])
    hold on
    grid on
    plot(FOPDT_PItime,plant_error(:,1,index_ic),'k','Linewidth',1.2)
    plot(FOPDT_PItime,plant_error(:,number_of_window_lengths,index_ic),'r','Linewidth',1.2)
    plot(FOPDT_PItime,plant_error(:,index_window,index_ic),'g--','Linewidth',1.2)
    legend('P','PI',...
        ['$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],...
        'Location','best','Interpreter','latex','Fontsize',13)
    set(gca,'Fontsize',13)
    ylabel('True Error $[Unit]$','Interpreter','latex','Fontsize',18)
    xlabel('Time $[s]$','Interpreter','latex','Fontsize',18)
    xlim([5000 5200])
end % NOTE: END FOR loop 'number_of_ICs'

%%
index_window = find(list_of_window_lengths==256);
figure(12346)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
yline(0.5*(sum(estimated_avar(1:p-3,1,index_ic) + ...
               estimated_avar(2:p-2,1,index_ic))),'k','Linewidth',1.5);
yline(0.5*(sum(estimated_avar(1:p-3,number_of_window_lengths,index_ic) + ...
               estimated_avar(2:p-2,number_of_window_lengths,index_ic))),'r','Linewidth',1.5);
yline(0.5*(sum(estimated_avar(1:p-3,2,index_ic) + ...
               estimated_avar(2:p-2,2,index_ic))),'b','Linewidth',1.5);
plot(list_of_window_lengths(3:number_of_window_lengths-1),...
     0.5*(sum(estimated_avar(1:p-3,3:number_of_window_lengths-1,index_ic) + ...
              estimated_avar(2:p-2,3:number_of_window_lengths-1,index_ic),1)),'m','Linewidth',1.5)
xline(list_of_window_lengths(index_window),'g--','Linewidth',1.8)
legend('P','PI','Clegg PI','$W_{PI}$',['$m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],'Interpreter','latex','Location','best','FontSize',13)
set(gca,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
ylabel('Area of AVAR $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel('PI Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
%     ylim([1e3 1e5])
%     ylim([10^-1 10^4.5])
% ylim([1e2 10^4.5])
ylim([1e2 10^4])

%     index_window = find(list_of_window_lengths==windows_to_plot(2));
figure(12347)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(FOPDT_PItime,FOPDT_PIinput,'Color',[0.7 0.7 0.7],'Linewidth',7)
plot(FOPDT_PItime,plant_output(:,1,index_ic),'k','Linewidth',1.2)
plot(FOPDT_PItime,plant_output(:,number_of_window_lengths,index_ic),'r','Linewidth',1.2)
plot(FOPDT_PItime,plant_output(:,2,index_ic),'b:','Linewidth',1.2)
plot(FOPDT_PItime,plant_output(:,index_window,index_ic),'g--','Linewidth',1.2)
legend('Reference Input','Output @P','Output @PI','Output @Clegg PI',...
    ['Output @$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],...
    'Location','best','Interpreter','latex','Fontsize',13)
set(gca,'Fontsize',13)
ylabel('Amplitude $[Unit]$','Interpreter','latex','Fontsize',18)
xlabel('Time $[s]$','Interpreter','latex','Fontsize',18)
%     ylim([0 3.5])
xlim([5000 5200])
%%
figure(90000)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(FOPDT_PItime,plant_Terror(:,1,index_ic),'k','Linewidth',1.2)
plot(FOPDT_PItime,plant_Terror(:,number_of_window_lengths,index_ic),'r','Linewidth',1.2)
plot(FOPDT_PItime,plant_Terror(:,2,index_ic),'b:','Linewidth',1.2)
plot(FOPDT_PItime,plant_Terror(:,index_window,index_ic),'g--','Linewidth',1.2)
legend('P','PI','Clegg PI',...
    ['$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],...
    'Location','best','Interpreter','latex','Fontsize',13)
set(gca,'Fontsize',13)
ylabel('Tracking Error $[Unit]$','Interpreter','latex','Fontsize',18)
xlabel('Time $[s]$','Interpreter','latex','Fontsize',18)
xlim([5000 5200])

figure(90001)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(FOPDT_PItime,plant_error(:,1,index_ic),'k','Linewidth',1.2)
plot(FOPDT_PItime,plant_error(:,number_of_window_lengths,index_ic),'r','Linewidth',1.2)
plot(FOPDT_PItime,plant_error(:,2,index_ic),'b:','Linewidth',1.2)
plot(FOPDT_PItime,plant_error(:,index_window,index_ic),'g--','Linewidth',1.2)
legend('P','PI','Clegg PI',...
    ['$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],...
    'Location','best','Interpreter','latex','Fontsize',13)
set(gca,'Fontsize',13)
ylabel('True Error $[Unit]$','Interpreter','latex','Fontsize',18)
xlabel('Time $[s]$','Interpreter','latex','Fontsize',18)
xlim([5000 5200])