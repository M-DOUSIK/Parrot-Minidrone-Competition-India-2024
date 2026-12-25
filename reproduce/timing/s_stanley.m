function w=s_stanley(M) %#codegen
[t,f,w]=ct_law(M,4,[2 .5 0],0.2,0.2); w=w+double(t)+double(f); end
