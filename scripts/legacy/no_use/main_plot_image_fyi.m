%%
figure;
% original image(after thd)
imagesc(i_thd); colormap gray; axis equal; hold on;
% detected spots (full area)
plot(spotsfull_coord_arr_pix(:,1),spotsfull_coord_arr_pix(:,2),'xm');hold on;
% detected spots (insider pupil)
plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'xc'); hold on;
% pupil center and radius
plot(pupil_center_pix(1),pupil_center_pix(2),'+r'); hold on;
viscircles(pupil_center_pix,pupil_radii_pix,LineStyle="--",Color='r'); hold on;
% rectanglar sub regions and centers
plot(lensarr_coord_arr_pix(:,1),lensarr_coord_arr_pix(:,2),'+g'); hold on;
for ind_rect = 1:size(lensarr_coord_arr_pix,1)
    pos = [lensarr_coord_arr_pix(ind_rect,1)-sh_lenspitch_pix/2,...
        lensarr_coord_arr_pix(ind_rect,2)-sh_lenspitch_pix/2,...
        sh_lenspitch_pix,...
        sh_lenspitch_pix];
    rectangle(Position=pos,EdgeColor='b'); hold on
end
% ref. spots
plot(lensarr_coord_arr_pix(:,1)+ref_full_zdxdy(:,1), ...
    lensarr_coord_arr_pix(:,2)+ref_full_zdxdy(:,2), ...
    Marker="diamond",Color='b',LineStyle='none'); hold on;


