function measure_time(gcc)
% Computing time per image (TABLE VI): generates C code of the six steering steps and of the colour detection,
% compiles it and runs it in one thread on 149 images recorded by the simulated camera (frames.mat).
%   measure_time                                     gcc is on the system path
%   measure_time('C:\msys64\ucrt64\bin\gcc.exe')     full path of gcc
% Needs Windows, MATLAB Coder, Image Processing Toolbox and gcc. Results depend on the computer; compare the ratios.
if nargin<1, gcc = 'gcc'; end
here = fileparts(mfilename('fullpath')); wk = fullfile(here,'wk'); if ~exist(wk,'dir'), mkdir(wk); end
addpath(here); old = cd(wk); back = onCleanup(@() cd(old));
q = load(fullfile(here,'frames.mat')); I = q.I; n = size(I,4); N = {'proposed','hough','centroid','pursuit','stanley','mpc','common'}; V = zeros(7,n);
f = fopen('frames.bin','w'); g = fopen('rgb.bin','w');
for k = 1:n
    a = I(:,:,:,k); p = squeeze(a(61,81,:)); M = s_colour(a,p); fwrite(f,M,'uint8'); fwrite(g,[a(:); p],'uint8');
    for j = 1:7, clear ct_law; V(j,k) = feval(['s_' N{j}],M); end
end
fclose(f); fclose(g); f = fopen('ref.bin','w'); fwrite(f,V,'double'); fclose(f);
c = coder.config('lib'); c.GenCodeOnly = true; c.HardwareImplementation.ProdHWDeviceType = 'Generic->64-bit Embedded Processor (LP64)';
c.SaturateOnIntegerOverflow = false; c.EnableOpenMP = false; c.InstructionSetExtensions = 'None';
bin = coder.typeof(uint8(0),[120 160]); inc = fullfile(matlabroot,'extern','include');
[d,~,~] = fileparts(gcc); if ~isempty(d), setenv('PATH',[d ';' getenv('PATH')]); end
for j = 1:7
    s = ['s_' N{j}]; codegen(s,'-config',c,'-args',{bin},'-d',s); rep = 200; if j==2, rep = 5; end
    run_c(sprintf('"%s" -O2 -DSTEP=%s -DINIT=%s_initialize -DIDX=%d -DREP=%d -I"%s" "%s" %s/*.c -o t_%s.exe -lm',gcc,s,s,j-1,rep,inc,fullfile(here,'timer.c'),s,s));
end
codegen('s_colour','-config',c,'-args',{coder.typeof(uint8(0),[120 160 3]),coder.typeof(uint8(0),[3 1])},'-d','s_colour');
run_c(sprintf('"%s" -O2 -I"%s" "%s" s_colour/*.c -o t_s_colour.exe -lm',gcc,inc,fullfile(here,'timer_colour.c')));
for s = [strcat('s_',N) {'s_colour'}], [~,o] = system(sprintf('.\\t_%s.exe',s{1})); fprintf('%s',o); end
end
function run_c(cmd), [e,o] = system(cmd); if e, error('Compiling failed:\n%s',o); end, end
