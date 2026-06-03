function [spot_coord_arr,radii_new] = SHfindspotcenter(i_thd,grid_pupil_coord_arr,sh_gridsize_pix,center)
%----- determine the mass center of the spot in each of the subarea (grid)
if mod(sh_gridsize_pix,2)==0
    sh_gridsize_pix = sh_gridsize_pix+1;
end

i_thd = double(i_thd);
spot_coord_arr = nan(size(grid_pupil_coord_arr));
radii_new = 0;
for index = 1:size(grid_pupil_coord_arr,1)
    centerx = grid_pupil_coord_arr(index,1);
    centery = grid_pupil_coord_arr(index,2);
    
    % [centery-(sh_gridsize_pix-1)/2 , centery+(sh_gridsize_pix-1)/2, 
    %     centerx-(sh_gridsize_pix-1)/2 , centerx+(sh_gridsize_pix-1)/2 ]
    %     % for debug
    i_sub = i_thd( ...
        max(centery-(sh_gridsize_pix-1)/2,1) : min(centery+(sh_gridsize_pix-1)/2,size(i_thd,1)), ...
        max(centerx-(sh_gridsize_pix-1)/2,1) : min(centerx+(sh_gridsize_pix-1)/2,size(i_thd,2)) ...
        );
    
    if sum(i_sub(:))> max(i_thd(:))/10 && sum(double(i_sub(:)>0)) >= 9
        [xx_sub,yy_sub] = meshgrid( ...
            centerx-(sh_gridsize_pix-1)/2 : centerx+(sh_gridsize_pix-1)/2, ...
            centery-(sh_gridsize_pix-1)/2 : centery+(sh_gridsize_pix-1)/2 ...
            );
        spot_x = sum(i_sub(:).*xx_sub(:))/sum(i_sub(:));
        spot_y = sum(i_sub(:).*yy_sub(:))/sum(i_sub(:));
        spot_coord_arr(index,:) = [spot_x,spot_y];
        radii_current = sqrt((centerx-center(1))^2+(centery-center(2))^2);
        if radii_current>radii_new
            radii_new = radii_current;
        end
            
    else
        % disp(['no spot in sub area [',num2str(grid_pupil_coord_arr(ind_eff,:)),']']);
    end

end
end