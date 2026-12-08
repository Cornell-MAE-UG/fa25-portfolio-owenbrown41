%% PART B: P/PD Control, Time Simulation, and Nonlinear Check
% MAE 3260 Final Group Work (Student B)
% Runs TMD_PartA.m first to build the model (parameters, state space,
% bare-building and passive-TMD systems), then does the Part B analysis.
% Keep TMD_PartA.m in the same folder as this file.
%
% Uses CORE MATLAB ONLY (no Control System Toolbox needed). Simulations
% use an exact zero-order-hold discretization (expm), and the nonlinear
% model uses ode45, just like TwoTanks.m.

TMD_PartA;      % builds A, B, C, D, A1, B1, C1, D1, w, wr, magBare, magTMD, ...

%% Active mass damper: P and PD control of building sway
% An actuator between the building and the pendulum bob applies force u to
% the bob (+x) and an equal, opposite reaction -u to the building.
% Treat the building sway as the controlled output with target 0:
%     error e = 0 - x1,   force on building  Fb = Kp*e + Kd*de/dt
% so the actuator command is u = -Fb = Kp*x1 + Kd*x1dot.
% (When the building sways +x, the actuator shoves the bob +x and the
%  reaction pushes the building back toward center.)
Bu = B(:,2);
pdGain = @(Kp,Kd) [Kp 0 Kd 0];          % u = pdGain * x

% --- P control: sweep the proportional gain ---
KpList = [0 5e5 1e6 2e6 4e6];           % [N/m]
fig = figure('Name','P sweep','Position',[100 100 1000 420]);
subplot(121); hold on; grid on
subplot(122); hold on; grid on
fprintf('\nP control sweep (Kd = 0):\n');
for Kp = KpList
    Ak = A + Bu*pdGain(Kp,0);
    mk = abs(freqResp(Ak,B(:,1),[1 0 0 0],0,w))*k1;
    pk = eig(Ak);
    subplot(121); plot(wr,mk,'DisplayName',sprintf('K_p = %.1g N/m',Kp));
    subplot(122); plot(real(pk),imag(pk),'x','MarkerSize',10,'LineWidth',2,...
                       'DisplayName',sprintf('K_p = %.1g',Kp));
    fprintf('  Kp = %8.1e  peak amplification = %5.2f  max Re(pole) = %7.4f\n',...
            Kp,max(mk),max(real(pk)));
end
subplot(121); xlabel('\omega / \omega_1'); ylabel('|X_1| / (F_w/k_1)')
title('P control: building sway'); legend('Location','northeast')
subplot(122); xlabel('Real part [1/s]'); ylabel('Imag part [rad/s]')
title('P control: closed-loop poles'); legend('Location','west'); xlim([-0.1 0.02])
saveFig(fig,figDir,'B1a_P_sweep');

% --- PD control: add derivative gain on building velocity ---
% With a reaction actuator, derivative feedback on the building alone
% pumps energy into the pendulum mode and can destabilize it.
Kp = 2e6;                               % chosen proportional gain [N/m]
KdList = [0 3e5 6e5 9e5];               % [N s/m]
fig = figure('Name','PD sweep','Position',[100 100 1000 420]);
subplot(121); hold on; grid on
subplot(122); hold on; grid on
fprintf('\nPD control sweep (Kp = %.1e):\n',Kp);
for Kd = KdList
    Ak = A + Bu*pdGain(Kp,Kd);
    mk = abs(freqResp(Ak,B(:,1),[1 0 0 0],0,w))*k1;
    pk = eig(Ak);
    subplot(121); plot(wr,mk,'DisplayName',sprintf('K_d = %.1g N s/m',Kd));
    subplot(122); plot(real(pk),imag(pk),'x','MarkerSize',10,'LineWidth',2,...
                       'DisplayName',sprintf('K_d = %.1g',Kd));
    fprintf('  Kd = %8.1e  peak amplification = %5.2f  max Re(pole) = %7.4f\n',...
            Kd,max(mk),max(real(pk)));
end
subplot(121); xlabel('\omega / \omega_1'); ylabel('|X_1| / (F_w/k_1)'); ylim([0 30])
title(sprintf('PD control (K_p = %.0g): building sway',Kp)); legend('Location','northeast')
subplot(122); xlabel('Real part [1/s]'); ylabel('Imag part [rad/s]')
title('PD control: closed-loop poles'); legend('Location','west'); xlim([-0.1 0.02])
saveFig(fig,figDir,'B1b_PD_sweep');

% Find where derivative feedback alone (Kp = 0) goes unstable
KdScan = linspace(0,3e6,3001);
KdCrit = NaN;
for Kd = KdScan
    if max(real(eig(A + Bu*pdGain(0,Kd)))) > 0; KdCrit = Kd; break; end
end
fprintf('Derivative-only feedback goes unstable at Kd = %.2e N s/m\n',KdCrit);

