function prep(root)
% opens the project copy, loads parameters, adds loggers and disables on-screen viewers (algorithm blocks untouched)
if isempty(which('parrotlib')), error('The Simulink Support Package for Parrot Minidrones is not installed or not on the MATLAB path.'); end
cd(root); assignin('base','ROOT',root);
for q={'controller','libraries','linearAirframe','mainModels','nonlinearAirframe','support','tasks','utilities','Tracks'}, addpath(genpath(fullfile(root,q{1}))); end
wk=fullfile(root,'wk'); if ~exist(wk,'dir'), mkdir(wk); end, Simulink.fileGenControl('set','CacheFolder',wk,'CodeGenFolder',wk); disp('paths set');
for q={'flightControlSystem','controller';'parrotMinidroneCompetition','mainModels'}'  % a model of the same name from another copy would be used instead
  if bdIsLoaded(q{1}) && ~strcmpi(fileparts(get_param(q{1},'FileName')),fullfile(root,q{2})), close_system(q{1},0); end
end
evalin('base','startVars;'); disp('vars loaded');
m='flightControlSystem'; load_system(m);
v=[find_system(m,'LookUnderMasks','all','FollowLinks','on','BlockType','VideoViewer'); find_system(m,'LookUnderMasks','all','BlockType','Display')];
for k=1:numel(v), try, set_param(v{k},'Commented','on'); catch, end, end
ip=[m '/Image Processing System']; pp=[m '/Control System/Path Planning'];
lg(ip,'Bus\nCreator','vis'); lg(pp,'Mux','pref'); lg(pp,'Ore Mux','oref');
t='parrotMinidroneCompetition'; load_system(t);
lg(t,'Multicopter Model','truth'); lgp(t,'Sensors Model',1,'cam');
save_system(m); save_system(t);
end
function lg(sys,b,n), lgp(sys,b,1,n); end
function lgp(sys,b,port,n)
nm=['log_' n];
if ~isempty(find_system(sys,'SearchDepth',1,'Name',nm)), return, end
b=sprintf(b); ph=get_param([sys '/' b],'PortHandles');
h=add_block('simulink/Sinks/To Workspace',[sys '/' nm],'VariableName',nm,'SaveFormat','Timeseries','MaxDataPoints','inf','SampleTime','-1');
q=get_param(h,'PortHandles'); add_line(sys,ph.Outport(port),q.Inport(1),'autorouting','on');
end
