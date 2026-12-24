function r = reproduce_flight(track, varargin)
% REPRODUCE_FLIGHT  One closed-loop flight of the paper in simulation.
%   r = reproduce_flight(1)                       Track 1, improved colour detection
%   r = reproduce_flight(3,'method','original')   earlier colour detection (centre pixel every frame, exact match)
%   r = reproduce_flight(3,'noise',5)             camera noise, standard deviation in grey levels
%   r = reproduce_flight(3,'light',0.7)           light falls linearly to 70 % across the image
%   r = reproduce_flight(3,'width',0.08)          path width in metres
%   r = reproduce_flight(3,'yaw',10,'offset',0.03)  start errors: degrees, metres across the path
%   r = reproduce_flight(1,'altitude',1.0)        flight altitude in metres
%   r = reproduce_flight(3,'color',[0 0 1])       path colour, RGB from 0 to 1
%   'seed' sets the sensor noise; the paper uses 10, 20, 30, 40 and 50.
p = inputParser; addParameter(p,'method','improved'); addParameter(p,'noise',0); addParameter(p,'light',1);
addParameter(p,'width',0.1); addParameter(p,'yaw',0); addParameter(p,'offset',0); addParameter(p,'altitude',1.1); addParameter(p,'seed',10); addParameter(p,'color',[1 0 0]);
parse(p,varargin{:}); q = p.Results;
root = fileparts(fileparts(mfilename('fullpath'))); addpath(fileparts(mfilename('fullpath')));
files = {'test05.csv','test04.csv','test01.csv','test31.csv'}; tmax = [60 80 100 150];
a = @(n,v) assignin('base',n,v);
a('GL',repmat(linspace(1,q.light,160),120,1)); a('SIG',q.noise); a('NSEED',1); a('WID',q.width); a('ALT',q.altitude); a('COL',q.color);
a('MV',0.001); a('CR',0.0005); a('TN',0.001);
if strcmp(q.method,'original'), a('TAU',0); a('TLAT',1e9); else, a('TAU',20); a('TLAT',4); end
prep(root); m = 'flightControlSystem';
if isempty(find_system([m '/Image Processing System'],'SearchDepth',1,'Name','F3_AND')), alt(m); fig3(m); steps(m); save_system(m); end
r = run_one(root,fullfile(root,'Tracks',files{track}),q.seed,tmax(track),false,q.yaw*pi/180,[0 q.offset]);
if ~isfield(r,'X'), error('Flight failed: %s',r.err); end
% touchdown: first moment after 5 s at which the drone is less than 0.1 m above the floor (as in the paper)
P = r.X(:,[2 1]); k = find(r.t>5 & r.X(:,3)>-0.1,1); ok = ~isempty(k); if ~ok, k = numel(r.t); end
s = find(r.t>=5 & (1:numel(r.t))'<=k); D = inf(numel(s),1); W = r.wp;
for i = 1:size(W,1)-1
    u = W(i+1,:)-W(i,:); g = min(max((P(s,:)-W(i,:))*u'/(u*u'),0),1); D = min(D,vecnorm(P(s,:)-(W(i,:)+g*u),2,2));
end
r.landing = norm(P(k,:)-W(end,:))*100; r.mean = mean(D)*100; r.max = max(D)*100; ok = ok && r.landing<=10;
txt = {'NOT landed on the marker','landed on the marker'};
fprintf('Track %d: %s, %.1f s, %.1f cm from the centre, tracking error mean %.2f / max %.2f cm\n',track,txt{ok+1},r.t(k),r.landing,r.mean,r.max);
figure; plot(r.wp(1:end-1,1),r.wp(1:end-1,2),'r','LineWidth',6); hold on; plot(r.X(:,2),r.X(:,1),'b'); axis equal; grid on
xlabel('East (m)'); ylabel('North (m)'); legend('Path','Flight');
end
