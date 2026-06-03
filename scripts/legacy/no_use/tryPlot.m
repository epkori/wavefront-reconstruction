

%%
figure;
imagesc(i_thd); axis image; colormap gray;
title('Threshold');

%%

figure;
imagesc(i_thd); axis image; colormap gray; hold on;
plot(pupil_center(1),pupil_center(2),'xr'); hold on;
viscircles(pupil_center,pupil_radii,'LineStyle','--','LineWidth',0.1); hold on;
plot(spot_coord_arr(:,1),spot_coord_arr(:,2),'+c','MarkerSize',1); hold on;

%%
figure;
imagesc(I); axis image; colormap gray; hold on;
plot(pupil_center(1),pupil_center(2),'xr'); hold on;
viscircles(pupil_center,pupil_radii,'LineStyle','--','LineWidth',0.1); hold on;
plot(grid_pupil_coord_arr(:,1),grid_pupil_coord_arr(:,2),'xg','MarkerSize',10); hold on;
plot(spot_coord_arr(:,1),spot_coord_arr(:,2),'+c','MarkerSize',10); hold on;
quiver(grid_pupil_coord_arr(:,1),grid_pupil_coord_arr(:,2),vec(:,1),vec(:,2),'off'); hold on;
title('final detected regions');


%%
figure;
surf(wfXX,wfYY, wfTest);
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Original surface');

%%

figure;
surf(wfXX,wfYY, zReconstructed);
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Reconstructed surface');

%% 04-28 plot for ppt

figure;
imagesc(I); colormap gray; axis equal; hold on;
plot(lensarr_coord_arr_pix(:,1),lensarr_coord_arr_pix(:,2),'xg')
plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'b',Marker='diamond',LineStyle='none'); hold on;

%% 0502 plot vec before filter and after filter
figure;
imagesc(i_thd); colormap gray; axis equal; hold on;
%
vec_ori = [grid_zzdx(:),grid_zzdy(:)];
plot(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),'b',Marker='diamond',LineStyle='none'); hold on;
plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'+c','MarkerSize',3); hold on;
quiver(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),vec_ori(:,1),vec_ori(:,2),'off'); hold on;

figure;
imagesc(i_thd); colormap gray; axis equal; hold on;
%
vec_ori = [grid_zzdx(:),grid_zzdy(:)];
plot(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),'b',Marker='diamond',LineStyle='none'); hold on;
plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'+c','MarkerSize',3); hold on;
quiver(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),vec(:,1),vec(:,2),'off'); hold on;

%% try plot IN find spots and pupil area
figure;
imagesc(i_thd); colormap gray; axis equal; hold on;
plot(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),'b',Marker='diamond',LineStyle='none'); hold on;
plot(spotsfull_coord_arr_pix(:,1),spotsfull_coord_arr_pix(:,2),'+c','MarkerSize',3); hold on;

