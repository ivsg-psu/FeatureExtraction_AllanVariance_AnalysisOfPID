%%%%%%%%%%%%%%%%%%%% script_AVAR_plotErrorAndOutput.m %%%%%%%%%%%%%%%%%%%%%
%% Purpose:
%   Plots the true error and the plant output of the P and PI controllers for
%   the first 40 seconds. It uses the results that
%   script_comparePandWindowedPIcontrollers_v3 leaves in the workspace, so
%   run that script first.
%
% REVISION HISTORY:
% 2026_12_25 - Sean Brennan (drafted with Claude)
% - Renamed from Untitled.m, and wrote this header
% - The right plot shows the plant output; it was labeled as the integral of
%   % the true error

figure(12345)
clf
width = 1056.2+25; height = 400; right = 100; bottom = 100;
set(gcf, 'position', [right, bottom, width, height])
subplot(1,2,1)
axis_position = [75/width, 0.1567, 415.6/width, 0.7683];
hold on
grid on
plot(time_vector,plant_error(:,1,1),'k','LineWidth',1.2)
plot(time_vector,plant_error(:,number_of_window_lengths,1),'r','LineWidth',1.2)
legend('P','PI','Location','best','Interpreter','latex','FontSize',13)
set(gca,'Position',axis_position,'FontSize',13)
ylabel('True Error $[Unit]$','Interpreter','latex','FontSize',18)
xlabel('Time $[s]$','Interpreter','latex','FontSize',18)
title('$(a)$','Interpreter','latex','FontSize',18)
% xlim([time_vector(1) time_vector(end)])
xlim([0 40])

subplot(1,2,2)
axis_position = [(75+100+415.584)/width, 0.1567, 415.6/width, 0.7683];
hold on
grid on
plot(time_vector,plant_output(:,1,1),'k','LineWidth',1.2)
plot(time_vector,plant_output(:,number_of_window_lengths,1),'r','LineWidth',1.2)
set(gca,'Position',axis_position,'FontSize',13)
ylabel('Output $[Unit]$','Interpreter','latex','FontSize',18)
xlabel('Time $[s]$','Interpreter','latex','FontSize',18)
title('$(b)$','Interpreter','latex','FontSize',18)
% xlim([time_vector(1) time_vector(end)])
xlim([0 40])
