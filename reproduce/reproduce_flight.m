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
%   r = reproduce_flight(3,'forward',0.002)       step sizes per 0.005 s: 'forward' (m), 'correction' and 'turn' (rad)
%   'seed' sets the sensor noise; the paper uses 10, 20, 30, 40 and 50.
p = inputParser; addParameter(p,'method','improved'); addParameter(p,'noise',0); addParameter(p,'light',1);
addParameter(p,'width',0.1); addParameter(p,'yaw',0); addParameter(p,'offset',0); addParameter(p,'altitude',1.1); addParameter(p,'seed',10); addParameter(p,'color',[1 0 0]);
addParameter(p,'forward',0.001); addParameter(p,'correction',0.0005); addParameter(p,'turn',0.001);
parse(p,varargin{:}); q = p.Results;
root = fileparts(fileparts(mfilename('fullpath'))); addpath(fileparts(mfilename('fullpath')));
files = {'test05.csv','test04.csv','test01.csv','test31.csv'};
a = @(n,v) assignin('base',n,v);
a('GL',repmat(linspace(1,q.light,160),120,1)); a('SIG',q.noise); a('NSEED',1); a('WID',q.width); a('ALT',q.altitude); a('COL',q.color);
a('MV',q.forward); a('CR',q.correction); a('TN',q.turn);
if strcmp(q.method,'original'), a('TAU',0); a('TLAT',1e9); else, a('TAU',20); a('TLAT',4); end
prep(root); m = 'flightControlSystem';
if isempty(find_system([m '/Image Processing System'],'SearchDepth',1,'Name','F3_AND')), alt(m); fig3(m); steps(m); save_system(m); end
r = run_one(root,fullfile(root,'Tracks',files{track}),q.seed,160,false,q.yaw*pi/180,[0 q.offset]);
r = flight_errors(r,sprintf('Track %d',track));
end
