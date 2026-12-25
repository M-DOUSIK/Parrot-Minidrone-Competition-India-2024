function M=s_colour(I,p) %#codegen
% colour detection, Eqs. (1) to (3): I 120x160x3 RGB image, p reference colour kept from take-off
M=zeros(120,160,'uint8'); for c=1:160, for r=1:120
 if abs(int16(I(r,c,1))-int16(p(1)))<=20 && abs(int16(I(r,c,2))-int16(p(2)))<=20 && abs(int16(I(r,c,3))-int16(p(3)))<=20, M(r,c)=255; end, end, end
end
