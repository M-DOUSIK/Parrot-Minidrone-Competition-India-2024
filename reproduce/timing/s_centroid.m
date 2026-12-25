function w=s_centroid(M) %#codegen
[t,f,w]=ct_law(M,2,[1 1 0],0.2,0.2); w=w+double(t)+double(f); end
