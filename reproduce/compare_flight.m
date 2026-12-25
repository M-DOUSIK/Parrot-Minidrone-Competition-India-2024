function r = compare_flight(method, track, varargin)
% COMPARE_FLIGHT  One flight with another steering method in the same simulation.
%   r = compare_flight('pursuit',4)                   method: 'hough','centroid','pursuit','stanley','mpc'
%   r = compare_flight('mpc',3,'noise',10)            camera noise, standard deviation in grey levels
%   r = compare_flight('stanley',3,'width',0.06)      path width in metres
%   r = compare_flight('hough',3,'light',0.7)         light falls linearly to 70 % across the image
%   r = compare_flight('hough',3,'yaw',45,'offset',0.06)  start errors: degrees, metres across the path
%   r = compare_flight('pursuit',3,'gain',[0.5 1 0])  other gains (default: gains of the paper)
%   'seed' sets the sensor noise; the paper uses 10, 20, 30, 40 and 50.
% Take-off, colour detection, corners and landing are those of the proposed method. Only the steering along
% a segment and the test for a path ahead are replaced (cmpfront.m, cmp_ctrl.m).
N = {'hough','centroid','pursuit','stanley','mpc'};              % mode numbers 1 to 5 of cmp_ctrl.m
G = [2 3 0; 1 1 0; .25 1 0; 2 .5 0; .05 .003 0];                 % gains of the paper
c = find(strcmp(N,method)); if isempty(c), error('Method must be one of: %s',strjoin(N,', ')); end
p = inputParser; addParameter(p,'noise',0); addParameter(p,'light',1); addParameter(p,'width',0.1); addParameter(p,'yaw',0);
addParameter(p,'offset',0); addParameter(p,'seed',10); addParameter(p,'gain',G(c,:));
parse(p,varargin{:}); q = p.Results; q.gain(end+1:3) = 0;
here = fileparts(mfilename('fullpath')); addpath(here); src = fileparts(here); root = fullfile(src,'wk_compare');
if ~exist(root,'dir')                                            % the models are changed in a copy, not in the project
    for d = {'controller','libraries','linearAirframe','mainModels','nonlinearAirframe','support','tasks','utilities','Tracks'}
        copyfile(fullfile(src,d{1}),fullfile(root,d{1}));
    end
end
files = {'test05.csv','test04.csv','test01.csv','test31.csv'}; a = @(n,v) assignin('base',n,v);
a('GL',repmat(linspace(1,q.light,160),120,1)); a('SIG',q.noise); a('NSEED',1); a('WID',q.width); a('ALT',1.1); a('COL',[1 0 0]);
a('MV',0.001); a('CR',0.0005); a('TN',0.001); a('TAU',20); a('TLAT',4); a('CMODE',c); a('CGAIN',q.gain);
prep(root); m = 'flightControlSystem'; ip = [m '/Image Processing System'];
if isempty(find_system(ip,'SearchDepth',1,'Name','F3_AND')), alt(m); fig3(m); steps(m); end
cmpfront(m); save_system(m); clear cmp_ctrl
r = run_one(root,fullfile(root,'Tracks',files{track}),q.seed,160,false,q.yaw*pi/180,[0 q.offset]);
r = flight_errors(r,sprintf('%s, Track %d',method,track));
end
