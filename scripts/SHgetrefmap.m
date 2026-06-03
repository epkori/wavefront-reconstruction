function [ref_full_zdxdy_refine,lensarr_coord_arr_pix_refine,lensarr_offset] = SHgetrefmap(filelist_ref_str,lensarr_coord_arr_pix_ori,lensarr_sz,sh_lenspitch_pix, sh_lensfocal)

% ----------------------------------------------------------------------------------------------------
%2024-04-30
%with the help of spots in ref images, define the ref. centers. and
%calculate the offset of default lens array centers so that lens array
%centers, also known as centers of the sereach box, can be as close to the
%ref. spots as possible.
%
%inputs:
%
% ---filelist_ref_str---:       folder of the ref. images
% ---lensarr_coord_arr_pix---:  current lens arr coord., in pixels
% ---lensarr_sz---:             size of the lens grid
% ---sh_lenspitch_pix---:       lens array spacing, in pixels
%
%outputs:
%
% (removed)---ref_full_zdxdy---:         vectors from lens array centers to the 
%                               ref. spots. same size as lens array centers,
%                               and **contain nan values**
% 
% ----------------------------------------------------------------------------------------------------

BOOL_PLOT_REFERENCE_MAP = 0;

filelist_ref_strcut = dir(filelist_ref_str);
filelen_ref = length(filelist_ref_strcut);

grid_zzdx_buff = zeros(lensarr_sz);
grid_zzdy_buff = zeros(lensarr_sz);
grid_zzdx_countbuff = zeros(lensarr_sz);
grid_zzdy_countbuff = zeros(lensarr_sz);


for ind_file = 1:filelen_ref
    %%

    filepath = [filelist_ref_strcut(ind_file).folder,'\',filelist_ref_strcut(ind_file).name];
    I = imread(filepath);
    THD_VALUE = max(I(:))/6;
    debug_plot = 0;
    %i_thd = SHpreprocessimg(I,THD_VALUE,debug_plot);
    i_thd = I;
    gsSigma = []; 
    threshold = [];
    minSpotsMode = 0;
    maxSpotsMode = 0;
    [pupil_center_pix,pupil_radii_pix,spotsfull_coord_arr_pix] = SHfindpupil_v2(i_thd,gsSigma,threshold, minSpotsMode,maxSpotsMode, true);

    %%
    % YWM: Filter out detected spots outside the extended (twice radius) pupil area
    pupil_radii_pix = pupil_radii_pix*2;    % make a trick, enlarge pupil raidus to cover all the detected spots
    ind_pupil = ...
        (spotsfull_coord_arr_pix(:,1)-pupil_center_pix(1)).^2 + ...
            (spotsfull_coord_arr_pix(:,2)-pupil_center_pix(2)).^2 < pupil_radii_pix^2;
    spot_coord_arr_pix = spotsfull_coord_arr_pix(ind_pupil,:);
    % spot_ref_buff(:,:,ind_file) = spot_coord_arr_pix;

    % effective.//  For reference, the effective area is all the image size
    tagUsingref = 0;
    [grid_zzdx,grid_zzdy] = SHdisplacement(spot_coord_arr_pix,lensarr_coord_arr_pix_ori,[],sh_lenspitch_pix,tagUsingref, "zernike", 1, sh_lensfocal);
    %grid_zzdx_buff = grid_zzdx_buff + fillmissing(grid_zzdx,"spline",'EndValues','extrap');
    %grid_zzdy_buff = grid_zzdy_buff + fillmissing(grid_zzdy,"spline",'EndValues','extrap');

    % 累加非NAN的部分； NAN的部分不管
    grid_zzdx_buff(~isnan(grid_zzdx)) = grid_zzdx_buff(~isnan(grid_zzdx)) + grid_zzdx(~isnan(grid_zzdx));
    grid_zzdx_countbuff(~isnan(grid_zzdx)) = grid_zzdx_countbuff(~isnan(grid_zzdx))+1;
    
    grid_zzdy_buff(~isnan(grid_zzdy)) = grid_zzdy_buff(~isnan(grid_zzdy)) + grid_zzdy(~isnan(grid_zzdy));
    grid_zzdy_countbuff(~isnan(grid_zzdy)) = grid_zzdy_countbuff(~isnan(grid_zzdy))+1;
    
    
    vec = [grid_zzdx(:),grid_zzdy(:)];
    size(vec);
    % 
    % 
    % figure;
    % imagesc(i_thd); colormap gray; axis equal; hold on;
    % plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'+r'); hold on;
    % plot(lensarrinpupil_coord_arr_pix(:,1),lensarrinpupil_coord_arr_pix(:,2),'xb'); hold on;
    % for ind_aoi = 1:size(lensarrinpupil_coord_arr_pix,1)
    %     aoix = lensarrinpupil_coord_arr_pix(ind_aoi,1);
    %     aoiy = lensarrinpupil_coord_arr_pix(ind_aoi,2);
    %     position = [aoix-ceil(sh_lenspitch_pix/2),aoiy-ceil(sh_lenspitch_pix/2),sh_lenspitch_pix,sh_lenspitch_pix];
    %     rectangle('Position', position, 'LineStyle','--','EdgeColor', 'b', 'LineWidth', 0.1);
    % end
    % quiver(lensarrinpupil_coord_arr_pix(:,1),lensarrinpupil_coord_arr_pix(:,2),vec(:,1),vec(:,2),'off'); hold on;
    % drawnow;
end

ref_full_zdxdy_ori = [grid_zzdx_buff(:)./grid_zzdx_countbuff(:),grid_zzdy_buff(:)./grid_zzdy_countbuff(:)];

% refine the offset of lens array centers, and thereby refine ref. vectors
lensarr_offset = mean(ref_full_zdxdy_ori,'omitnan');
lensarr_coord_arr_pix_refine = lensarr_coord_arr_pix_ori + lensarr_offset;
ref_full_zdxdy_refine = lensarr_coord_arr_pix_ori + ref_full_zdxdy_ori - lensarr_coord_arr_pix_refine;

% % plot (debug)
if BOOL_PLOT_REFERENCE_MAP
    figure;
    imagesc(i_thd); colormap gray;  hold on;
    plot(lensarr_coord_arr_pix_refine(:,1),lensarr_coord_arr_pix_refine(:,2),'xg'); hold on;
    plot(lensarr_coord_arr_pix_refine(:,1)+ref_full_zdxdy_refine(:,1),lensarr_coord_arr_pix_refine(:,2)+ref_full_zdxdy_refine(:,2),Marker="diamond",LineStyle="none",Color='b');
    %plot(vec(:,1),vec(:,2),Marker="diamond",LineStyle="none",Color='r');
    axis equal;
    title("debug")
end

end