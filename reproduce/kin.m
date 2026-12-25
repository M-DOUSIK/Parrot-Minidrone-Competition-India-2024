function o=kin(wp,mode,G,wmax,T)
% kinematic stand-in for the full model, used only to choose the gains: same image geometry, same state machine, first-order lag of position and yaw
clear cmp_ctrl; h=0.2; v=0.2; mpp=1.1/207; land=wp(end,:); P=wp(1:end-1,:); w=0.1;
[C,Rr]=meshgrid(1:160,1:120); F=(61-Rr)*mpp; S=(C-81)*mpp;
pr=[P(1,2) P(1,1)]; p=pr; yr=0; y=0; st=1; D=[]; o=struct('done',false,'t',T,'mean',NaN,'mx',NaN,'land',NaN);
for t=0:h:T
  Nn=p(1)+F*cos(y)-S*sin(y); Ea=p(2)+F*sin(y)+S*cos(y); M=(Nn-land(2)).^2+(Ea-land(1)).^2<=0.01;
  dm=inf; for k=1:size(P,1)-1
    a=[P(k,2) P(k,1)]; b=[P(k+1,2) P(k+1,1)]; L=norm(b-a); u=(b-a)/L; x=(Nn-a(1))*u(1)+(Ea-a(2))*u(2); q=-(Nn-a(1))*u(2)+(Ea-a(2))*u(1); M=M|(abs(q)<=w/2&x>=-w/2&x<=L+w/2);
    x=min(max((p-a)*u',0),L); dm=min(dm,norm(p-a-x*u)); end
  dm=min(dm,segd(p,[P(end,2) P(end,1)],[land(2) land(1)]));
  D(end+1)=dm; %#ok
  I=uint8(255*M); r=sum(M(1:86,111)); l=sum(M(1:86,51)); rc=sum(M(1,74:81)); lc=sum(M(1,81:88)); 
  if mode==0, turn=M(1,81); fwd=turn&&abs(rc-lc)<=1; wy=0; else, [turn,fwd,wy]=cmp_ctrl(I,mode,G,v,wmax); rc=0; lc=0; end
  for rep=1:2
  if st==2 && fwd, st=1; elseif st==1
    if ~turn && r>0 && r>l, st=2; sg=1; elseif ~turn && l>0 && r<l, st=2; sg=-1; elseif ~turn&&~r&&~l, st=4; end, end
  end
  switch st
    case 1, if ~fwd&&mode==0, yr=yr+sign(lc-rc)*0.1*h; else, yr=yr+wy*h; pr=pr+v*h*[cos(yr) sin(yr)]; end
    case 2, yr=yr+sg*0.2*h;
    case 4, pr=pr+0.02*h*[cos(yr) sin(yr)]; d=sum(M(61,51:111)); if d>=36&&d<42, o.done=true; o.t=t; break, end
  end
  p=p+(pr-p)*(1-exp(-h/1.1)); y=y+(yr-y)*(1-exp(-h/0.08));
  if dm>0.5, break, end
end
o.mean=100*mean(D); o.mx=100*max(D); o.land=100*norm(p-[land(2) land(1)]); if o.land>10, o.done=false; end
end
function d=segd(p,a,b), u=b-a; s=min(max((p-a)*u'/(u*u'),0),1); d=norm(p-a-s*u); end
