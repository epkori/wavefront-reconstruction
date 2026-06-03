function [lensarr_coord_arr_pix,lensarr_sz] = SHcreategrid(i_thd, lensarr_center_pix,sh_lenspitch_pix)
%-----grid_coord_arr: all the grid center coordniate------
%-----grid_pupil_coord_arr: effective gird center coord-----
%2024-04-26 update：
% only get lensarr_coord_arr_pix *


% center: pupil center (in pixel);
% grid_center: grids's center (from sensor center ofset by (25,25); in pixel)

%%all the grid
lensarr_start_buff_x_pix = lensarr_center_pix(1)- sh_lenspitch_pix*floor(lensarr_center_pix(1)/sh_lenspitch_pix);
lensarr_start_buff_y_pix = lensarr_center_pix(2)- sh_lenspitch_pix*floor(lensarr_center_pix(2)/sh_lenspitch_pix);

lensarr_center_arr_y_ = lensarr_start_buff_y_pix:sh_lenspitch_pix:size(i_thd,1);
lensarr_center_arr_x_ = lensarr_start_buff_x_pix:sh_lenspitch_pix:size(i_thd,2);

[lensarr_center_arr_xx,lensarr_center_arr_yy] = meshgrid(lensarr_center_arr_x_,lensarr_center_arr_y_);
lensarr_coord_arr_pix = [lensarr_center_arr_xx(:),lensarr_center_arr_yy(:)];
lensarr_sz = size(lensarr_center_arr_xx);

%*
% % effective
% lensarr_coord_arr_relative = [lensarr_coord_arr_pix(:,1)-pupil_center_pix(1),lensarr_coord_arr_pix(:,2)-pupil_center_pix(2)];
% ind_effective = (abs(lensarr_coord_arr_relative(:,1))<= pupil_radii_pix*1.05) & (abs(lensarr_coord_arr_relative(:,2))<= pupil_radii_pix*1.05);
% 
% gridinpupil_coord_arr_pix = lensarr_coord_arr_pix(ind_effective,:);

%% plot
% figure;
% imagesc(i_thd); colormap gray; hold on;
% plot(center(1),center(2),'xr'); hold on;
% PLOT_cir = viscircles(center,radii,'LineStyle','--','LineWidth',0.1);
% axis equal;
% % plot rectangles
% for ind_aoi = 1:size(grid_coord_arr,1)
%     aoix = grid_coord_arr(ind_aoi,1);
%     aoiy = grid_coord_arr(ind_aoi,2);
%     position = [aoix-ceil(sh_gridsize_pix/2),aoiy-ceil(sh_gridsize_pix/2),sh_gridsize_pix,sh_gridsize_pix];
%     rectangle('Position', position, 'LineStyle','--','EdgeColor', 'b', 'LineWidth', 0.1);
% end
% 
% hold on;
% for ind_eff = 1:size(grid_pupil_coord_arr,1)
%     plot(grid_pupil_coord_arr(ind_eff,1),grid_pupil_coord_arr(ind_eff,2),'xg');
% end
% hold off;

end