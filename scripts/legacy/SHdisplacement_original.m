function [grid_zzdx,grid_zzdy,countfakespots,pcenter,pradius] = SHdisplacement(spot_coord_arr,lensarrinpupil_coord_arr_pix,ref_inpupil_zdxdy,sh_gridsize_pix,tagUsingref)
% new func, assgin displacement values to every effective pupil grid

% spot arrays 'locations' (indexes, in columns and rows) in grid_pupil_coord_arr
% multiple spots may locate in same grid
spot_x_in_grid_hash=  round((spot_coord_arr(:,1) - min(lensarrinpupil_coord_arr_pix(:,1)))/sh_gridsize_pix)+1;
spot_y_in_grid_hash = round((spot_coord_arr(:,2) - min(lensarrinpupil_coord_arr_pix(:,2)))/sh_gridsize_pix)+1;

spot_in_grid_hash = [spot_x_in_grid_hash,spot_y_in_grid_hash]; % [col row]

%% assign displacement values to the reshaped pupil grid

% re-order the cropped sub-regions
grid_x = min(lensarrinpupil_coord_arr_pix(:,1)):sh_gridsize_pix:max(lensarrinpupil_coord_arr_pix(:,1));
grid_y = min(lensarrinpupil_coord_arr_pix(:,2)):sh_gridsize_pix:max(lensarrinpupil_coord_arr_pix(:,2));
[grid_xx,grid_yy] = meshgrid(grid_x,grid_y);

if tagUsingref
    ref_zzdx = reshape(ref_inpupil_zdxdy(:,1),size(grid_xx));
    ref_zzdy = reshape(ref_inpupil_zdxdy(:,2),size(grid_xx));
else
    ref_zzdx = zeros(size(grid_xx));
    ref_zzdy = zeros(size(grid_xx));
end

grid_zzdx = nan(size(grid_xx));
grid_zzdy = grid_zzdx;
grid_buff = zeros(size(grid_xx));  % record region with multiple values
countfakespots = 0;
for i = 1:size(spot_in_grid_hash,1)
    col = spot_in_grid_hash(i,1);
    row = spot_in_grid_hash(i,2);

    if col<1 || col> size(grid_xx,2) || row<1 || row> size(grid_xx,1)
        continue; % sometimes spot values are still outside pupil grids, don't konw why
    end

    if isnan(grid_zzdx(row,col)) && grid_buff(row,col) == 0 
        grid_zzdx(row,col) = spot_coord_arr(i,1) - grid_xx(row,col) - ref_zzdx(row,col) ;
        grid_zzdy(row,col) = spot_coord_arr(i,2) - grid_yy(row,col) - ref_zzdy(row,col) ;
        grid_buff(row,col) = 1;
    elseif  grid_buff(row,col) ==1  % 1 means it already assigned one or more values
        countfakespots = countfakespots+1;
        %grid_zzdx(row,col) = nan;   % remove assigned values
        %grid_zzdy(row,col) = nan;
    end
end


%% re-calculate pupil center and radius
px_hash_range = [min(spot_in_grid_hash(:,1)),max(spot_in_grid_hash(:,1))];
py_hash_range = [min(spot_in_grid_hash(:,2)),max(spot_in_grid_hash(:,2))];

pcenter_hash = [mean(px_hash_range),mean(py_hash_range)];  % [col row]

px = grid_xx(floor(pcenter_hash(2)),floor(pcenter_hash(1))) + sh_gridsize_pix* (pcenter_hash(1)-floor(pcenter_hash(1)));
py = grid_yy(floor(pcenter_hash(2)),floor(pcenter_hash(1))) + sh_gridsize_pix* (pcenter_hash(2)-floor(pcenter_hash(2)));

pcenter = [px,py];
pradius = max(max(px_hash_range)-min(px_hash_range),max(py_hash_range)-min(py_hash_range))*sh_gridsize_pix/2;

%% plot to verify
% figure;
% imagesc(zeros(2048));colormap gray;axis equal;hold on;
% plot(lensarrinpupil_coord_arr_pix(:,1),lensarrinpupil_coord_arr_pix(:,2),'+b'); hold on;
% 
% for ind_rect = 1:size(lensarrinpupil_coord_arr_pix,1)
%     pos = [lensarrinpupil_coord_arr_pix(ind_rect,1)-sh_gridsize_pix/2,...
%         lensarrinpupil_coord_arr_pix(ind_rect,2)-sh_gridsize_pix/2,...
%         sh_gridsize_pix,...
%         sh_gridsize_pix];
%     rectangle(Position=pos,EdgeColor='b'); hold on
% end
% % detected spots (insider pupil)
% plot(spot_coord_arr(:,1),spot_coord_arr(:,2),'xr'); hold on;
% text(spot_coord_arr(:,1),spot_coord_arr(:,2),num2str(spot_in_grid_hash)); hold on;
% plot(pcenter(1),pcenter(2),'or');hold on;
% viscircles(pcenter,pradius,LineStyle="--",Color='r');



end