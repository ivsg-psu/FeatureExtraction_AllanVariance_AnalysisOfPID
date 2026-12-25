%%%%%%%%%%%%%%%%%%%%%%%%% script_AVAR_resetPI.m %%%%%%%%%%%%%%%%%%%%%%%%%%
%% Purpose:
%   The purpose of this script is to demonstrate FOPDT with P, PI, and
%   Windowed PI controllers. Here a windowed PI controller is made by
%   starting the simulation again after every window: the integral, and also
%   the plant output, start from the initial condition in each window.
%
% Author:  Satya Prasad
% Updated: 2025/04/19
%
% REVISION HISTORY:
% 2026_12_24 - Sean Brennan (drafted with Claude)
% - Defined time_period; the model needs it for every input type, so the
%   % script stopped at its first simulation
% - The random walk and PRBS inputs now reach the model; they were replaced
%   % by zeros
% - Zero noise, and white noise only, no longer stop the script, also with
%   % zero input
% - A window length of 0 (P controller) is run as one simulation
% - Plots show the windows that were simulated, each labeled by its own
%   % window length; before, a window that was not simulated was asked for
% - Header now names this file

%% Prepare the workspace
clearvars
close all
clc

rng('default')

%% Define inputs and other parameters
% '0': Zero input, '1': Random walk input, '2': Square input, '3': Sinusoid
% input, '4': PRBS input, '5': Step input
flag_input = 5;
% '0': Zero noise, '1': White noise, '2': White noise+Random walk
flag_noise = 2;

number_of_iterations = 100;
time_period = 30; % Period of the square and sinusoid inputs [second]
% Noise parameters
power_spectral_density  = 0.0004; % [unit^2 s]
random_walk_coefficient = 0.2; % [unit/sqrt(s)]

final_step    = 0.5; % Final value of the step response. Initial value is zero
list_of_ICs   = 0;%10.^(0:3:16)-1;
number_of_ICs = numel(list_of_ICs);

sampling_frequency   = 50; % [Hz]
sampling_interval    = 1/sampling_frequency; % [second]
number_of_time_steps = 2^14;

p = floor(log2(number_of_time_steps));
list_of_correlation_intervals = 2.^(0:p-3)'; % List of correlation intervals
list_of_correlation_time      = sampling_interval*list_of_correlation_intervals;

list_of_window_lengths   = [1e30]; % 0 for P controller and 1e30 for PI controller
number_of_window_lengths = numel(list_of_window_lengths);

target_points = [floor(number_of_time_steps/4), 2*floor(number_of_time_steps/4), ...
                 4*floor(number_of_time_steps/4)];
