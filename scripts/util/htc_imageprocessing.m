clear all
close all



Ib = im2single(imread("D:\test3\1_SH_rot_960_960_coord_960_960_r_avg.png"));

%%
J = imadjust(Ib,stretchlim(Ib,0),[]);
%J = histeq(J,256);
%figure
imshow(J)
imwrite(J, "")