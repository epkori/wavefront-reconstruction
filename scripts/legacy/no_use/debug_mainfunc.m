% debug%% % deal with real data
clear;
close all;
%% SH sensor spec
sh_sensorpitch = 5.5e-3;  % unit mm
sh_lenspitch = 300e-3;
sh_lensfocal = 18.6;
sh_gridsize_pix = ceil(sh_lenspitch/sh_sensorpitch); % 55

%% load data
filelist_strcut = dir('..\data\20231215_13_57_27\0000*');
filelen = length(filelist_strcut);
if filelen >100
    filelen = 100;
end

defocus_arr = nan([filelen,1]);
confidence_arr = nan([filelen,1]);
fig_defocus = figure;
figs = figure;

num_file_test_arr = 42;
 ind_file = num_file_test_arr %1:filelen

filepath = [filelist_strcut(ind_file).folder,'\',filelist_strcut(ind_file).name];
disp(filepath);
% filepath = '0000043_141458793.png'; filepath = '0000020_184614943.tiff';
% filepath = '0000009_184614394.tiff';
TAG_SHOW = 0;
I = SHloadimg(filepath,TAG_SHOW);

%% pre_process // thd
THD_VALUE = max(I(:))/4;
debug_plot = 0;
i_thd = SHpreprocessimg(I,THD_VALUE,debug_plot);
%%

figure;
subplot(1,2,1)
imshow(I);
subplot(1,2,2)
imshow(i_thd)

%%
filteredImg = imgaussfilt(i_thd, 2);
figure;
imshow(filteredImg);
% 应用阈值来分离光斑
threshold = graythresh(filteredImg);  % 使用Otsu方法自动计算阈值
i_bw = imbinarize(filteredImg, threshold);  % 转换为二值图

% i_bw = imbinarize(i_thd,'adaptive',Sensitivity=0.4);
figure;
imshow(i_bw);
%%
% 形态学操作清理图像
cleanImg = bwareaopen(i_bw, 50);  % 移除所有小于50像素的对象
figure;
imshow(cleanImg);

%%
% 标记连通组件
[labeledImage, numSpots] = bwlabel(cleanImg);  % 标记连通区域

% 计算每个光斑的质心
properties = regionprops(labeledImage, 'Centroid');
centroids = cat(1, properties.Centroid);

figure;
imshow(i_thd);
hold on;
plot(centroids(:,1),centroids(:,2),'xr');


%% detect center
[center,radii] = SHfindpupil(i_thd);
% wrt pupil center ,create grid
pupil_dia_max = radii*2*sh_sensorpitch;
[~,grid_pupil_coord_arr] = SHcreategrid(i_thd,center,radii,sh_gridsize_pix,pupil_dia_max,sh_sensorpitch);

% determine mass center in every effective grid
[spot_coord_arr,radii] = SHfindspotcenter(i_thd,grid_pupil_coord_arr,sh_gridsize_pix,center);
pupil_dia_max = radii*2*sh_sensorpitch;
vec = spot_coord_arr-grid_pupil_coord_arr;
% hold on;
% plot(spot_coord_arr(:,1),spot_coord_arr(:,2),'+c');
% hold on;
% vec = spot_coord_arr-grid_pupil_coord_arr;
% quiver(grid_pupil_coord_arr(:,1),grid_pupil_coord_arr(:,2),vec(:,1),vec(:,2),'off');
% title('1, first detect centers');

%% iterate 1st
center = round(center+mean(vec,'omitnan'));
[grid_coord_arr,grid_pupil_coord_arr] = SHcreategrid(i_thd,center,radii,sh_gridsize_pix,pupil_dia_max,sh_sensorpitch);
[spot_coord_arr,radii] = SHfindspotcenter(i_thd,grid_pupil_coord_arr,sh_gridsize_pix,center);
pupil_dia_max = radii*2*sh_sensorpitch;
if pupil_dia_max < 2
    disp('unvalid data');
    focaldepth_diopter = nan;
    eta = 0;
    disp(['focusing dist is ',num2str(focaldepth_diopter,'%.2f'),'D']);
    disp(['Confidence is ',num2str(eta*100,'%.2f'),'%']);
    % continue;
end
vec = spot_coord_arr-grid_pupil_coord_arr;

% hold on;
% plot(spot_coord_arr(:,1),spot_coord_arr(:,2),'+c');
% hold on;
% quiver(grid_pupil_coord_arr(:,1),grid_pupil_coord_arr(:,2),vec(:,1),vec(:,2),'off');
% title('2, refine detected results');
%% 
% 每个位置的dwdx,dwdy
dwdxy = vec*sh_sensorpitch/sh_lensfocal;

pupil_center = [round(center(1)),round(center(2))];
pupil_grid = (grid_pupil_coord_arr-pupil_center)/sh_gridsize_pix;

radii_grid = radii/sh_gridsize_pix;

[wfTest,wfXX,wfYY,zReconstructed,coeffs,eta] = SHreconwf(dwdxy,pupil_grid,sh_lenspitch,radii_grid);

focaldepth = -(radii_grid*sh_lenspitch)^2/coeffs(5)/4/sqrt(3);
focaldepth_diopter = 1/focaldepth*1000;
disp(['Pupil diameter is ',num2str(pupil_dia_max,'%.2f'),'mm']);
disp(['focusing dist is ',num2str(focaldepth_diopter,'%.2f'),'D']);
disp(['Confidence is ',num2str(eta*100,'%.2f'),'%']);

%% plot all
figure(figs);
subplot(1,4,1)
imagesc(I);
axis image;
colormap gray;
title('Original Image');

subplot(1,4,2)
imagesc(i_thd); axis image; colormap gray; hold on;
plot(center(1),center(2),'xr'); hold on;
viscircles(center,radii,'LineStyle','--','LineWidth',0.1); hold on;
plot(grid_pupil_coord_arr(:,1),grid_pupil_coord_arr(:,2),'xg'); hold on;
plot(spot_coord_arr(:,1),spot_coord_arr(:,2),'+c'); hold on;
quiver(grid_pupil_coord_arr(:,1),grid_pupil_coord_arr(:,2),vec(:,1),vec(:,2),'off'); hold on;
title('final detected regions');
hold off;

subplot(1,4,3)
imagesc(wfTest);axis image; colormap gray; colorbar;
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Original surface');

subplot(1,4,4)
imagesc(zReconstructed);axis image; colormap gray; colorbar;
xlabel('X');
ylabel('Y');
zlabel('Z');
title('Reconstructed surface');

set(gcf,"Position",[600,600,1200,500]);

drawnow;
pause(0.1);

figure(fig_defocus);
yyaxis left;
plot(ind_file,focaldepth_diopter,'bx-', 'LineWidth', 2);
ylabel('defocus (dpt)');  
ylim([-3,3]);hold on;

yyaxis right;
plot(ind_file,eta*100,'rx--','LineWidth', 2);
ylabel('confidence ratio %');
hold on;
set(gcf,"Position",[400,100,400,400]);
ylim([0,100]);
if length(num_file_test_arr)==1
    xlim([min(num_file_test_arr)-1,max(num_file_test_arr)]+1);
else
    xlim([min(num_file_test_arr),max(num_file_test_arr)]);
end

defocus_arr(ind_file) = focaldepth_diopter;
confidence_arr(ind_file) = eta*100;
disp([num2str(ind_file),'of',num2str(filelen)]);


