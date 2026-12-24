function r=run_one(root,csv,seed,T,keepcam,yaw0,off)
% one closed-loop flight; seed changes the IMU and sonar noise, yaw0/off the start pose
if nargin<6, yaw0=0; end, if nargin<7, off=[0 0]; end
wp=set_track(csv,root); evalin('base','startVars;');
i0=evalin('base','init'); i0.posNED=[wp(1,2)+off(1) wp(1,1)+off(2) -0.046]; i0.euler=[0 0 yaw0]; assignin('base','init',i0);
S=evalin('base','States'); S.X_ned=i0.posNED'; S.Euler=i0.euler'; S.DCM_be=angle2dcm(yaw0,0,0); assignin('base','States',S);
Q=evalin('base','Sensors'); Q.IMU.noiseSeeds=seed+(0:5)'; Q.Sonar.noiseSeeds=seed+6; assignin('base','Sensors',Q);
t0=tic; r=struct('csv',csv,'seed',seed,'wp',wp,'yaw0',yaw0,'off',off,'err','');
try
  o=sim('parrotMinidroneCompetition','StopTime',num2str(T),'CaptureErrors','on'); if ~isempty(o.ErrorMessage), r.stop=o.ErrorMessage; end
  X=o.log_truth; r.t=X.X_ned.Time; r.X=sq(X.X_ned.Data); r.E=sq(X.Euler.Data);
  r.pt=o.log_pref.Time; r.pref=sq(o.log_pref.Data); r.oref=sq(o.log_oref.Data);
  f=fieldnames(o.log_vis); r.vt=o.log_vis.(f{1}).Time; for k=1:numel(f), r.vis.(matlab.lang.makeValidName(f{k}))=squeeze(o.log_vis.(f{k}).Data); end
  if keepcam, r.cam=o.log_cam.Data; r.camt=o.log_cam.Time; end
catch e, r.err=e.message; disp(getReport(e,'extended','hyperlinks','off')); end
r.wall=toc(t0);
end
function y=sq(x), y=squeeze(x); if size(y,1)==3 && size(y,2)~=3, y=y'; end, end
