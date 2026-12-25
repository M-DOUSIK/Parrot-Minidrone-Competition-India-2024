function tune_gains(modes)
% Grid search for the gains of the five steering methods in a simplified model of the four tracks (kin.m).
%   tune_gains          all methods
%   tune_gains(3)       pure pursuit only (mode numbers as in cmp_ctrl.m)
% The last number of a line is the mean tracking error in cm plus 100 for every track without a landing.
if nargin<1, modes = 1:5; end
here = fileparts(mfilename('fullpath')); addpath(here); W = {};
for f = {'test05','test04','test01','test31'}
    wp = csvread(fullfile(fileparts(here),'Tracks',[f{1} '.csv'])); u = (wp(end,:)-wp(end-1,:))/norm(wp(end,:)-wp(end-1,:)); W{end+1} = [wp; wp(end,:)+u*0.30]; %#ok<AGROW>
end
A = {cg([.5 1 1.5 2],[.5 1 2 3]), cg([1 2 4 6],[0 .5 1 2]), cg([.15 .2 .25 .3],[.6 1]), cg([.5 1 1.5 2],[.1 .2 .35 .5]), cg([.05 .1 .2 .4],[.003 .02 .06])};
N = {'hough','centroid','pursuit','stanley','mpc'};
for m = modes, for k = 1:size(A{m},1)
    z = zeros(4,4); for t = 1:4, o = kin(W{t},m,A{m}(k,:),.2,200); z(t,:) = [o.done o.t o.mean o.mx]; end
    fprintf('%-9s gains %-12s landed %d of 4, mean error %s cm, score %.2f\n',N{m},mat2str(A{m}(k,1:2)),sum(z(:,1)),mat2str(z(:,3)',3),mean(z(:,3))+100*(4-sum(z(:,1))));
end, end
end
function A = cg(a,b), [x,y] = ndgrid(a,b); A = [x(:) y(:) 0*x(:)]; end