number_of_target_points = numel(target_points);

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
mat_plant_output = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
estimated_MSE   = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
% Reference input that the model used, for the plots
mat_reference_input = zeros(number_of_time_steps,number_of_window_lengths,number_of_ICs);
% AVAR of actual error
estimated_AVAR  = zeros(p-2,number_of_window_lengths,number_of_ICs);
% AVAR of tracking error
estimated_AVART = zeros(p-2,number_of_window_lengths,number_of_ICs);
for index_ic = 1:number_of_ICs
    initial_condition = list_of_ICs(index_ic)*ones(1,2);
    
    for index_iter = 1:number_of_iterations
        if 1==flag_input % Random walk as reference input
            random_walk = fcn_AVAR_generateRandomWalk(random_walk_coefficient,...
                sampling_frequency,number_of_time_steps); % Random walk
            reference_random_walk = random_walk - random_walk(1);
            reference_prbs        = zeros(number_of_time_steps,1);
        elseif 4==flag_input % PRBS as reference input
            coin_toss   = rand(number_of_time_steps,1)';
            flip_sign   = coin_toss>.95;
            total_flips = cumsum(flip_sign);
            reference_prbs        = mod(total_flips,2)'; % Desired trajectory to be tracked
            reference_random_walk = zeros(number_of_time_steps,1);
        else % The model makes the other inputs itself
            reference_random_walk = zeros(number_of_time_steps,1);
            reference_prbs        = zeros(number_of_time_steps,1);
        end % NOTE: END IF statement 'flag_input'
        
        if 0==flag_noise % Zero noise
            meas_white_noise = zeros(number_of_time_steps,1);
            meas_random_walk = zeros(number_of_time_steps,1);
        elseif 1==flag_noise % White noise
            white_noise = fcn_AVAR_generateWhiteNoise(power_spectral_density,...
                sampling_frequency,number_of_time_steps); % White noise
            meas_white_noise = white_noise;
            meas_random_walk = zeros(number_of_time_steps,1);
        elseif 2==flag_noise % White noise + Random walk
            white_noise = fcn_AVAR_generateWhiteNoise(power_spectral_density,...
                sampling_frequency,number_of_time_steps); % White noise
            random_walk = fcn_AVAR_generateRandomWalk(random_walk_coefficient,...
                sampling_frequency,number_of_time_steps); % Random walk
            meas_white_noise = white_noise;
            meas_random_walk = random_walk;
        end % NOTE: END IF statement 'flag_noise'
        
        for index_window = 1:number_of_window_lengths
            window_length = list_of_window_lengths(index_window);
            if 0==window_length % P Controller
                Kp = 0.9*tau/(A*td);%tau/(A*td);
                Ki = 0;
            else % Windowed PI or PI Controller
                Kp = 0.9*tau/(A*td);
                Ki = 0.3*Kp/td;
            end % NOTE: END IF statement '0==window_length'
            
            tracking_error = NaN(number_of_time_steps,1);
            plant_output   = NaN(number_of_time_steps,1);
            actual_error   = NaN(number_of_time_steps,1);
            used_reference = NaN(number_of_time_steps,1);
            if 0==window_length || 1e30==window_length % P or PI: one simulation
                steps_per_reset = number_of_time_steps;
            else % Windowed PI: one simulation per window
                steps_per_reset = window_length;
            end
            number_of_resets    = number_of_time_steps/steps_per_reset;
            simulation_duration = (steps_per_reset-1)*sampling_interval;
            reset_time_vector   = sampling_interval*(0:steps_per_reset-1)';

            for index_reset = 1:number_of_resets
                % Samples of the full signals that belong to this simulation
                rows = (index_reset-1)*steps_per_reset+1:index_reset*steps_per_reset;
                input_random_walk = timeseries(reference_random_walk(rows),reset_time_vector);
                input_prbs        = timeseries(reference_prbs(rows),reset_time_vector);
                measurement_noise = timeseries(meas_white_noise(rows)+meas_random_walk(rows)-...
                                               meas_random_walk(rows(1)),reset_time_vector);

                %% Run the simulation
                clear persistent
                sim('mdl_FOPDTwithPIcontrolNoiseInput',simulation_duration);
                tracking_error(rows) = FOPDT_PITerror;
                plant_output(rows)   = FOPDT_PIoutput;
                actual_error(rows)   = FOPDT_PIerror;
                used_reference(rows) = FOPDT_PIinput;
            end % NOTE: END FOR loop 'number_of_resets'
            
            %% Estimate MSE and AVAR
            estimated_MSE(:,index_window,index_ic) = estimated_MSE(:,index_window,index_ic) + ...
                actual_error.^2;
            if 1==index_iter
                mat_plant_output(:,index_window,index_ic) = plant_output;
                mat_reference_input(:,index_window,index_ic) = used_reference;
                estimated_AVAR(:,index_window,index_ic)   = ...
                    fcn_AVAR_favar([actual_error; 0],list_of_correlation_intervals);
                estimated_AVART(:,index_window,index_ic)  = ...
                    fcn_AVAR_favar([tracking_error; 0],list_of_correlation_intervals);
            end % NOTE: END IF statement '1==index_iter'
        end % NOTE: END FOR loop 'number_of_window_lengths'
    end % NOTE: END FOR loop 'number_of_iterations'
