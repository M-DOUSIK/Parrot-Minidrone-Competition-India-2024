function wp = set_track(csv,root,color)
% Same geometry as utilities/drone_track_builder.mlapp (Update Virtual World), without the app window
if nargin<3, if evalin('base','exist(''COL'',''var'')'), color=evalin('base','COL'); else, color=[1 0 0]; end, end
wp=csvread(csv); w=evalin('base','WID'); n=size(wp,1); ext=[];
for j=1:n-1
    u=(wp(j+1,:)-wp(j,:))/norm(wp(j+1,:)-wp(j,:)); ext=[ext; wp(j,:)-u*w/2; wp(j+1,:)+u*w/2]; %#ok<AGROW>
end
pts=[]; idx=[];
for k=1:n-1
    a=ext(2*k-1,:); b=ext(2*k,:); u=(b-a)/norm(b-a); nn=[u(2) -u(1)]*w/2;
    q=[a-nn; b-nn; b+nn; a+nn];
    pts=[pts; q(:,1) -0.02*ones(4,1) -q(:,2)]; idx=[idx 4*(k-1)+(0:3) -1]; %#ok<AGROW>
end
u=(wp(n,:)-wp(n-1,:))/norm(wp(n,:)-wp(n-1,:)); land=ext(end,:)+u*0.25;
d=fullfile(root,'support'); W=vrworld(fullfile(d,'arena_tmpl.wrl')); open(W); reload(W);
delete(W.Lines.children); L=vrnode(W,'Lines'); L.rotation=[0 1 0 -1.5708];
S=vrnode(L,'children','Lines_Shape','Shape'); A=vrnode(S,'appearance','','Appearance'); M=vrnode(A,'material','','Material'); M.diffuseColor=color;
G=vrnode(S,'geometry','','IndexedFaceSet'); G.convex=false; G.solid=false; G.coordIndex=idx'; C=vrnode(G,'coord','','Coordinate'); C.point=pts;
mt=vrnode(W,'LS_Mat'); mt.diffuseColor=color; W.LandingSpot.translation=[land(2) -0.02 land(1)]; mt.transparency=0;
Q=vrnode(W,'QuadBody'); Q.translation=[wp(1,2) 0.001765 wp(1,1)];
save(W,fullfile(d,'arena.wrl')); close(W); delete(W);
w2=vrworld(fullfile(d,'arena.wrl')); open(w2); reload(w2); vrdrawnow; close(w2);
wp=[wp; land];
end