% --- Final active design: P control ---
% (PID note: an integral term is not useful here. The pendulum can only
%  hold a steady force by hanging off-center, so integral action would
%  push the bob farther and farther from vertical under a mean wind load.)
Kp = 2e6; Kd = 0;
Kc  = pdGain(Kp,Kd);
Acl = A + Bu*Kc;
Bcl = B(:,1);
Ccl = [C; Kc];                          % outputs: sway, pend sway, accel, u
Dcl = [D(:,1); 0];
disp('--- Building + active TMD (P control) ---'); printModes(Acl);

magAct = abs(freqResp(Acl,Bcl,[1 0 0 0],0,w))*k1;
fprintf('Peak amplification, active TMD (P): %6.2f\n',max(magAct));

fig = figure('Name','Resonance compare');
plot(wr,magBare,'b',wr,magTMD,'r',wr,magAct,'g'); grid on; hold on
plot([1 1],ylim,'k:','HandleVisibility','off');
xlabel('\omega / \omega_1'); ylabel('|X_1| / (F_w/k_1)')
legend('Bare building','Passive TMD','Active TMD (P control)')
title('Dynamic amplification: passive vs. active')
saveFig(fig,figDir,'B1c_resonance_active');

%% Harmonic wind at the building's resonance
% Worst case: periodic vortex shedding at the building's natural frequency.
F0 = 1e5;                               % wind force amplitude [N] (assumed)
t  = (0:0.02:600)';
Fw = F0*sin(w1*t);
yBare = simLTI(A1,B1,C1,D1,Fw,t);                % [sway accel]
yTMD  = simLTI(A,B(:,1),C,D(:,1),Fw,t);         % [sway pendSway accel]
yAct  = simLTI(Acl,Bcl,Ccl,Dcl,Fw,t);           % [sway pendSway accel u]

ss_ = t > 450;                          % steady-state window
fprintf('\nSteady-state response to resonant wind (F0 = %.0f kN):\n',F0/1e3);
fprintf('             sway [cm]  accel [milli-g]  pend sway [m]  |u| [kN]\n');
fprintf('Bare      : %8.2f   %10.2f\n',100*max(abs(yBare(ss_,1))),1000/g*max(abs(yBare(ss_,2))));
fprintf('Passive   : %8.2f   %10.2f     %10.2f\n',100*max(abs(yTMD(ss_,1))),1000/g*max(abs(yTMD(ss_,3))),max(abs(yTMD(ss_,2))));
fprintf('Active (P): %8.2f   %10.2f     %10.2f   %8.2f\n',100*max(abs(yAct(ss_,1))),1000/g*max(abs(yAct(ss_,3))),max(abs(yAct(ss_,2))),max(abs(yAct(ss_,4)))/1e3);

fig = figure('Name','Harmonic','Position',[100 100 800 800]);
subplot(311)
plot(t,100*yBare(:,1),'b',t,100*yTMD(:,1),'r',t,100*yAct(:,1),'g'); grid on
ylabel('Building sway [cm]'); title('Response to wind at resonance')
legend('Bare','Passive TMD','Active TMD (P)','Location','eastoutside')
subplot(312)
plot(t,1000/g*yBare(:,2),'b',t,1000/g*yTMD(:,3),'r',t,1000/g*yAct(:,3),'g'); grid on
ylabel('Accel. [milli-g]')
legend('Bare','Passive TMD','Active TMD (P)','Location','eastoutside')
subplot(313)
plot(t,yTMD(:,2),'r',t,yAct(:,2),'g'); grid on
ylabel('Pendulum sway [m]'); xlabel('Time [s]')
legend('Passive TMD','Active TMD (P)','Location','eastoutside')
saveFig(fig,figDir,'B2_harmonic_resonance');

%% Random (gusty) wind
% Low-pass filtered white noise as a simple turbulence model.
rng(1);                                 % repeatable random numbers
dt = 0.05; tr = (0:dt:1200)';
wc = 2*w1;                              % filter cutoff [rad/s]
noise = simLTI(-wc,wc,1,0,randn(size(tr))/sqrt(dt),tr);
Fr = 0.5*F0*noise/std(noise);           % gust force, std = F0/2
rBare = simLTI(A1,B1,C1,D1,Fr,tr);
rTMD  = simLTI(A,B(:,1),C,D(:,1),Fr,tr);
rAct  = simLTI(Acl,Bcl,Ccl,Dcl,Fr,tr);
k_ = tr > 100;                          % skip start-up transient
fprintf('\nRMS response to random wind:\n');
fprintf('Bare      : sway %.2f cm, accel %.2f milli-g\n',100*rmsv(rBare(k_,1)),1000/g*rmsv(rBare(k_,2)));
fprintf('Passive   : sway %.2f cm, accel %.2f milli-g\n',100*rmsv(rTMD(k_,1)), 1000/g*rmsv(rTMD(k_,3)));
fprintf('Active (P): sway %.2f cm, accel %.2f milli-g, RMS u %.1f kN\n',...
        100*rmsv(rAct(k_,1)),1000/g*rmsv(rAct(k_,3)),rmsv(rAct(k_,4))/1e3);

