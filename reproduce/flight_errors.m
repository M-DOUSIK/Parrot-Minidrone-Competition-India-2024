function r = flight_errors(r, name)
% Measures of the paper: tracking error from 5 s to touchdown, landing error at touchdown; prints and plots the flight.
if ~isfield(r,'X'), error('Flight failed: %s',r.err); end
% touchdown: first moment after 5 s at which the drone is less than 0.1 m above the floor
P = r.X(:,[2 1]); k = find(r.t>5 & r.X(:,3)>-0.1,1); ok = ~isempty(k); if ~ok, k = numel(r.t); end
s = find(r.t>=5 & (1:numel(r.t))'<=k); D = inf(numel(s),1); W = r.wp;
for i = 1:size(W,1)-1
    u = W(i+1,:)-W(i,:); g = min(max((P(s,:)-W(i,:))*u'/(u*u'),0),1); D = min(D,vecnorm(P(s,:)-(W(i,:)+g*u),2,2));
end
r.landing = norm(P(k,:)-W(end,:))*100; r.mean = mean(D)*100; r.max = max(D)*100; r.time = r.t(k); r.landed = ok && r.landing<=10;
txt = {'NOT landed on the marker','landed on the marker'};
fprintf('%s: %s, %.1f s, %.1f cm from the centre, tracking error mean %.2f / max %.2f cm\n',name,txt{r.landed+1},r.time,r.landing,r.mean,r.max);
figure; plot(r.wp(1:end-1,1),r.wp(1:end-1,2),'r','LineWidth',6); hold on; plot(r.X(:,2),r.X(:,1),'b'); axis equal; grid on
title(name); xlabel('East (m)'); ylabel('North (m)'); legend('Path','Flight');
end
