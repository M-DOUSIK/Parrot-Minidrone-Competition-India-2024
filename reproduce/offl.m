function offl(S)
% image-level tests on the camera frames recorded in the closed-loop flights
maxNumCompThreads(1); F={}; for n={'nom_T2_s1','nom_T3_s1','nom_T4_s1'}, f=fullfile(S,'out','runs',[n{1} '.mat']); if exist(f,'file'), q=load(f); F{end+1}=q.r.cam(:,:,26:end); end, end
C=cat(3,F{:}); N=size(C,3); I=cell(1,N); for k=1:N, I{k}=dec(C(:,:,k)); end
G=cellfun(@(a)a(:,:,1)>90 & a(:,:,2)<60 & a(:,:,3)<60,I,'uni',0); use=find(cellfun(@(g)g(61,81)&&nnz(g)>200,G)); fprintf('frames %d, centre on path %d\n',N,numel(use));
R.n=numel(use); I=I(use); G=G(use); n=numel(I);
tp=zeros(n,1); th=tp; tb=tp; sh=tp; warm=pix(bin(I{1},0)); hgh(bin(I{1},0));
for k=1:n
  a=I{k}; x=zeros(1,15); for j=1:15, t=tic; b=bin(a,0); x(j)=toc(t); end, tb(k)=median(x);
  for j=1:15, t=tic; pix(b); x(j)=toc(t); end, tp(k)=median(x);
  for j=1:15, t=tic; L=hgh(b); x(j)=toc(t); end, th(k)=median(x); sh(k)=~isempty(L);
end
R.tb=tb;R.tp=tp;R.th=th;R.houghfound=mean(sh);
[H,~,~]=hough(edge(b,'sobel')); w=whos('H'); R.houghmem=w.bytes; w=whos('b'); R.binmem=w.bytes; R.pixmem=(8+8+1+86+86+26+26+61);
fprintf('binarise %.3f ms, counts %.3f ms, hough %.3f ms (median); p95 %.3f %.3f %.3f\n',1e3*median([tb tp th]),1e3*prctile([tb tp th],95));
sg=[0 1 2 5 10]; tau=[0 5 10 20 30 40]; rng(1); 
for i=1:numel(sg), for j=1:numel(tau)
  re=zeros(n,1); fa=re; ag=re;
  for k=1:n, a=double(I{k}); d=min(max(round(a+sg(i)*randn(size(a))),0),255); b=bin(d,tau(j)); g=G{k}; re(k)=nnz(b&g)/nnz(g); fa(k)=nnz(b&~g)/nnz(~g); ag(k)=isequal(pix(b),pix(bin(I{k},0))); end
  R.rec(i,j)=mean(re); R.fal(i,j)=mean(fa); R.agr(i,j)=mean(ag);
end, end
R.sg=sg;R.tau=tau; disp('recall'); disp(R.rec); disp('false'); disp(R.fal); disp('agree'); disp(R.agr); save(fullfile(S,'out','offl.mat'),'R','-v7');
end
function a=dec(f), y=zeros(19200,1); f=double(f); y(1:2:end)=f(1,:); y(2:2:end)=f(3,:); u=repelem(f(2,:)'-128,2); v=repelem(f(4,:)'-128,2);
A=[y+1.402*v, y-.344*u-.714*v, y+1.772*u]; a=reshape(min(max(round(A),0),255),120,160,3); end
function b=bin(a,t), a=double(a); b=all(abs(a-a(61,81,:))<=t,3); end
function s=pix(b), rc=sum(b(1,74:81)); lc=sum(b(1,81:88)); tn=b(1,81); r=sum(b(1:86,111)); l=sum(b(1:86,51)); tc=sum(b(51,56:81))-sum(b(51,81:106)); D=sum(b(61,51:111)); s=[tn&&abs(rc-lc)<=1, tn, sign(rc-lc)*(abs(rc-lc)>1), r>=1, l>=1, sign(r-l), D>=36&&D<42, sign(tc)*0]; end
function L=hgh(b), [H,T,Rr]=hough(edge(b,'sobel')); P=houghpeaks(H,4,'Threshold',0.3*max(H(:))); L=houghlines(b,T,Rr,P,'FillGap',5,'MinLength',20); end