end % NOTE: END FOR loop 'number_of_ICs'
estimated_MSE = estimated_MSE/number_of_iterations;

%% Actual plant output
figure(01)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
for index_window = 1:number_of_window_lengths
    plot(time_vector,mat_plant_output(:,index_window,1))
end % NOTE: END FOR loop 'number_of_window_lengths'
set(gca,'FontSize',13)
ylabel('Output $[Unit]$','Interpreter','latex','FontSize',18)
xlabel('Time $[s]$','Interpreter','latex','FontSize',18)

%% MSE of P and PI controllers
% Each controller has the same color and label in all plots below
window_colors = fcn_INTERNAL_colorWindows(list_of_window_lengths);
window_labels = fcn_INTERNAL_labelWindows(list_of_window_lengths);

mag_lb    = min(estimated_MSE(:,:,1),[],'all');
mag_ub    = max(estimated_MSE(:,:,1),[],'all');
mag_range = mag_ub-mag_lb;
fig_handle = figure(02);
clf(fig_handle)
width = 540; height = 400; right = 100; bottom = 100;
set(fig_handle, 'position', [right, bottom, width, height])
axes_handle = axes(fig_handle);
hold(axes_handle,'on')
grid(axes_handle,'on')
for index_window = 1:number_of_window_lengths
    plot(axes_handle,time_samples,estimated_MSE(:,index_window,1),...
        'Color',window_colors(index_window,:),'DisplayName',window_labels{index_window})
