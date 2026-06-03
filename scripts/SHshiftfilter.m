function [grid_zzdx_refine,grid_zzdy_refine,eta] = SHshiftfilter(grid_zzdx,grid_zzdy,pupil_grid,sh_lenspitch,radii_grid)

% x,y,r in mm
x = (min(pupil_grid(:,1)):max(pupil_grid(:,1)))*sh_lenspitch;
y = (min(pupil_grid(:,2)):max(pupil_grid(:,2)))*sh_lenspitch;
r = radii_grid*sh_lenspitch;

[xx,yy] = meshgrid(x,y);
xx_norm = xx/r;
yy_norm = yy/r;

% 
inpupil = xx_norm.^2+yy_norm.^2<1;
eta_x = sum(~isnan(grid_zzdx(inpupil)))/(length(grid_zzdx(inpupil)));
eta_y = sum(~isnan(grid_zzdy(inpupil)))/(length(grid_zzdy(inpupil)));
% how reliable are these two data (how many valid values are in the data)
eta = eta_x * eta_y;

% fill missing data
grid_zzdx_refine = fillmissing(grid_zzdx,"spline",'EndValues','extrap');
% grid_zzdx_refine = grid_zzdx;
grid_zzdx_refine(~inpupil) = nan;
grid_zzdy_refine = fillmissing(grid_zzdy,"spline",'EndValues','extrap');
% grid_zzdy_refine = grid_zzdy;
grid_zzdy_refine(~inpupil) = nan;


end