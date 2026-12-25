function w=s_pursuit(M) %#codegen
[t,f,w]=ct_law(M,3,[.25 1 0],0.2,0.2); w=w+double(t)+double(f); end
