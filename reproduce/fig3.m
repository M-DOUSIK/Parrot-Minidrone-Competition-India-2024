function fig3(m)
% Front end of the paper (Fig. 03, Eqs. 1-3). TAU=0 is Eq. (2) exactly (NOT of the difference).
% TLAT: the centre pixel is read until t=TLAT and then kept (1e9 = read in every frame, as in Fig. 03)
% GL (illumination gain image), SIG (noise s.d., grey levels) and NSEED disturb the RGB image; GL=1, SIG=0 is nominal.
ip=[m '/Image Processing System'];
if ~isempty(find_system(ip,'SearchDepth',1,'Name','F3_AND')), return, end
cv=PH([ip '/PARROT Image Conversion']);
add=PH([ip '/Add']); ln=get_param(add.Outport,'Line'); dst=get_param(ln,'DstPortHandle'); delete_line(ln);
A=add_block('simulink/Logic and Bit Operations/Logical Operator',[ip '/F3_AND'],'Operator','AND','Inputs','3'); pa=PH(A);
clk=add_block('simulink/Sources/Digital Clock',[ip '/F3_clk'],'SampleTime','VTs'); hc=add_block('simulink/Logic and Bit Operations/Compare To Constant',[ip '/F3_hold'],'relop','<=','const','TLAT'); add_line(ip,OU(clk),IN(hc,1));
for k=1:3
  s=sprintf('%d',k);
  d=B('simulink/Signal Attributes/Data Type Conversion','dbl',{'OutDataTypeStr','double'});
  g=B('simulink/Math Operations/Gain','light',{'Gain','GL'});
  r=B('simulink/Sources/Random Number','noise',{'Mean','zeros(120,160)','Variance','SIG^2*ones(120,160)','Seed',sprintf('reshape(1:19200,120,160)+NSEED*20000+%d*400000',k),'SampleTime','VTs','VectorParams1D','off'});
  a=B('simulink/Math Operations/Sum','addn',{'Inputs','++'});
  q=B('simulink/Math Operations/Rounding Function','round',{'Operator','round'});
  t=B('simulink/Discontinuities/Saturation','clip',{'UpperLimit','255','LowerLimit','0'});
  c=B('simulink/Signal Routing/Selector','centre',{'NumberOfDimensions','2','IndexOptionArray',{'Index vector (dialog)','Index vector (dialog)'},'IndexParamArray',{'61','81'}});
  e=B('simulink/Math Operations/Sum','sub',{'Inputs','+-'});
  b=B('simulink/Math Operations/Abs','abs',{});
  n=B('simulink/Logic and Bit Operations/Compare To Constant','not',{'relop','<=','const','TAU'});
  add_line(ip,cv.Outport(k),IN(d,1)); add_line(ip,OU(d),IN(g,1)); add_line(ip,OU(g),IN(a,1)); add_line(ip,OU(r),IN(a,2)); add_line(ip,OU(a),IN(q,1)); add_line(ip,OU(q),IN(t,1));
  add_line(ip,OU(t),IN(c,1)); add_line(ip,OU(t),IN(e,1)); sw=B('simulink/Signal Routing/Switch','ref',{'Criteria','u2 ~= 0'}); ud=B('simulink/Discrete/Unit Delay','keep',{'InitialCondition','0','SampleTime','VTs'}); add_line(ip,OU(c),IN(sw,1)); add_line(ip,OU(hc),IN(sw,2)); add_line(ip,OU(ud),IN(sw,3)); add_line(ip,OU(sw),IN(ud,1)); add_line(ip,OU(sw),IN(e,2)); add_line(ip,OU(e),IN(b,1)); add_line(ip,OU(b),IN(n,1)); add_line(ip,OU(n),pa.Inport(k));
end
u=add_block('simulink/Signal Attributes/Data Type Conversion',[ip '/F3_u8'],'OutDataTypeStr','uint8'); g=add_block('simulink/Math Operations/Gain',[ip '/F3_255'],'Gain','255','OutDataTypeStr','uint8','ParamDataTypeStr','uint8');
add_line(ip,pa.Outport,IN(u,1)); add_line(ip,OU(u),IN(g,1));
for q=dst(:)', add_line(ip,OU(g),q); end
t=add_block('simulink/Sinks/Terminator',[ip '/F3_t']); add_line(ip,add.Outport,IN(t,1));
  function h=B(src,nm,pv), h=add_block(src,[ip '/F3_' nm s],pv{:}); end
end
function p=PH(b), p=get_param(b,'PortHandles'); end
function p=IN(b,k), p=PH(b); p=p.Inport(k); end
function p=OU(b), p=PH(b); p=p.Outport(1); end
