function [wavefront,xx,yy,zReconstructed,coeffs, dwdxx_inpupil, GradZ, xx_norm, yy_norm] = SHreconwf(dwdxy,pupil_grid,sh_lenspitch,radii_grid,METHOD, IGNORE_TIP_TILT, IGNORE_DEFOCUS)

% build wavefront
% all in unit: sensor pixel
% contains nan values

%2024-05-01 

%2024-04-26 now it's resovled. Every grid within the pupil is interplated
%with valid values
% % !!!NEED TO REFINE:
% % there is an issue that inside the pupil there might be nan values during
% % calculation, but it should be avioded. all the values in pupil should be
% % filled with valid values, otherwise linear integration is untrustable.

%% all swtich to unit of mm
% x = (round(min(pupil_grid(:,1))):round(max(pupil_grid(:,1))))*sh_lenspitch;
% y = (round(min(pupil_grid(:,2))):round(max(pupil_grid(:,2))))*sh_lenspitch;
x = unique(pupil_grid(:,1))*sh_lenspitch;
y = unique(pupil_grid(:,2))*sh_lenspitch;

r = radii_grid*sh_lenspitch;

[xx,yy] = meshgrid(x,y);

xx_norm = xx/r;
yy_norm = yy/r;



dwdxx = reshape(dwdxy(:,1),size(xx));
dwdyy = reshape(dwdxy(:,2),size(yy));
%% fill NAN pos. with valid values
inpupil = xx_norm.^2+yy_norm.^2<1;
% eta_x = sum(~isnan(dwdxx(inpupil)))/(length(dwdxx(inpupil)));
% eta_y = sum(~isnan(dwdyy(inpupil)))/(length(dwdyy(inpupil)));
% % how reliable are these two data (how many valid values are in the data)
% eta = eta_x * eta_y;
% 
% % fill missing data
% dwdxx_fill = fillmissing(dwdxx,"spline",'EndValues','extrap');
% dwdxx_fill(~inpupil) = nan;
% dwdyy_fill = fillmissing(dwdyy,"spline",'EndValues','extrap');
% dwdyy_fill(~inpupil) = nan;

%% interplate more data 
% x2 = (min(pupil_grid(:,1)):1/4:max(pupil_grid(:,1)))*sh_lenspitch;
% y2 = (min(pupil_grid(:,2)):1/4:max(pupil_grid(:,2)))*sh_lenspitch;
% 
% [xx2,yy2] = meshgrid(x2,y2);
% xx2_norm = xx2/r;
% yy2_norm = yy2/r;
% 
% 
% dwdxx2_flat = interp2(xx_norm,yy_norm,dwdxx_fill,xx2_norm(:),yy2_norm(:),'cubic');
% dwdxx2 = reshape(dwdxx2_flat,size(xx2_norm));
% dwdyy2_flat = interp2(xx_norm,yy_norm,dwdyy_fill,xx2_norm(:),yy2_norm(:),'cubic');
% dwdyy2 = reshape(dwdyy2_flat,size(xx2_norm));
% 
% inpupil2 = xx2_norm.^2+yy2_norm.^2<1;
% dwdxx2(~inpupil2) = nan;
% dwdyy2(~inpupil2) = nan;
% 
% dwdxx_fill = dwdxx2;
% dwdyy_fill = dwdyy2;
% xx_norm = xx2_norm;
% yy_norm = yy2_norm;
% xx = xx2;
% yy = yy2;
% inpupil = inpupil2;
% sh_lenspitch = sh_lenspitch/4;

%% linear integration
wavefront_init = cumsum(dwdxx,2,'omitnan') *sh_lenspitch + cumsum(dwdyy, 1,'omitnan') * sh_lenspitch;
wavefront_init(~inpupil) = nan;

[~,index_center] = min(xx_norm.^2+yy_norm.^2,[],"all");
wavefront = wavefront_init - wavefront_init(index_center);

%% data reconstruct
i_outpupil = ~inpupil(:);
switch METHOD
    case 1
        j_max = 36; % 0 to 36
        
        % % no longer use functions: coeffs = fitZernike_v2(xx_norm, yy_norm, wavefront, j_max);
        ii_isnan = isnan(wavefront);
        ii_outpupil = xx_norm.^2+yy_norm.^2 >= 1;
        Z = zernikeBasis2(j_max,xx_norm(~ii_isnan&~ii_outpupil),yy_norm(~ii_isnan&~ii_outpupil));

        % kick out nan values and locations
        z_eff = wavefront(~ii_isnan&~ii_outpupil);

        coeffs = Z\z_eff(:); 

    case 2
        j_max = 36;

        % % no longer use functions:coeffs = fitGradZernike_v2(xx_norm,yy_norm,dwdxx,dwdyy,j_max);
        ii_isnan = isnan(dwdxx)|isnan(dwdyy);
        ii_outpupil = xx_norm.^2+yy_norm.^2 >= 1;

        GradZ = zernikeDerivatives(xx_norm(~ii_outpupil&~ii_isnan),yy_norm(~ii_outpupil&~ii_isnan),j_max);
        dwdxx_inpupil = dwdxx(~ii_outpupil&~ii_isnan);
        dwdyy_inpupil = dwdyy(~ii_outpupil&~ii_isnan);

        gradz = [dwdxx_inpupil(:);dwdyy_inpupil(:)];
        coeffs4_ = GradZ(:,2:end)\gradz;

        coeffs = [0;coeffs4_];

end

if IGNORE_TIP_TILT
    coeffs(2) = 0;
    coeffs(3) = 0;
end
if IGNORE_DEFOCUS
    coeffs(5) = 0;
end

% Test for only keeping defocus
%idx = 5;
%mask = false(size(coeffs));
%mask(idx) = true;
%coeffs(~mask) = 0;


zReconstructed = reconstructZernike2(xx_norm, yy_norm,j_max, coeffs,i_outpupil);
% 
% figure;
% subplot(1,2,1);
% surf(xx,yy,wavefront);
% xlabel('X');
% ylabel('Y');
% zlabel('Z');
% title('Original surface');
% subplot(1,2,2);
% mesh(xx,yy,zReconstructed);
% title('Reconstructed surface');
% xlabel('X');
% ylabel('Y');
% zlabel('Z');
% 

end