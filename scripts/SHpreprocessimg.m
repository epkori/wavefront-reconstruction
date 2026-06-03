function  i_thd = SHpreprocessimg(I,THD_VALUE,TAG_SHOW)
%----- preprocess SH image ------
%----- thd filter

i_thd = I;
i_thd(i_thd<=THD_VALUE) = 0;

if TAG_SHOW
    figure;
    subplot(1,2,1)
    imagesc(i_thd);
    title('after thd');
    axis image;
    
    subplot(1,2,2)
    imagesc(I);
    title('orignal img');
    axis image;
end
% 
% err_thd = double(I - i_thd);
% figure;
% imagesc(err_thd);
% axis equal;
% colorbar;

end