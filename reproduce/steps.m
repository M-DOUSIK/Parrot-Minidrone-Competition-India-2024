function steps(m)
% movement increments as parameters (published values MV=0.001, CR=0.0005, TN=0.001)
ch=find(sfroot,'-isa','Stateflow.Chart','Name','Line-follower Algorithm'); s=find(ch,'-isa','Stateflow.State');
for k=1:numel(s)
  L=s(k).LabelString; n=s(k).Name;
  if contains(n,'Correction'), L=regexprep(L,'(?<![\d.])0\.0005(?!\d)','CR'); elseif contains(n,'Turn'), L=regexprep(L,'(?<![\d.])0\.001(?!\d)','TN'); elseif strcmp(n,'Move'), L=regexprep(L,'(?<![\d.])0\.001(?!\d)','MV'); end
  if ~strcmp(L,s(k).LabelString), fprintf('STEP %s: %s\n',n,strrep(L,newline,' | ')); s(k).LabelString=L; end
end
for p={'MV','CR','TN'}, d=Stateflow.Data(ch); d.Name=p{1}; d.Scope='Parameter'; d.Tunable=false; end
end
