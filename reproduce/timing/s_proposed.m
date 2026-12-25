function w=s_proposed(M) %#codegen
% steering decision of the proposed method: top row, columns 74 to 88
rc=int32(0); for k=74:81, if M(1,k)==255, rc=rc+1; end, end
lc=int32(0); for k=81:88, if M(1,k)==255, lc=lc+1; end, end
t=M(1,81)==255; f=t && abs(rc-lc)<=1; w=0; if ~f, if rc<lc, w=0.1; elseif rc>lc, w=-0.1; end, end
w=w+double(t)+double(f); end
