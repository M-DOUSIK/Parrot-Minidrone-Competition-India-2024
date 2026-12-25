function cmpfront(m)
% replaces the forward/turn signals and the straight-flight steering by one of the laws of cmp_ctrl.m (CMODE, CGAIN); take-off, corners and landing stay
ip=[m '/Image Processing System']; if ~isempty(find_system(ip,'SearchDepth',1,'Name','CMP')), return, end
b=[ip '/CMP']; add_block('simulink/User-Defined Functions/MATLAB Function',b); c=find(sfroot,'-isa','Stateflow.EMChart','Path',b);
c.Script=sprintf('function [t,f,r,l]=fcn(M,CMODE,CGAIN)\ncoder.extrinsic(''cmp_ctrl'');\na=false; g=false; w=0;\n[a,g,w]=cmp_ctrl(M,CMODE,CGAIN,0.2,0.2);\nt=a; f=g; r=w*0.005; l=r;\n');
for n={'CMODE','CGAIN'}, d=find(c,'-isa','Stateflow.Data','Name',n{1}); d.Scope='Parameter'; end
bc=[ip '/' sprintf('Bus\nCreator')]; pb=get_param(bc,'PortHandles'); pc=get_param(b,'PortHandles');
nm={'Forward Signal','Turn Signal','Rcorrection Signal','Lcorrection Signal'}; src=[2 1 3 4];
for k=1:4, ln=get_param(pb.Inport(k),'Line'); sp_=get_param(ln,'SrcPortHandle'); set_param(ln,'Name',''); delete_line(ip,sp_,pb.Inport(k)); h=add_line(ip,pc.Outport(src(k)),pb.Inport(k)); set_param(h,'Name',nm{k}); end
g=get_param([ip '/F3_255'],'PortHandles'); add_line(ip,g.Outport(1),pc.Inport(1));
ch=find(sfroot,'-isa','Stateflow.Chart','Name','Line-follower Algorithm'); s=find(ch,'-isa','Stateflow.State','Name','Move');
s.LabelString=strrep(s.LabelString,'yaw0 = yaw0;','yaw0 = yaw0 + rcorrection;');
end
