function alt(m)
% flight altitude as a parameter (ALT=1.1 is the published value)
ch=find(sfroot,'-isa','Stateflow.Chart','Name','Line-follower Algorithm'); s=find(ch,'-isa','Stateflow.State','Name','Takeoff');
s.LabelString=strrep(s.LabelString,'z0 = -1.1','z0 = -ALT');
d=Stateflow.Data(ch); d.Name='ALT'; d.Scope='Parameter'; d.Tunable=false;
end
