function w=s_hough(M) %#codegen
[t,f,w]=ct_law(M,1,[2 3 0],0.2,0.2); w=w+double(t)+double(f); end
