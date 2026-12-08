%% PART A: Modeling, State Space, and Resonance -- TMD for a Tall Building
% MAE 3260 Final Group Work (Student A)
% Models a skyscraper's first sway mode with a pendulum tuned mass damper
% (inspired by the Taipei 101 damper) and compares the bare building with
% the building + passive pendulum TMD (Den Hartog tuning).
%
% PART B (Student B) is in TMD_PartB.m, which runs this file first.
%
% Uses CORE MATLAB ONLY (no Control System Toolbox needed). Frequency
% responses, eigenvalue/mode tables and simulations are computed with
% small helper functions at the bottom of each file.
% Figures are saved as PNGs in a "figures" folder next to this file.

clear; close all; clc; format compact;
set(0,'defaultLineLineWidth',2)
set(0,'defaultAxesFontSize',13)
set(0,'defaultTextFontSize',13)
% Save figures in a 'figures' folder next to this .m file (absolute path,
% so it works no matter what MATLAB's current folder is).
figDir = fullfile(fileparts(mfilename('fullpath')),'figures');
[ok,~] = mkdir(figDir);
if ~ok   % script folder not writable -> fall back to a temp folder
    figDir = fullfile(tempdir,'TMD_figures'); mkdir(figDir);
end
fprintf('Saving figures to: %s\n\n',figDir);

%% Given / assumed parameters
% REPRESENTATIVE values -- replace with cited numbers for your report.
% Building first-mode period and damping are typical for a ~500 m tower;
% the damper mass is the publicized Taipei 101 value (verify + cite).
g    = 9.81;          % gravity [m/s^2]
T1   = 7.0;           % building first-mode period [s]       (assumed)
zeta1= 0.01;          % building structural damping ratio [-] (assumed, 1%)
m2   = 660e3;         % TMD (pendulum) mass [kg]              (cite source)
mu   = 0.02;          % mass ratio m2/m1 [-]                  (assumed)

m1 = m2/mu;                   % building modal (effective) mass [kg]
w1 = 2*pi/T1;                 % building natural frequency [rad/s]
k1 = m1*w1^2;                 % building modal stiffness [N/m]
c1 = 2*zeta1*m1*w1;           % building modal damping [N s/m]

%% Den Hartog optimal tuning of the pendulum
% Optimal frequency ratio and damping ratio for a TMD on a lightly damped
% structure under harmonic forcing:
%    f_opt    = w2/w1 = 1/(1+mu)
%    zeta_opt = sqrt( 3 mu / (8 (1+mu)^3) )
% For a simple pendulum, w2 = sqrt(g/L), so the tuning sets the length L.
f_opt    = 1/(1+mu);
zeta_opt = sqrt(3*mu/(8*(1+mu)^3));
w2 = f_opt*w1;                % pendulum natural frequency [rad/s]
L  = g/w2^2;                  % required pendulum length [m]
c2 = 2*zeta_opt*m2*w2;        % TMD damper (horizontal dashpot) [N s/m]
k2 = m2*g/L;                  % equivalent linear pendulum stiffness [N/m]
fprintf('Building: m1 = %.3g kg, k1 = %.3g N/m, w1 = %.3f rad/s\n',m1,k1,w1);
fprintf('Den Hartog: f_opt = %.4f, zeta_opt = %.4f\n',f_opt,zeta_opt);
fprintf('Pendulum: L = %.2f m, c2 = %.3g N s/m, k2 = %.3g N/m\n\n',L,c2,k2);

%% Nonlinear equations of motion (Lagrange)
% Generalized coordinates: x1 = building sway [m], th = pendulum angle [rad]
% Pendulum bob position: (x1 + L sin th, -L cos th)
% Inputs: Fw = wind force on the building [N]
%         u  = actuator force between building and bob (horizontal) [N]
%
%  (m1+m2) x1'' + m2 L (th'' cos th - th'^2 sin th) + c1 x1' + k1 x1 = Fw
%  m2 L x1'' cos th + m2 L^2 th'' + m2 g L sin th
%                                = -c2 L^2 th' cos^2 th + u L cos th
%
% (Coded in tmdNonlinear in TMD_PartB.m for the nonlinear check.)

%% Linearization about th = 0 (sin th ~ th, cos th ~ 1, th'^2 ~ 0)
%  M q'' + C q' + K q = Bf [Fw; u],   q = [x1; th]
M0 = [m1+m2,  m2*L;
      m2*L,   m2*L^2];
C0 = diag([c1, c2*L^2]);
K0 = diag([k1, m2*g*L]);
Bf = [1 0;
      0 L];

%% State space: x = [x1; th; x1dot; thdot],  inputs = [Fw; u]
A = [zeros(2)     eye(2);
     -M0\K0      -M0\C0]
B = [zeros(2,2);
      M0\Bf]
% Outputs: building sway [m], pendulum sway L*th [m], building accel [m/s^2]
C = [1 0 0 0;
     0 L 0 0;
     A(3,:)];
D = [0 0;
     0 0;
     B(3,:)];

% Bare building (no damper), for comparison. x = [x1; x1dot]
A1 = [0 1; -k1/m1 -c1/m1];
B1 = [0; 1/m1];
C1 = [1 0; A1(2,:)];          % outputs: sway, acceleration
D1 = [0; B1(2)];

%% Modes: eigenvalues, natural frequencies, damping ratios
disp('--- Bare building ---');            printModes(A1);
disp('--- Building + passive TMD ---');   printModes(A);

pBare = eig(A1); pTMD = eig(A);
fig = figure('Name','Poles');
plot(real(pBare),imag(pBare),'bx','MarkerSize',12,'LineWidth',2); hold on
plot(real(pTMD), imag(pTMD), 'rx','MarkerSize',12,'LineWidth',2); grid on
xlim([-0.1 0.02]); plot([0 0],ylim,'k:','HandleVisibility','off')
xlabel('Real part [1/s]'); ylabel('Imaginary part [rad/s]')
legend('Bare building','Building + TMD','Location','west')
title('Pole locations')
saveFig(fig,figDir,'A1_poles');

%% Frequency response (resonance)
% Plot the dynamic amplification factor |X1/(Fw/k1)| vs frequency ratio
% w/w1, i.e. building sway relative to its static deflection.
wr = linspace(0.5,1.5,2000);             % frequency ratio w/w1
w  = wr*w1;                              % [rad/s]
magBare = abs(freqResp(A1,B1,[1 0],0,w))*k1;
magTMD  = abs(freqResp(A,B(:,1),[1 0 0 0],0,w))*k1;

fprintf('\nPeak amplification, bare building : %6.2f\n',max(magBare));
fprintf('Peak amplification, with TMD      : %6.2f\n',max(magTMD));
fprintf('Peak reduction                    : %6.1f dB\n',...
        20*log10(max(magBare)/max(magTMD)));

fig = figure('Name','Resonance');
plot(wr,magBare,'b',wr,magTMD,'r'); grid on
xlabel('\omega / \omega_1'); ylabel('|X_1| / (F_w/k_1)')
legend('Bare building','Building + passive TMD')
title('Dynamic amplification of building sway')
saveFig(fig,figDir,'A2_resonance_linear');

% Bode plot (magnitude in dB, phase in degrees) over a wider range
wb = logspace(log10(0.3*w1),log10(3*w1),2000);
Hb = freqResp(A1,B1,[1 0],0,wb);
Ht = freqResp(A,B(:,1),[1 0 0 0],0,wb);
fig = figure('Name','Bode','Position',[100 100 700 600]);
subplot(211)
semilogx(wb,20*log10(abs(Hb)),'b',wb,20*log10(abs(Ht)),'r'); grid on
ylabel('Magnitude [dB re 1 m/N]')
title('Bode plot: wind force \rightarrow building sway')
legend('Bare building','Building + passive TMD','Location','southwest')
subplot(212)
semilogx(wb,unwrap(angle(Hb))*180/pi,'b',wb,unwrap(angle(Ht))*180/pi,'r'); grid on
ylabel('Phase [deg]'); xlabel('Frequency [rad/s]')
saveFig(fig,figDir,'A3_bode');

%% Effect of TMD tuning (sensitivity study)
% What happens if the pendulum is the wrong length (mistuned)?
fig = figure('Name','Tuning'); hold on; grid on
tuneRatios = [0.90 1.00 1.10];          % fraction of the optimal frequency
for r = tuneRatios
    Lr  = g/(r*w2)^2;
    M0r = [m1+m2 m2*Lr; m2*Lr m2*Lr^2];
    Ar  = [zeros(2) eye(2); -M0r\diag([k1 m2*g*Lr]) -M0r\diag([c1 c2*Lr^2])];
    Br  = [zeros(2,1); M0r\[1;0]];
    magr = abs(freqResp(Ar,Br,[1 0 0 0],0,w))*k1;
    plot(wr,magr,'DisplayName',sprintf('\\omega_2 = %.2f \\omega_{2,opt} (L = %.1f m)',r,Lr));
end
plot(wr,magBare,'k--','DisplayName','Bare building');
xlabel('\omega / \omega_1'); ylabel('|X_1| / (F_w/k_1)'); ylim([0 25])
legend('Location','northeast'); title('Sensitivity to pendulum tuning')
saveFig(fig,figDir,'A4_tuning_sensitivity');

%% ============================ LOCAL FUNCTIONS ===========================
function H = freqResp(A,B,C,D,w)
% Frequency response H(jw) = C (jwI - A)^-1 B + D for a single-input,
% single-output system, evaluated at each frequency in w [rad/s].
n = size(A,1);
H = zeros(size(w));
for i = 1:numel(w)
    H(i) = C*((1i*w(i)*eye(n) - A)\B) + D;
end
end

function printModes(A)
% Print eigenvalues, natural frequencies and damping ratios (like damp.m).
p = eig(A);
[~,idx] = sort(abs(p)); p = p(idx);
fprintf('%28s %12s %14s %10s\n','Eigenvalue','Damping','Freq [rad/s]','Period [s]');
for i = 1:numel(p)
    wn = abs(p(i)); z = -real(p(i))/wn;
    fprintf('%14.4f %+11.4fi %12.4f %14.4f %10.2f\n',real(p(i)),imag(p(i)),z,wn,2*pi/wn);
end
fprintf('\n');
end

function saveFig(fig,figDir,name)
% Save a figure as a PNG (uses exportgraphics if available, R2020a+).
fn = fullfile(figDir,[name '.png']);
if exist('exportgraphics','file')
    exportgraphics(fig,fn,'Resolution',200);
else
    print(fig,fn,'-dpng','-r200');
end
end
