% if DEBUG_COUNTFAKE is True, it will jump to this function to count fake
% pairs (points)

if countfakespots_buff ~=0

    countfake = countfake+1;
    fakespots(countfake) = struct('dir',filelist_strcut(ind_file).folder, ...
        'filename',filelist_strcut(ind_file).name, ...
        'value',countfakespots_buff);

    % figure(fig_countfake);
    % imagesc(i_thd); axis image; colormap gray; hold on;
    % plot(pupil_center_pix(1),pupil_center_pix(2),'xr'); hold on;
    % viscircles(pupil_center_pix,pupil_radii_pix,'LineStyle','--','LineWidth',0.1); hold on;
    % plot(lensarrinpupil_coord_arr_pix(:,1),lensarrinpupil_coord_arr_pix(:,2),'xg','MarkerSize',3); hold on;
    % plot(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),'b',Marker='diamond',LineStyle='none'); hold on;
    % plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'+c','MarkerSize',3); hold on;
    % quiver(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),vec(:,1),vec(:,2),'off'); hold on;
    % title(filepath,'Interpreter','none'); 
    % drawnow;hold off;
    % 
    % %save figure
    % figfold = '../data/countfakeimages/10/';
    % figname = filelist_strcut(ind_file).name;
    % figfullpath = [figfold,figname];
    % saveas(gcf,figfullpath);

end
disp(['fakespots till now is ',num2str(countfake)]);
disp([num2str(ind_file),'of',num2str(filelen)]);

%%