fig = figure('Name','Random wind');
plot(tr,1000/g*rBare(:,2),'b',tr,1000/g*rTMD(:,3),'r',tr,1000/g*rAct(:,3),'g'); grid on
xlim([100 400]); xlabel('Time [s]'); ylabel('Building accel. [milli-g]')
legend('Bare','Passive TMD','Active TMD (P)'); title('Response to random gusts')
saveFig(fig,figDir,'B3_random_wind');

%% Nonlinear vs. linearized pendulum (like TwoTanks.m)
% Release the pendulum from an initial angle with the building at rest.
% For small angles the linear model should match; for large angles the
% nonlinear pendulum swings slower (detunes), so the models drift apart.
p = struct('m1',m1,'m2',m2,'k1',k1,'c1',c1,'c2',c2,'L',L,'g',g);
noForce = @(t) 0;
opts = odeset('RelTol',1e-8,'AbsTol',1e-10);
tn = (0:0.05:120)';
th0List = [5 45];                       % initial angles [deg]

fig = figure('Name','Nonlinear check','Position',[100 100 900 600]);
for i = 1:numel(th0List)
    z0 = [0; th0List(i)*pi/180; 0; 0];
    [~,zNL] = ode45(@(t,z) tmdNonlinear(t,z,p,noForce,noForce),tn,z0,opts);
    zL = simLTI(A,zeros(4,1),eye(4),zeros(4,1),zeros(size(tn)),tn,z0);
    subplot(2,2,i)
    plot(tn,zL(:,2)*180/pi,'b',tn,zNL(:,2)*180/pi,'r--'); grid on
    title(sprintf('Pendulum angle, \\theta_0 = %d^\\circ',th0List(i)))
    ylabel('\theta [deg]')
    subplot(2,2,i+2)
    plot(tn,100*zL(:,1),'b',tn,100*zNL(:,1),'r--'); grid on
    title(sprintf('Building sway, \\theta_0 = %d^\\circ',th0List(i)))
    ylabel('x_1 [cm]'); xlabel('Time [s]')
    fprintf('theta0 = %2d deg: max |linear - nonlinear| angle error = %.2f deg\n',...
        th0List(i), max(abs(zL(:,2)-zNL(:,2)))*180/pi);
end
legend('Linearized','Nonlinear','Location','best')
saveFig(fig,figDir,'B4_nonlinear_vs_linear');

%% Nonlinear model under resonant wind (check the linear prediction)
FwFun = @(t) F0*sin(w1*t);
[tNL,zNL] = ode45(@(t,z) tmdNonlinear(t,z,p,FwFun,noForce),[0 600],zeros(4,1),opts);
fig = figure('Name','Nonlinear forced');
plot(t,100*yTMD(:,1),'b',tNL,100*zNL(:,1),'r--'); grid on
xlabel('Time [s]'); ylabel('Building sway [cm]')
legend('Linearized','Nonlinear'); title('Passive TMD under resonant wind')
saveFig(fig,figDir,'B5_nonlinear_forced');
fprintf('Max pendulum angle under resonant wind: %.2f deg (small-angle OK)\n',...
        max(abs(zNL(:,2)))*180/pi);

%% ============================ LOCAL FUNCTIONS ===========================
function dz = tmdNonlinear(t,z,p,FwFun,uFun)
% Full nonlinear building + pendulum dynamics. z = [x1; th; x1dot; thdot]
x1 = z(1); th = z(2); v = z(3); om = z(4);
Fw = FwFun(t); u = uFun(t);
M  = [p.m1+p.m2,          p.m2*p.L*cos(th);
      p.m2*p.L*cos(th),   p.m2*p.L^2];
f  = [Fw - p.c1*v - p.k1*x1 + p.m2*p.L*om^2*sin(th);
      -p.m2*p.g*p.L*sin(th) - p.c2*p.L^2*om*cos(th)^2 + u*p.L*cos(th)];
acc = M\f;
dz = [v; om; acc];
end

function y = simLTI(A,B,C,D,u,t,x0)
% Simulate xdot = A x + B u, y = C x + D u (replaces lsim/initial).
% Exact zero-order-hold discretization with a uniform time step.
% u: column vector (one input), t: uniformly spaced times, x0: initial state.
n = size(A,1);
if nargin < 7; x0 = zeros(n,1); end
dt = t(2) - t(1);
E  = expm([A B; zeros(1,n+1)]*dt);
Ad = E(1:n,1:n); Bd = E(1:n,n+1);
N  = numel(t);
X  = zeros(n,N); X(:,1) = x0;
for k = 1:N-1
    X(:,k+1) = Ad*X(:,k) + Bd*u(k);
end
y = (C*X + D*u(:).').';
end

function H = freqResp(A,B,C,D,w)
% Frequency response H(jw) = C (jwI - A)^-1 B + D (single input/output).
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

function r = rmsv(x)
% Root-mean-square (avoids toolbox dependence of rms.m)
r = sqrt(mean(x.^2));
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
