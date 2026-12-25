function w=s_common(M) %#codegen
% counts used by all six methods: right, left, take-off and docking windows
r=int32(0); l=int32(0); for k=1:86, if M(k,111)==255, r=r+1; end, if M(k,51)==255, l=l+1; end, end
a=int32(0); for k=56:81, if M(51,k)==255, a=a+1; end, end, for k=81:106, if M(51,k)==255, a=a-1; end, end
D=int32(0); for k=51:111, if M(61,k)==255, D=D+1; end, end
w=double(r>=1)+2*double(l>=1)+double(r-l)+double(a)+100*double(D>=36&&D<42); end
