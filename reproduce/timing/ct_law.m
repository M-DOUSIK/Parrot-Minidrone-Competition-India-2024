function [turn,fwd,w]=ct_law(M,mode,G,v,wmax) %#codegen
% Steering laws from the literature on the same binary image M (120x160, 0/255). Returns the "path ahead" signal and the yaw rate w (rad/s).
% mode 1 Hough line, proportional on angle and offset; 2 centroid with PD; 3 pure pursuit; 4 Stanley on a least-squares line; 5 linear MPC on the same line
% G: gains (1x3). Corners end as in the proposed method (centre pixel of the top row white and correction counts equal).
persistent ah e0
if isempty(ah), ah=false; e0=0; end
mpp=1.1/207; w=0;
rc=0; lc=0; for k=74:81, if M(1,k)>0, rc=rc+1; end, end, for k=81:88, if M(1,k)>0, lc=lc+1; end, end
c=M(1,81)>0 && abs(rc-lc)<=1;
if ah, n3=0; for k=41:121, if M(1,k)>0, n3=n3+1; end, end, ah=n3>=3; else, ah=c; e0=0; end
turn=ah; fwd=ah;
if ~ah, return, end
cw=zeros(61,1); rw=false(61,1); e=0; p=0; ok=true;
if mode==1
  [ok,e,p]=houghline(M(1:61,:)>0);
elseif mode>2
  [ok,e,p,cw,rw]=trace(M);
end
if ~ok, return, end
switch mode
  case 1, w=G(1)*p+G(2)*e*mpp;
  case 2                                  % mean column of the top 20 rows
    q=0; s=0; for r=1:20, for k=1:160, if M(r,k)>0, q=q+k; s=s+1; end, end, end
    if s>0, d=(q/s-81)*mpp; if e0==0, e0=d; end, w=G(1)*d+G(2)*(d-e0)/0.2; e0=d; end
  case 3                                  % point at look-ahead distance G(1) metres
    r=max(1,round(61-G(1)/mpp)); while r<61 && ~rw(r), r=r+1; end
    dx=(cw(r)-81)*mpp; dy=max((61-r)*mpp,0.02); w=2*v*dx/(dx^2+dy^2)*G(2);
  case 4, w=G(1)*(p+atan(G(2)*e*mpp/v));
  case 5, w=mpc(e*mpp,p,G,v,wmax);
end
w=min(max(w,-wmax),wmax);
end
function [ok,e,p,cw,rw]=trace(M)          % centre of the path in each row, followed from the image centre upwards; least-squares line
cw=zeros(61,1); rw=false(61,1); c=81; W=40;
for r=61:-1:1
  a=max(1,round(c)-W); z=min(160,round(c)+W); s=0; q=0; for k=a:z, if M(r,k)>0, s=s+1; q=q+k; end, end
  if s>=3, c=q/s; cw(r)=c; rw(r)=true; W=20; end
end
n=sum(rw); ok=n>=10; e=0; p=0; if ~ok, return, end
sx=0; sy=0; sxx=0; sxy=0; for r=1:61, if rw(r), x=61-r; y=cw(r)-81; sx=sx+x; sy=sy+y; sxx=sxx+x*x; sxy=sxy+x*y; end, end
m=(n*sxy-sx*sy)/(n*sxx-sx*sx); e=(sy-m*sx)/n; p=atan(m);
end
function [ok,e,p]=houghline(b)
E=edge(b,'sobel'); [H,T,R]=hough(E,'RhoResolution',1,'Theta',-60:1:60); P=houghpeaks(H,4,'Threshold',0.3*max(H(:)),'NHoodSize',[7 15]);
n=size(P,1); ok=n>0; e=0; p=0; if ~ok, return, end
t1=T(P(1,2)); lo=inf; hi=-inf; st=0; k=0;
for i=1:n
  t=T(P(i,2)); if abs(t-t1)<=10, o=(R(P(i,1))-60*sind(t))/cosd(t)-80; lo=min(lo,o); hi=max(hi,o); st=st+t; k=k+1; end
end
e=(lo+hi)/2; p=st/k*pi/180;
end
function w=mpc(e,p,G,v,wmax)              % min sum e^2+G(1)*p^2+G(2)*w^2 over 10 steps of 0.2 s, |w|<=wmax, projected gradient
N=10; h=0.2; u=zeros(N,1); Q=G(1); R=G(2); L=0; 
Pu=-h*tril(ones(N)); Eu=v*h*[zeros(1,N); Pu(1:N-1,:)]; Eu=cumsum(Eu,1); e1=e+v*h*p*(1:N)'; p1=p*ones(N,1);
A=Eu'*Eu+Q*(Pu'*Pu)+R*eye(N); g=Eu'*e1+Q*(Pu'*p1); L=trace_(A);
for i=1:200, u=u-(A*u+g)/L; u=min(max(u,-wmax),wmax); end
w=u(1); end
function s=trace_(A), s=0; for i=1:size(A,1), s=s+A(i,i); end, end