end % NOTE: END FOR loop 'number_of_window_lengths'
legend(axes_handle,'Interpreter','latex','Location','best','FontSize',13)
set(axes_handle,'XScale','log','FontSize',13)
ylabel(axes_handle,'Mean Squared Error $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel(axes_handle,'$[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
xlim(axes_handle,[time_samples(1) time_samples(end)])
if 0<mag_range % It is 0 with zero input and zero noise
    ylim(axes_handle,[mag_lb-0.1*mag_range mag_ub+0.1*mag_range])
end

fig_handle = figure(1002);
clf(fig_handle)
width = 540; height = 400; right = 100; bottom = 100;
set(fig_handle, 'position', [right, bottom, width, height])
axes_handle = axes(fig_handle);
hold(axes_handle,'on')
grid(axes_handle,'on')
for index_window = 1:number_of_window_lengths % 'T' marks the tracking error
    plot(axes_handle,list_of_correlation_intervals,estimated_AVAR(:,index_window,1),...
        'Color',window_colors(index_window,:),'DisplayName',window_labels{index_window})
    plot(axes_handle,list_of_correlation_intervals,estimated_AVART(:,index_window,1),'--',...
        'Color',window_colors(index_window,:),'DisplayName',[window_labels{index_window} ' T'])
end % NOTE: END FOR loop 'number_of_window_lengths'
legend(axes_handle,'Interpreter','latex','Location','best','FontSize',13)
set(axes_handle,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
ylabel(axes_handle,'Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel(axes_handle,'Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)

%% Area under the AVAR curve of error for P, Windowed PI, and PI controllers
% default_color_map = jet(256);
% custom_color_map  = default_color_map(1:floor(256/number_of_window_lengths):256,:);
% legend_cell       = cell(number_of_window_lengths,1);
% jf = java.text.DecimalFormat; % To add comma to numbers
% for index_ic = 1:number_of_ICs
%     figure(1+index_ic)
%     clf
%     width = 1056.2+25; height = 400; right = 100; bottom = 100;
%     set(gcf, 'position', [right, bottom, width, height])
%     subplot(1,2,1)
%     axis_position = [75/width, 0.1567, 415.6/width, 0.7683];
%     hold on
%     grid on
%     for i = 1:number_of_window_lengths
%         if i==1
%             plot(list_of_correlation_intervals,estimated_AVAR(:,i,index_ic),'--',...
%             'Color',custom_color_map(i,:),'Linewidth',1.2)
%             legend_cell{i} = 'P';
%         elseif i==number_of_window_lengths
%             plot(list_of_correlation_intervals,estimated_AVAR(:,i,index_ic),'--',...
%             'Color',custom_color_map(i,:),'Linewidth',1.2)
%             legend_cell{i} = 'PI';
%         else
%             plot(list_of_correlation_intervals,estimated_AVAR(:,i,index_ic),...
%             'Color',custom_color_map(i,:),'Linewidth',1.2)
%             legend_cell{i} = ['$m_{i} =$ ' char(jf.format(list_of_window_lengths(i)))];
%         end % NOTE: END IF statement
%     end % NOTE: END FOR loop 'number_of_window_lengths'
%     legend(legend_cell,'NumColumns',3,'Location','best','Interpreter','latex','FontSize',13)
%     set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
%     ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
%     xlabel('Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
%     title('$(a)$','Interpreter','latex','FontSize',18)
%     
%     subplot(1,2,2)
%     axis_position = [(75+100+415.584)/width, 0.1567, 415.6/width, 0.7683];
%     hold on
%     grid on
%     yline(0.5*(sum(estimated_AVAR(1:p-3,1,index_ic) + ...
%                    estimated_AVAR(2:p-2,1,index_ic))),'b','Linewidth',1.2);
%     yline(0.5*(sum(estimated_AVAR(1:p-3,number_of_window_lengths,index_ic) + ...
%                    estimated_AVAR(2:p-2,number_of_window_lengths,index_ic))),'g','Linewidth',1.2);
%     plot(list_of_window_lengths(2:end-1),...
%          0.5*(sum(estimated_AVAR(1:p-3,2:number_of_window_lengths-1,index_ic) + ...
%                   estimated_AVAR(2:p-2,2:number_of_window_lengths-1,index_ic),1)),'m','Linewidth',1.2)
%     legend('P','PI','Windowed PI','Interpreter','latex','Location','best','FontSize',13)
%     set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
%     ylabel('Area of AVAR $[Unit^2]$','Interpreter','latex','FontSize',18)
%     xlabel('Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
%     title('$(b)$','Interpreter','latex','FontSize',18)
% end % NOTE: END FOR loop 'number_of_ICs'
% 
% %% MSE of P, Windowed PI, and PI controllers
% figure(2+number_of_ICs)
% clf
% width = 1469.3; height = 400; right = 20; bottom = 100;
% set(gcf, 'position', [right, bottom, width, height])
% for i = 1:numel(target_points)
%     axis_position = [(75+(i-1)*(55+415.584))/width, 0.1567, 415.6/width, 0.7683];
%     subplot(1,3,i)
%     hold on
%     grid on
%     yline(estimated_MSE(target_points(i),1,1),'b','Linewidth',1.2);
%     yline(estimated_MSE(target_points(i),number_of_window_lengths,1),'g','Linewidth',1.2);
%     plot(list_of_window_lengths(2:end-1),...
%          estimated_MSE(target_points(i),2:number_of_window_lengths-1,1),'m','Linewidth',1.2)
%     if i==1
%         legend('P','PI','Windowed PI','Interpreter','latex','Location','best','FontSize',13)
%         set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'FontSize',13)
%         ylabel('Mean Squared Error $[Unit^2]$','Interpreter','latex','FontSize',18)
%     else
%         set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'FontSize',13)
%     end
%     xlabel('Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
%     title(['$k =$ ' char(jf.format(target_points(i)-1))],'Interpreter','latex','FontSize',18)
%     if 1==flag_input && 1==flag_noise
%         if 0.04==power_spectral_density
%             ylim([0.06 0.16])
%         elseif 0.0004==power_spectral_density && 0.02==random_walk_coefficient
%             ylim([0 0.08])
%         end
%     elseif 0==flag_input && 2==flag_noise
%         if 0.0004==power_spectral_density && 0.002==random_walk_coefficient
%             ylim([0.0035 0.024])
%         elseif 0.0004==power_spectral_density && 0.02==random_walk_coefficient
%             ylim([0.3 2.3])
%         end
%     end
% end % NOTE: END FOR loop 'numel(target_points)'
% 
% %% Area under the AVAR curve of error for P, Windowed PI, and PI controllers
% windows_to_plot = [0, 2.^(0:3:p-3), 1e30];
% number_of_windows_to_plot = numel(windows_to_plot);
% default_color_map = jet(256);
% custom_color_map  = {'b','#FF8800','c','#8000FF','m','g'};%{'g','y','m','#FF8800','b'};
% legend_cell       = cell(number_of_windows_to_plot,1);
% jf = java.text.DecimalFormat; % To add comma to numbers
% for index_ic = 1:number_of_ICs
%     figure(2+number_of_ICs+index_ic)
%     clf
%     width = 1056.2+25; height = 400; right = 100; bottom = 100;
%     set(gcf, 'position', [right, bottom, width, height])
%     subplot(1,2,1)
%     axis_position = [75/width, 0.1567, 415.6/width, 0.7683];
%     hold on
%     grid on
%     for i = 1:number_of_windows_to_plot
%         index_window = find(list_of_window_lengths==windows_to_plot(i));
%         if 1==mod(i,2)
%             line_style = "--";
%         elseif 0==mod(i,2)
%             line_style = "-";
%         end % NOTE: END IF statement
%         
%         if index_window==1
%             plot(list_of_correlation_intervals,estimated_AVAR(:,index_window,index_ic),...
%                 line_style,'Color','k','Linewidth',1.8)
%             legend_cell{i} = 'P';
%         elseif index_window==number_of_window_lengths
%             plot(list_of_correlation_intervals,estimated_AVAR(:,index_window,index_ic),...
%                 line_style,'Color','r','Linewidth',1.8)
%             legend_cell{i} = 'PI';
%         else
%             plot(list_of_correlation_intervals,estimated_AVAR(:,index_window,index_ic),...
%                 line_style,'Color',custom_color_map{i-1},'Linewidth',1.2)
%             legend_cell{i} = ['$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))];
%         end % NOTE: END IF statement
%     end % NOTE: END FOR loop 'number_of_window_lengths'
%     legend(legend_cell,'NumColumns',3,'Location','best','Interpreter','latex','FontSize',13)
%     set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
%     ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
%     xlabel('Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
%     title('$(a)$','Interpreter','latex','FontSize',18)
% %     ylim([1e-7 1e-2])
%     
%     subplot(1,2,2)
%     axis_position = [(75+100+415.584)/width, 0.1567, 415.6/width, 0.7683];
%     hold on
%     grid on
%     yline(0.5*(sum(estimated_AVAR(1:p-3,1,index_ic) + ...
%                    estimated_AVAR(2:p-2,1,index_ic))),'k--','Linewidth',1.5);
%     yline(0.5*(sum(estimated_AVAR(1:p-3,number_of_window_lengths,index_ic) + ...
%                    estimated_AVAR(2:p-2,number_of_window_lengths,index_ic))),'r--','Linewidth',1.5);
%     plot(list_of_window_lengths(2:end-1),...
%          0.5*(sum(estimated_AVAR(1:p-3,2:number_of_window_lengths-1,index_ic) + ...
%                   estimated_AVAR(2:p-2,2:number_of_window_lengths-1,index_ic),1)),'g','Linewidth',1.5)
%     legend('P','PI','Windowed PI','Interpreter','latex','Location','best','FontSize',13)
%     set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'FontSize',13)
%     ylabel('Area of AVAR $[Unit^2]$','Interpreter','latex','FontSize',18)
%     xlabel('Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
%     title('$(b)$','Interpreter','latex','FontSize',18)
% %     ylim([2e-3 6e-3])
% %     ylim([0 0.3])
% %     if 1==flag_input && 1==flag_noise
% %         if 0.04==power_spectral_density
% %             ylim([0.06 0.16])
% %         elseif 0.0004==power_spectral_density && 0.02==random_walk_coefficient
% %             ylim([0.002 0.006])
% %         end
% %     elseif 0==flag_input && 2==flag_noise
% %         if 0.0004==power_spectral_density && 0.002==random_walk_coefficient
% %             ylim([0.0015 0.0035])
% %         elseif 0.0004==power_spectral_density && 0.02==random_walk_coefficient
% %             ylim([0.06 0.12])
% %         end
% %     end
% end % NOTE: END FOR loop 'number_of_ICs'
% 
% %% Compare output of P, PI, and Windowed PI
% index_window = 9;
% index_ic = 1;
% yLim_min   = min([FOPDT_PIinput, plant_output],[],'all');
% yLim_max   = max([FOPDT_PIinput, plant_output],[],'all');
% yLim_Range = 0.1*(yLim_max-yLim_min);
% figure(3+2*number_of_ICs)
% clf
% width = 540; height = 400; right = 100; bottom = 100;
% set(gcf, 'position', [right, bottom, width, height])
% hold on
% grid on
% plot(FOPDT_PItime,FOPDT_PIinput,'Color',[0.7 0.7 0.7],'Linewidth',2)
% plot(FOPDT_PItime,plant_output(:,1,index_ic),'k','Linewidth',1.2)
% plot(FOPDT_PItime,plant_output(:,number_of_window_lengths,index_ic),'r','Linewidth',1.2)
% plot(FOPDT_PItime,plant_output(:,index_window,index_ic),'g','Linewidth',1.2)
% legend('Reference Input','Output @P','Output @PI',...
%     ['Output @$m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],...
%     'Location','best','Interpreter','latex','Fontsize',13)
% set(gca,'Fontsize',13)
% ylabel('Amplitude $[Unit]$','Interpreter','latex','Fontsize',18)
% xlabel('Time $[s]$','Interpreter','latex','Fontsize',18)
% % ylim([yLim_min-yLim_Range yLim_max+yLim_Range])
% xlim([2500 2550])

%% Area under the AVAR curve of error for P, Windowed PI, and PI controllers
% Every simulated window is shown; the last window's reference input is drawn
is_P_window  = 0==list_of_window_lengths;
is_PI_window = 1e30==list_of_window_lengths;
is_windowed  = ~is_P_window & ~is_PI_window;
area_of_AVAR = 0.5*sum(estimated_AVAR(1:p-3,:,:)+estimated_AVAR(2:p-2,:,:),1);
for index_ic = 1:number_of_ICs
    fig_handle = figure(3+2*number_of_ICs+index_ic);
    clf(fig_handle)
    width = 1501.8+42.5; height = 400; right = 100; bottom = 100;
    set(fig_handle, 'position', [right, bottom, width, height])

    axes_handle = subplot(1,3,1,'Parent',fig_handle);
    axis_position = [85/width, 0.1567, 415.6/width, 0.7683];
    hold(axes_handle,'on')
    grid(axes_handle,'on')
    for index_window = 1:number_of_window_lengths
        plot(axes_handle,list_of_correlation_intervals,estimated_AVAR(:,index_window,index_ic),...
            'Color',window_colors(index_window,:),'Linewidth',1.5,...
            'DisplayName',window_labels{index_window})
    end % NOTE: END FOR loop 'number_of_window_lengths'
    legend(axes_handle,'Location','best','Interpreter','latex','FontSize',13)
    set(axes_handle,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
    ylabel(axes_handle,'Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel(axes_handle,'Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
    title(axes_handle,'$(a)$','Interpreter','latex','FontSize',18)

    axes_handle = subplot(1,3,2,'Parent',fig_handle);
    axis_position = [(85+85+415.584)/width, 0.1567, 415.6/width, 0.7683];
    hold(axes_handle,'on')
    grid(axes_handle,'on')
    if any(is_P_window)
        yline(axes_handle,area_of_AVAR(1,is_P_window,index_ic),'k--','Linewidth',1.5,'DisplayName','P');
    end
    if any(is_PI_window)
        yline(axes_handle,area_of_AVAR(1,is_PI_window,index_ic),'r--','Linewidth',1.5,'DisplayName','PI');
    end
    if any(is_windowed)
        plot(axes_handle,list_of_window_lengths(is_windowed),area_of_AVAR(1,is_windowed,index_ic),...
            'g.-','Linewidth',1.5,'MarkerSize',15,'DisplayName','Windowed PI')
    end
    legend(axes_handle,'Interpreter','latex','Location','best','FontSize',13)
    set(axes_handle,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'FontSize',13)
    ylabel(axes_handle,'Area of AVAR $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel(axes_handle,'Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
    title(axes_handle,'$(b)$','Interpreter','latex','FontSize',18)

    axes_handle = subplot(1,3,3,'Parent',fig_handle);
    axis_position = [(85+2*(85+415.584))/width, 0.1567, 415.6/width, 0.7683];
    hold(axes_handle,'on')
    grid(axes_handle,'on')
    plot(axes_handle,time_vector,mat_reference_input(:,end,index_ic),...
        'Color',[0.7 0.7 0.7],'Linewidth',2,'DisplayName','Reference Input')
    for index_window = 1:number_of_window_lengths
        plot(axes_handle,time_vector,mat_plant_output(:,index_window,index_ic),...
            'Color',window_colors(index_window,:),'Linewidth',1.2,...
            'DisplayName',['Output @' window_labels{index_window}])
    end % NOTE: END FOR loop 'number_of_window_lengths'
    legend(axes_handle,'Location','best','Interpreter','latex','Fontsize',13)
    set(axes_handle,'Position',axis_position,'Fontsize',13)
    ylabel(axes_handle,'Amplitude $[Unit]$','Interpreter','latex','Fontsize',18)
    xlabel(axes_handle,'Time $[s]$','Interpreter','latex','Fontsize',18)
    title(axes_handle,'$(c)$','Interpreter','latex','FontSize',18)
end % NOTE: END FOR loop 'number_of_ICs'

%% Functions follow
function window_labels = fcn_INTERNAL_labelWindows(list_of_window_lengths)
% Legend text of each window length: 0 is P, 1e30 is PI, others are windowed
jf = java.text.DecimalFormat; % To add comma to numbers
window_labels = cell(numel(list_of_window_lengths),1);
for index_window = 1:numel(list_of_window_lengths)
    if 0==list_of_window_lengths(index_window)
        window_labels{index_window} = 'P';
    elseif 1e30==list_of_window_lengths(index_window)
        window_labels{index_window} = 'PI';
    else
        window_labels{index_window} = ...
            ['$W_{PI}, m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))];
    end % NOTE: END IF statement
end % NOTE: END FOR loop 'list_of_window_lengths'
end % Ends fcn_INTERNAL_labelWindows

function window_colors = fcn_INTERNAL_colorWindows(list_of_window_lengths)
% Line color of each window length: P is black, PI is red, others differ
window_colors = lines(numel(list_of_window_lengths));
window_colors(0==list_of_window_lengths,:)    = repmat([0 0 0],sum(0==list_of_window_lengths),1);
window_colors(1e30==list_of_window_lengths,:) = repmat([1 0 0],sum(1e30==list_of_window_lengths),1);
end % Ends fcn_INTERNAL_colorWindows