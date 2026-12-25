function w=s_mpc(M) %#codegen
[t,f,w]=ct_law(M,5,[.05 .003 0],0.2,0.2); w=w+double(t)+double(f); end
