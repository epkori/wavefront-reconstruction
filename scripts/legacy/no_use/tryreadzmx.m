%%
clear
close all;


% c = 0.00000657 * 550e-6;
% c = 1.8858*550e-6/sqrt(3);        %1d
c = 3.77237520	*550e-6/sqrt(3);    %2d
fl = -2^2/c/4/sqrt(3);
fl_dpt = 1/fl*1000;
%%
% fp = '../data/zemaxdata/geo_img_data.txt';
fp = '../data/zemaxdata/geo_img_data_2dpt_dense.txt';
matx = readmatrix(fp,"NumHeaderLines",17);
%%
ibw = imbinarize(matx);
figure;
imagesc(ibw); axis equal;colormap gray;
title('bw image');
figure;
imagesc(matx); axis equal;colormap gray;
title('geo image');
%%
status = regionprops(ibw,'Centroid');

ct = cat(1,status.Centroid);

figure;
imagesc(ibw);axis equal, colormap gray; hold on;
plot(ct(:,1),ct(:,2),'xb'); 
title('bw image and spot centers');
%%
ctx = ct(:,1);
cty = ct(:,2);

pupil_center = [ (max(ctx)+min(ctx))/2 , (max(cty)+min(cty))/2 ];
pupil_radius = max((max(ctx)-min(ctx))/2, (max(cty)-min(cty))/2);
% pupil_center = [101/2,101/2];
% pupil_radius = 2/0.05;

figure;
imagesc(ibw);axis equal, colormap gray; hold on;
plot(ct(:,1),ct(:,2),'xb'); hold on;
plot(pupil_center(1),pupil_center(2),'xr'); hold on;
viscircles(pupil_center,pupil_radius,LineStyle="--",Color="r");
title(['center is ',num2str(pupil_center),' , raidus is ', num2str(pupil_radius,"%.2f")]);

%% set sub regions

sensorpitch_pix2mm = 5/1000;   % mm
subregpitch_mm = 0.3;         % mm
subregpitch = subregpitch_mm/sensorpitch_pix2mm;       % pixel - unified to pixel
subfocal = 13.8;
rectx = 1;
recty = 1;

figure;
imagesc(ibw);axis equal, colormap gray; hold on;
plot(ct(:,1),ct(:,2),'xb'); hold on;
plot(pupil_center(1),pupil_center(2),'xr'); hold on;
viscircles(pupil_center,pupil_radius,LineStyle="--",Color="r");

subreg_centers = [];
ind = 1;
for rectx = (1:subregpitch:size(ibw,1)-subregpitch)
    for recty = (1:subregpitch:size(ibw,2)-subregpitch)
        rectangle(Position=[rectx,recty,subregpitch,subregpitch],EdgeColor='g'); hold on;
        subreg_centers(ind,1) = rectx + subregpitch/2;
        subreg_centers(ind,2) = recty + subregpitch/2;
        plot( subreg_centers(ind,1), subreg_centers(ind,2),'+g'); hold on;
        ind = ind+1;
    end
end

%% displacement 1/2

% re-order ref centers
refx = min(subreg_centers(:,1)):subregpitch:max(subreg_centers(:,1));
refy = min(subreg_centers(:,2)):subregpitch:max(subreg_centers(:,2));
[refxx,refyy] = meshgrid(refx,refy);
refxy = [refxx(:),refyy(:)];

%
spots = ct;
spots_indexInRef = ceil((spots-[0,0])/subregpitch);  % [col, row]

% plot to check
figure;
imagesc(ibw);axis equal, colormap gray; hold on;
plot(ct(:,1),ct(:,2),'xb'); hold on;
plot(pupil_center(1),pupil_center(2),'xr'); hold on;
viscircles(pupil_center,pupil_radius,LineStyle="--",Color="r"); hold on;
plot(subreg_centers(:,1),subreg_centers(:,2),'+g'); hold on;
for i = 1:size(subreg_centers,1)
    rectangle(Position= ...
        [subreg_centers(i,1)-subregpitch/2, subreg_centers(i,2)-subregpitch/2,...
        subregpitch,subregpitch],EdgeColor='g'); hold on;
end

for i = 1:size(spots,1)
    text(spots(i,1),spots(i,2),num2str(spots_indexInRef(i,:)));hold on;
end

%%
dxx = nan(size(refxx));
dyy = nan(size(refxx));
dxy_bool = zeros(size(dxx));

% assign values from spots(spots_indexInRef) to dxy
for i = 1:size(spots,1)
    row = spots_indexInRef(i,2);
    col = spots_indexInRef(i,1);
    
    if dxy_bool(row,col) == 0   % never assign values to this index
        dxx(row,col) = spots(i,1)-refxx(row,col);
        dyy(row,col) = spots(i,2)-refyy(row,col);
        dxy_bool(row,col) = 1;  % value assigned
    end
end
dxy = [dxx(:),dyy(:)];


figure;
imagesc(ibw);axis equal, colormap gray; hold on;
plot(ct(:,1),ct(:,2),'xb'); hold on;
plot(pupil_center(1),pupil_center(2),'xr'); hold on;
viscircles(pupil_center,pupil_radius,LineStyle="--",Color="r"); hold on;
plot(subreg_centers(:,1),subreg_centers(:,2),'+g'); hold on;
for i = 1:size(subreg_centers,1)
    rectangle(Position= ...
        [subreg_centers(i,1)-subregpitch/2, subreg_centers(i,2)-subregpitch/2,...
        subregpitch,subregpitch],EdgeColor='g'); hold on;
end

quiver(refxy(:,1),refxy(:,2),dxy(:,1),dxy(:,2),'off');

%% all in pupil, wtr pupil center
xx = refxx - pupil_center(:,1);
yy = refyy - pupil_center(:,2);
rmax = pupil_radius;

dwdxx = reshape(dxy(:,1),size(xx))*sensorpitch_pix2mm/subfocal*rmax*sensorpitch_pix2mm;
dwdyy = reshape(dxy(:,2),size(xx))*sensorpitch_pix2mm/subfocal*rmax*sensorpitch_pix2mm;


xx_norm = xx/rmax;
yy_norm = yy/rmax;

ii_outpupil = xx_norm.^2 + yy_norm.^2>1;
ii_isnan = isnan(dwdxx) | isnan(dwdyy);
j_max = 14;
[dZdxy,~] = zernikeDerivatives(xx_norm(~ii_outpupil&~ii_isnan),yy_norm(~ii_outpupil&~ii_isnan),j_max);
dwdxy = [dwdxx(~ii_outpupil&~ii_isnan);dwdyy(~ii_outpupil&~ii_isnan)];

coeff_deriv_2 = dZdxy(:,2:end)\dwdxy;
coeff_deriv = zeros([j_max+1,1]);
coeff_deriv(2:end) = coeff_deriv_2;

disp(['coeff_deriv(5)',num2str(coeff_deriv(5))]);
pupil_radius_mm = pupil_radius * sensorpitch_pix2mm;
fl_est = -pupil_radius_mm^2/coeff_deriv(5)/4/sqrt(3)
fl_dpt_est = 1/fl_est*1000

fl
fl_dpt
