%%%%%%%%%%%%%%%% script_comparePandWindowedPIcontrollers.m %%%%%%%%%%%%%%%%
%% Purpose:
%   The purpose of this script is to demonstrate FOPDT with P, PI, and 
%   Windowed PI controllers.
%
% Author:  Satya Prasad
% Updated: 2025/04/19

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
            random_walk = random_walk - random_walk(1);
            input_random_walk = timeseries(random_walk,time_vector);
            input_prbs        = timeseries(zeros(number_of_time_steps,1),time_vector);
        elseif 4==flag_input % PRBS as reference input
            coin_toss   = rand(number_of_time_steps,1)';
            flip_sign   = coin_toss>.95;
            total_flips = cumsum(flip_sign);
            reference_input = mod(total_flips,2)'; % Desired trajectory to be tracked
            input_prbs        = timeseries(reference_input,time_vector);
            input_random_walk = timeseries(zeros(number_of_time_steps,1),time_vector);
        else
            input_random_walk = timeseries(zeros(number_of_time_steps,1),time_vector);
            input_prbs        = timeseries(zeros(number_of_time_steps,1),time_vector);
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
            if window_length==1e30
                number_of_resets    = 1;
                simulation_duration = (number_of_time_steps-1)*sampling_interval;
                time_vector = sampling_interval*(0:number_of_time_steps-1)';
            else
                number_of_resets    = number_of_time_steps/window_length;
                simulation_duration = (window_length-1)*sampling_interval;
                time_vector = sampling_interval*(0:window_length-1)';
            end
            
            for index_reset = 1:number_of_resets
                if window_length==1e30
                    input_random_walk = timeseries(zeros(number_of_time_steps,1),time_vector);
                    input_prbs        = timeseries(zeros(number_of_time_steps,1),time_vector);
                    measurement_noise = timeseries(white_noise+random_walk-random_walk(1),time_vector);
                else
                    input_random_walk = timeseries(zeros(window_length,1),time_vector);
                    input_prbs        = timeseries(zeros(window_length,1),time_vector);
                    measurement_noise = ...
                        timeseries(white_noise((index_reset-1)*window_length+1:index_reset*window_length)+...
                                   random_walk((index_reset-1)*window_length+1:index_reset*window_length)-...
                                   random_walk((index_reset-1)*window_length+1),...
                                   time_vector);
                end
                
                %% Run the simulation
                clear persistent
                sim('mdl_FOPDTwithPIcontrolNoiseInput',simulation_duration);
                if window_length==1e30
                    tracking_error = FOPDT_PITerror;
                    plant_output   = FOPDT_PIoutput;
                    actual_error   = FOPDT_PIerror;
                else
                    tracking_error((index_reset-1)*window_length+1:index_reset*window_length) = FOPDT_PITerror;
                    plant_output((index_reset-1)*window_length+1:index_reset*window_length)   = FOPDT_PIoutput;
                    actual_error((index_reset-1)*window_length+1:index_reset*window_length)   = FOPDT_PIerror;
                end
            end % NOTE: END FOR loop 'number_of_resets'
            
            %% Estimate MSE and AVAR
            estimated_MSE(:,index_window,index_ic) = estimated_MSE(:,index_window,index_ic) + ...
                actual_error.^2;
            if 1==index_iter
                mat_plant_output(:,index_window,index_ic) = plant_output;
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
mag_lb    = min(estimated_MSE(:,[1,number_of_window_lengths],1),[],'all');
mag_ub    = max(estimated_MSE(:,[1,number_of_window_lengths],1),[],'all');
mag_range = mag_ub-mag_lb;
figure(02)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(time_samples,estimated_MSE(:,1,1),'g')
plot(time_samples,estimated_MSE(:,number_of_window_lengths,1),'r')
legend('P','PI','Interpreter','latex','Location','best','FontSize',13)
set(gca,'XScale','log','FontSize',13)
ylabel('Mean Squared Error $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel('$[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
xlim([time_samples(1) time_samples(end)])
ylim([mag_lb-0.1*mag_range mag_ub+0.1*mag_range])

figure(1002)
clf
width = 540; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
hold on
grid on
plot(list_of_correlation_intervals,estimated_AVAR(:,1,1),'b')
plot(list_of_correlation_intervals,estimated_AVART(:,1,1),'g')
plot(list_of_correlation_intervals,estimated_AVAR(:,number_of_window_lengths,1),'r--')
plot(list_of_correlation_intervals,estimated_AVART(:,number_of_window_lengths,1),'k--')
legend('P','P T','PI','PI T','Interpreter','latex','Location','best','FontSize',13)
set(gca,'XScale','log','Xtick',[1e0 1e2 1e4],'YScale','log','FontSize',13)
ylabel('Allan Variance $[Unit^2]$','Interpreter','latex','FontSize',18)
xlabel('Correlation Interval $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)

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
windows_to_plot = [4, 1e30];
number_of_windows_to_plot = numel(windows_to_plot);
default_color_map = jet(256);
custom_color_map  = {'b','#FF8800','c','#8000FF','m','g'};%{'g','y','m','#FF8800','b'};
legend_cell       = cell(number_of_windows_to_plot,1);
jf = java.text.DecimalFormat; % To add comma to numbers
for index_ic = 1:number_of_ICs
    figure(3+2*number_of_ICs+index_ic)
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
            plot(list_of_correlation_intervals,estimated_AVAR(:,index_window,index_ic),...
                line_style,'Color','k','Linewidth',1.8)
            legend_cell{i} = 'P';
        elseif index_window==number_of_window_lengths
            plot(list_of_correlation_intervals,estimated_AVAR(:,index_window,index_ic),...
                line_style,'Color','r','Linewidth',1.8)
            legend_cell{i} = 'PI';
        else
            plot(list_of_correlation_intervals,estimated_AVAR(:,index_window,index_ic),...
                line_style,'Color',custom_color_map{i-1},'Linewidth',1.2)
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
    yline(0.5*(sum(estimated_AVAR(1:p-3,1,index_ic) + ...
                   estimated_AVAR(2:p-2,1,index_ic))),'k--','Linewidth',1.5);
    yline(0.5*(sum(estimated_AVAR(1:p-3,number_of_window_lengths,index_ic) + ...
                   estimated_AVAR(2:p-2,number_of_window_lengths,index_ic))),'r--','Linewidth',1.5);
    plot(list_of_window_lengths(2:end-1),...
         0.5*(sum(estimated_AVAR(1:p-3,2:number_of_window_lengths-1,index_ic) + ...
                  estimated_AVAR(2:p-2,2:number_of_window_lengths-1,index_ic),1)),'g','Linewidth',1.5)
    legend('P','PI','Windowed PI','Interpreter','latex','Location','best','FontSize',13)
    set(gca,'Position',axis_position,'XScale','log','Xtick',[1e0 1e2 1e4],'FontSize',13)
    ylabel('Area of AVAR $[Unit^2]$','Interpreter','latex','FontSize',18)
    xlabel('Integral Window $[Number \: of \: Samples]$','Interpreter','latex','FontSize',18)
    title('$(b)$','Interpreter','latex','FontSize',18)
%     ylim([2e-3 6e-3])
%     ylim([0 0.3])

    index_window = 1;
%     yLim_min   = min([FOPDT_PIinput, plant_output],[],'all');
%     yLim_max   = max([FOPDT_PIinput, plant_output],[],'all');
%     yLim_Range = 0.1*(yLim_max-yLim_min);
    axis_position = [(85+2*(85+415.584))/width, 0.1567, 415.6/width, 0.7683];
    subplot(1,3,3)
    hold on
    grid on
    plot(FOPDT_PItime,FOPDT_PIinput,'Color',[0.7 0.7 0.7],'Linewidth',2)
    plot(FOPDT_PItime,mat_plant_output(:,1,index_ic),'k','Linewidth',1.2)
    plot(FOPDT_PItime,mat_plant_output(:,number_of_window_lengths,index_ic),'r','Linewidth',1.2)
    plot(FOPDT_PItime,mat_plant_output(:,index_window,index_ic),'g','Linewidth',1.2)
    legend('Reference Input','Output @P','Output @PI',...
        ['Output @$m_{i} =$ ' char(jf.format(list_of_window_lengths(index_window)))],...
        'Location','best','Interpreter','latex','Fontsize',13)
    set(gca,'Position',axis_position,'Fontsize',13)
    ylabel('Amplitude $[Unit]$','Interpreter','latex','Fontsize',18)
    xlabel('Time $[s]$','Interpreter','latex','Fontsize',18)
    title('$(c)$','Interpreter','latex','FontSize',18)
    % ylim([yLim_min-yLim_Range yLim_max+yLim_Range])
    % xlim([2500 2550])
end % NOTE: END FOR loop 'number_of_ICs'