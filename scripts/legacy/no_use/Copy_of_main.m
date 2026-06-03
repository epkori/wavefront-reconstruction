%% % deal with real data
clear;
close all;

addpath('util') 

%% SH sensor spec
sh_sensorpitch = 5.5e-3;  % unit mm
sh_lenspitch = 300e-3;
sh_lensfocal = 14.709;   %18.6;
sh_lenspitch_pix = ceil(sh_lenspitch/sh_sensorpitch);    % 55

% lens arr
i_temp = zeros([2048,2048]);
lensarr_center_pix = round(size(i_temp)/2);
lensarr_center_pix(1) = lensarr_center_pix(1);lensarr_center_pix(2) = lensarr_center_pix(2);
[lensarr_coord_arr_pix_ori,lensarr_sz] = SHcreategrid(i_temp,lensarr_center_pix,sh_lenspitch_pix);

DEBUG_COUNTFAKE = false;
DEBUG_PLOTFIGURES_MAINFUNC = true;
DEBUG_WFRECON = true;

BOOL_REFINEDXY_OR_NOT = 0;
BOOL_REFERENCE_MODE = 1; %tagUsingRef
BOOL_PUPILRADIUS_LIMITATION = 1;
    pupilradius_mm_max = 3;

METHOD = 2;  % 1: linear integration  2: using derivatives (up to first 21 terms)
IGNORE_TIP_TILT = 1; % Set coefficients 2 and 3 to 0.
IGNORE_DEFOCUS = 0;
SAVE_COMPLEX_FIELD = 0;
SAVE_COEFFS = 0;
SAVE_WAVEFRONT = 0;


colors = {'red', 'green', 'blue'};
lambdas = {610e-6, 536e-6, 462e-6};

for i = 1:length(colors)
    close all;
    color = colors{i}
    lambda = lambdas{i}
    
    
    
    MODE = "zernike"; % Spot sorting algorithm. Modes can be found in SHdisplacement.m.
    measurement_img_folder = strcat("lab/", color, "_eyebox_64px_8x8");
    coeffs_savefile_name = strcat("coeffs_15_", color);
    calib_init_eyeshift_mm = 0;
    calib_init_refshift_dpt = 0;
    
    
    outputDir = strcat('C:/Users/ckalni/Desktop/WFS_Software/wavefront_Measurement/out/0819_full_complex_centerpupil_looptest/', color, '/');
    
    complex_field_save_location = strcat(outputDir, 'complex_fields');
    wavefront_save_location = strcat(outputDir, 'wavefronts');
    coeffs_save_location = outputDir;
    
    if ~exist(outputDir,'dir')
       mkdir(outputDir)
    end
    if ~exist(complex_field_save_location, 'dir')
       mkdir(complex_field_save_location)
    end
    if ~exist(wavefront_save_location, 'dir')
       mkdir(wavefront_save_location)
    end
    if ~exist(coeffs_save_location, 'dir')
       mkdir(coeffs_save_location)
    end
    
    if DEBUG_COUNTFAKE
        addpath('./Analysis/');
        fig_countfake = figure;
        %fakespots = struct('dir',{},'filename',{},'value',{});
        % save('fakespotsStatc.mat',"fakespots");
        ff = load("fakespotsStatc.mat");
        fakespots = ff.fakespots;
        countfake = length(fakespots);
    end
    
    if DEBUG_PLOTFIGURES_MAINFUNC
        fig_shimg = figure;
        set(gcf,"Position",[600,600,600,500]);
        fig_surf = figure;
        set(gcf,"Position",[1200,600,1000,500]);
        fig_defocus = figure;
        set(gcf,"Position",[100,100,600,400]);
        fig_coeffs = figure;
        set(gcf,"Position",[100,100,600,400]);
        fig_maxvec = figure;
        plot(1:100000,sh_lenspitch_pix*ones([1,100000]),'--r'); hold on;
        fig_radii_stats = figure;
        fig_spe = figure;
    end
    %
    %% reference 'map'fig
    HSfiledir = 'C:/Users/ckalni/Desktop/WFS_Software/' + measurement_img_folder;
    
    filelist_ref_str = 'C:/Users/ckalni/Desktop/WFS_Software/wavefront_Measurement/data/reference_map_0718/*.bmp';
    
    [ref_full_zdxdy,lensarr_coord_arr_pix,lensarr_offset] = SHgetrefmap(filelist_ref_str,lensarr_coord_arr_pix_ori,lensarr_sz,sh_lenspitch_pix);
    %save('refData2.mat','ref_full_zdxdy2','lensarr_coord_arr_pix2');
    
    
    %datatemp = load('ref_full_zdxdy.mat');  % ver.1. default sets of lens array centers.
    %datatemp = load('refData.mat');             % ver.2 refined lens array centers / ver.1 no longer used
    %ref_full_zdxdy = datatemp.ref_full_zdxdy;
    %lensarr_coord_arr_pix = datatemp.lensarr_coord_arr_pix;
    
    
    if ~BOOL_REFERENCE_MODE
        ref_full_zdxdy = 0*ref_full_zdxdy;
    end
    
    % %set NAN in ref. images as ZERO
    % ref_full_zdxdy(isnan(ref_full_zdxdy)) = 0;
    
    % %plot
    % figure;
    % imagesc(i_temp);colormap gray;axis equal; hold on;
    % plot(ref_full_zdxdy(:,1)+lensarr_coord_arr_pix(:,1), ...
    %     ref_full_zdxdy(:,2)+lensarr_coord_arr_pix(:,2), ...
    %     Marker="diamond",LineStyle="none",Color='b'); hold on;
    
    clear datatemp
    
    %% load data in loops
    
    % foldlist = dir('..\data\focustunable_2img\*');
    % for ind_fold = 3:length(foldlist)
    %     filepath_rela = [foldlist(ind_fold).folder,'\',foldlist(ind_fold).name,'\*.tiff'];
        %%
    
        filepath_rela = '..\data\' + measurement_img_folder + '\*.png';  % subj 02 real objects, 3.5D roughly from no.400 image
        % filepath_rela = '..\data\20231211_18_24_28\*.tiff';
        % filepath_rela = '..\data\focustunable_2img\20231211_19_19_51\*.tiff';
        % filepath_rela = 'E:\wavefront_data_Yuta\data_2_20240428\subj02\20231211_19_14_23\*.png';
        % filepath_rela = 'E:\wavefront_data_Yuta\data_2_20240428\focustunable(copy)\20231211_19_19_51\*.tiff';
    
        HSdirname = measurement_img_folder; % Reference spot pattern for the collimating test eye (6 uW power, full grid)
        [~,Nfiles] = loadRawImg(HSdirname,[]);
    
        file_to_test_arr =1:1:Nfiles; %1:10:filelen;%300:10:filelen; %1220; %560; %300:10:filelen;      % file loop to be measured // it's also used to limit the figure axes
    
        defocus_arr = nan([Nfiles,1]);
        confidence_arr = zeros([Nfiles,1]);
        coeffs5_arr = nan([Nfiles,5]);
        coeffs15_arr = nan([Nfiles,15]);
    
        %% start loop
        for ind_file = file_to_test_arr %1:filelen
    
            I = loadRawImg(HSdirname,ind_file);
            
            %% pre_process // thd
    
            %Convert to black-and-white if needed
            if (size(I, 3) == 3)
                I = rgb2gray(I);
            end
            THD_VALUE = max(I(:))/20;
            debug_plot = 0;
            i_thd = SHpreprocessimg(I,THD_VALUE,debug_plot);
            %% find spots and pupil area
            % [center,radii] = SHfindpupil(i_thd);  % use a new one
            gsSigma = 6;
            threshold = [];
            minSpotsMode = 20;
            maxSpotsMode = 2000;
            [pupil_center_pix,pupil_radii_pix,spotsfull_coord_arr_pix] = SHfindpupil_v2(i_thd,gsSigma,threshold, minSpotsMode,maxSpotsMode);
    
            %% initial assess if the image is valid (pupil radius and amount of valid spots)
            
            if BOOL_PUPILRADIUS_LIMITATION && pupil_radii_pix>pupilradius_mm_max/sh_sensorpitch
                disp(['WARNING: initial pupil dia is too large:',num2str(pupil_radii_pix*sh_sensorpitch*2,'%.2f'),' mm']);
                pupil_radii_pix = pupilradius_mm_max/sh_sensorpitch;
            end
            pupil_dia_max_mm_est = pupil_radii_pix*2*sh_sensorpitch;
    
            ind_pupil_est = ...
                (spotsfull_coord_arr_pix(:,1)-pupil_center_pix(1)).^2 + ...
                (spotsfull_coord_arr_pix(:,2)-pupil_center_pix(2)).^2 < pupil_radii_pix^2;
            spot_coord_arr_pix = spotsfull_coord_arr_pix(ind_pupil_est,:);
    
            
            eta_est = size(spotsfull_coord_arr_pix,1)/(2*pupil_radii_pix/sh_lenspitch_pix)^2;
            if pupil_dia_max_mm_est < 2 || eta_est < 0.2
                disp('unvalid data / too little valid data');
                focaldepth_diopter = nan;
                eta = eta_est;
                disp(['focusing dist is ',num2str(focaldepth_diopter,'%.2f'),'D']);
                disp(['Confidence is ',num2str(eta*100,'%.2f'),'%']);
    
                if DEBUG_PLOTFIGURES_MAINFUNC
                    figure(fig_shimg);
                    subplot(1,2,1)
                    imagesc(I);
                    axis image;
                    colormap gray;
                    title('Original Image');
                end
    
                continue;
            end
    
            %% find / create lens arr regions with 'grid_center'
            
    
            %live_grid_centroid = mean(spot_coord_arr_pix, 1);
            live_grid_centroid = lensarr_center_pix;
            % Find the index of the spot closest to the live grid's centroid.
            [~, center_live_spot_idx] = min(sum((spot_coord_arr_pix - live_grid_centroid).^2, 2));
            % Get the coordinates of this central live spot.
            center_live_spot_coord = spot_coord_arr_pix(center_live_spot_idx, :);
            % Find the reference spot that is closest to our central live spot.
            [~, center_ref_spot_idx] = min(sum((lensarr_coord_arr_pix - center_live_spot_coord).^2, 2));
            % Get the coordinates of this central reference spot.
            center_ref_spot_coord = lensarr_coord_arr_pix(center_ref_spot_idx, :);
            % Calculate the precise offset based on these two corresponding central spots.
            dynamic_offset = center_live_spot_coord - center_ref_spot_coord;
            % Adjust lens grid location
            current_lens_grid = lensarr_coord_arr_pix + dynamic_offset;
    
            lensarr_coord_arr_relative = current_lens_grid - pupil_center_pix;
            ind_effective_rect = all(abs(lensarr_coord_arr_relative) <= pupil_radii_pix, 2);
            
            lensarrinpupil_coord_arr_pix = current_lens_grid(ind_effective_rect,:);
            ref_inpupil_zdxdy = ref_full_zdxdy(ind_effective_rect,:);
            
    
            [grid_zzdx,grid_zzdy,countfakespots_buff,pupil_center_refine,pupil_radii_refine] = SHdisplacement(spot_coord_arr_pix,lensarrinpupil_coord_arr_pix,ref_inpupil_zdxdy,sh_lenspitch_pix,BOOL_REFERENCE_MODE, MODE);
            %%refine pupil center and radius
            pupil_center_pix = pupil_center_refine;
            pupil_radii_pix = pupil_radii_refine;
            pupil_dia_max_mm = pupil_radii_pix*2*sh_sensorpitch;
    
    
            %% refine the displacement results
            %pupil_center_pix = [round(pupil_center_pix(1)),round(pupil_center_pix(2))]; % not sure if still needed, but just put here
    
            pupil_grid = (lensarrinpupil_coord_arr_pix-pupil_center_pix)/sh_lenspitch_pix;
            % figure;
            %         for ind_radi = 1:21
            %             zoom = 0.9+ind_radi*0.01;
            radii_grid = pupil_radii_pix/sh_lenspitch_pix;   %  radius unified to the unit of 'grid'
    
            [grid_zzdx_refine,grid_zzdy_refine,eta] = SHshiftfilter(grid_zzdx,grid_zzdy,pupil_grid,sh_lenspitch,radii_grid);
    
            if BOOL_REFINEDXY_OR_NOT
                vec = [grid_zzdx_refine(:),grid_zzdy_refine(:)];
            else
                vec = [grid_zzdx(:),grid_zzdy(:)];
            end
    
            vec_max = max(sqrt(vec(:,1).^2 + vec(:,2).^2));
            %% wavefront reconstruction
            % gradients of every grid  in the unit of rad
    
            if DEBUG_WFRECON
    
                dwdxy_norm = vec*sh_sensorpitch/sh_lensfocal*radii_grid*sh_lenspitch;
                % dwdxy(:,2) = - dwdxy(:,2);
    
    
                [wfTest,wfXX,wfYY,zReconstructed,coeffs, dwdyy_inpupil, GradZ, xx_norm, yy_norm] = SHreconwf(dwdxy_norm,pupil_grid,sh_lenspitch,radii_grid,METHOD, IGNORE_TIP_TILT, IGNORE_DEFOCUS);
    
    
                focaldepth = -(radii_grid*sh_lenspitch)^2/coeffs(5)/4/sqrt(3);
                focaldepth = focaldepth + calib_init_eyeshift_mm;
                focaldepth_diopter = 1/focaldepth*1000 + calib_init_refshift_dpt;
    
                focaldepth2 = -(radii_grid*sh_lenspitch)^2/(coeffs(5)*4*sqrt(3)-coeffs(13)*12*sqrt(5)+coeffs(25)*24*sqrt(7));
                focaldepth2 = focaldepth2 + calib_init_eyeshift_mm;
                focaldepth2_diopter = 1/focaldepth2*1000 + calib_init_eyeshift_mm;
    
                disp(['Pupil diameter is ',num2str(pupil_dia_max_mm,'%.2f'),'mm']);
                disp(['focusing dist is ', ...
                    num2str(focaldepth_diopter,'%.2f'),'D(rms), or ',num2str(focaldepth2_diopter,'%.2f'),'D(Seidel)', ...
                    'or ',num2str(focaldepth,'%.4f'),' mm']);
                disp(['Confidence is ',num2str(eta*100,'%.2f'),'%']);
    
                % calculate some results
                defocus_arr(ind_file) = focaldepth_diopter;
                confidence_arr(ind_file) = eta*100;
                coeffs5_arr(ind_file,:) = coeffs(1:5);
                coeffs15_arr(ind_file, :) = coeffs(1:15);
    
                disp([num2str(ind_file),'of',num2str(Nfiles)]);
    
            end
            
            if SAVE_COEFFS
                save(coeffs_save_location+coeffs_savefile_name, 'coeffs15_arr');
            end
            % plot(zoom,focaldepth_diopter,'ob',MarkerSize=2); hold on;
            % plot(zoom,focaldepth2_diopter,'og',MarkerSize=2);
            % grid on;
            % end
            %% Save zReconstructed as an image 
            
            if SAVE_WAVEFRONT
                fig_temp = figure('Visible', 'off'); 
                backgroundColor = 'black';
                set(gca, 'Color', backgroundColor);
                hold on; 
                imagesc(zReconstructed, 'AlphaData', ~isnan(zReconstructed));
                colormap('jet');  % Colormap for the valid data (e.g., 'parula', 'hot')
                axis equal;       % Keep the data's natural aspect ratio
                axis off;         % Remove axis borders and labels
                hold off;
                outputFilename = sprintf('wavefront_%04d.png', ind_file);
                fullOutputPath = fullfile(wavefront_save_location, outputFilename);
                exportgraphics(fig_temp, fullOutputPath, 'Resolution', 300, 'BackgroundColor', backgroundColor);
                close(fig_temp); % Close the hidden figure to free up memory
            end
            %% plot all
            if DEBUG_PLOTFIGURES_MAINFUNC
    
                figure(fig_shimg);
                subplot(1,2,1)
                imagesc(I);
                axis image;
                colormap gray;
                title('Original Image');
    
                subplot(1,2,2)
                imagesc(i_thd); axis image; colormap gray; hold on;
                plot(pupil_center_pix(1),pupil_center_pix(2),'xr'); hold on;
                viscircles(pupil_center_pix,pupil_radii_pix,'LineStyle','--','LineWidth',0.1); hold on;
                plot(lensarrinpupil_coord_arr_pix(:,1),lensarrinpupil_coord_arr_pix(:,2),'xg','MarkerSize',3); hold on;
                plot(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),'b',Marker='diamond',LineStyle='none'); hold on;
                plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'+c','MarkerSize',3); hold on;
                quiver(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),vec(:,1),vec(:,2),'off'); hold on;
                title('final detected regions');
                hold off;
                % set(gcf,"Position",[600,600,600,500]);
    
                figure(fig_surf)
                subplot(1,2,1)
                surf(wfXX,wfYY,wfTest);colorbar;
                xlabel('X');
                ylabel('Y');
                zlabel('Z');
                title('Original surface');
                xlim([-3,3]);
                ylim([-3,3]);
                zlim([-5e-3,1e-2]);
    
                subplot(1,2,2)
                surf(wfXX,wfYY,zReconstructed);colorbar;
                xlabel('X');
                ylabel('Y');
                zlabel('Z');
                title('Reconstructed surface');
                xlim([-3,3]);
                ylim([-3,3]);
                zlim([-5e-3,1e-2]);
                % set(gcf,"Position",[1200,600,1000,500]);
    
                drawnow;
                %pause(0.1);
    
                figure(fig_defocus);
                yyaxis left;
                % stem(ind_file,focaldepth_diopter,'ob', 'filled',LineStyle='--',MarkerSize=2,LineWidth=0.1);
                plot(ind_file,focaldepth_diopter,'ob',MarkerSize=2,DisplayName='rms dist'); hold on;
                plot(ind_file,focaldepth2_diopter,'og',MarkerSize=2,DisplayName='Seidel dist');
                ylabel('defocus (dpt)');
                ylim([-2,5]);hold on;
    
                yyaxis right;
                plot(ind_file,eta*100,'ro','MarkerSize',2);
                ylabel('confidence ratio %');
                hold on;
                set(gcf,"Position",[600,100,1000,400]);
                ylim([0,100]);
                if length(file_to_test_arr)==1
                    xlim([min(file_to_test_arr)-1,max(file_to_test_arr)]+1);
                else
                    xlim([min(file_to_test_arr),max(file_to_test_arr)]);
                end
                grid on;
                title(['Focal Distance,',filepath_rela],'Interpreter','none');
    
    
    
                figure(fig_coeffs);
                yyaxis left;
                % stem(ind_file,focaldepth_diopter,'ob', 'filled',LineStyle='--',MarkerSize=2,LineWidth=0.1);
                plot(ind_file,coeffs(5),'ob',MarkerSize=2,DisplayName='Defocus', color="green"); hold on;
    
                plot(ind_file,coeffs(4),'og',MarkerSize=1,DisplayName='Astigmatism1', color="red"); hold on;
                plot(ind_file,coeffs(6),'og',MarkerSize=1,DisplayName='Astigmatism2', color="blue"); hold on;
                plot(ind_file,coeffs(8),'og',MarkerSize=1,DisplayName='Coma1', color="magenta"); hold on;
                plot(ind_file,coeffs(9),'og',MarkerSize=1,DisplayName='Coma2', color="cyan"); hold on;
                ylabel('Coeffs');
                ylim([-0.03,0.03]);hold on;
    
                yyaxis right;
                plot(ind_file,eta*100,'ro','MarkerSize',2);
                ylabel('confidence ratio %');
                hold on;
                set(gcf,"Position",[600,100,1000,400]);
                ylim([0,100]);
                if length(file_to_test_arr)==1
                    xlim([min(file_to_test_arr)-1,max(file_to_test_arr)]+1);
                else
                    xlim([min(file_to_test_arr),max(file_to_test_arr)]);
                end
                grid on;
                title('Coefficients','Interpreter','none');
    
    
    
    
    
    
                figure(fig_maxvec)
                plot(ind_file,vec_max,'xb'); hold on;
                ylabel('MaxShift (pixel)');
                xlabel('image No.');
                grid on;
                if length(file_to_test_arr)==1
                    xlim([min(file_to_test_arr)-1,max(file_to_test_arr)]+1);
                else
                    xlim([min(file_to_test_arr),max(file_to_test_arr)]);
                end
                ylim([0,sh_lenspitch_pix*1.5]);
                title(['Max shift',filepath_rela],'Interpreter','none');
                set(gcf,"Position",[1600,100,600,400]);
    
                figure(fig_radii_stats)
                plot(ind_file,pupil_dia_max_mm,'xb'); hold on;
                ylabel('pupil dia (mm)');
                xlabel('image No.');
                grid on;
                if length(file_to_test_arr)==1
                    xlim([min(file_to_test_arr)-1,max(file_to_test_arr)]+1);
                else
                    xlim([min(file_to_test_arr),max(file_to_test_arr)]);
                end
                ylim([0,8]);
                title(['Pupil dia',filepath_rela],'Interpreter','none');
                % set(gcf,"Position",[100,100,600,400]);
    
                figure(fig_spe)
                imagesc(i_thd); axis image; colormap gray; hold on;
                plot(pupil_center_pix(1),pupil_center_pix(2),'xr'); hold on;
                viscircles(pupil_center_pix,pupil_radii_pix,'LineStyle','--','LineWidth',0.1); hold on;
                plot(lensarrinpupil_coord_arr_pix(:,1),lensarrinpupil_coord_arr_pix(:,2),'xg','MarkerSize',3); hold on;
                % Tämä ei ole aligned (alla oleva)
                plot(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),'b',Marker='diamond',LineStyle='none'); hold on;
                plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'+c','MarkerSize',3); hold on;
                quiver(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),vec(:,1),vec(:,2),'off'); hold on;
                title(['final detected regions,no ',num2str(ind_file)],'Interpreter','none');
                hold off;
                drawnow;
                % pause(1);
    
            end
    
            %% a branch analysis to count fake pairs(points)
            if DEBUG_COUNTFAKE
                countFakePoints;        % /Analysis/..
            end
    
    
            %% Save wavefront as a complex field
            if SAVE_COMPLEX_FIELD
                WF_to_complex_field(zReconstructed, lambda, complex_field_save_location, 5, color, ind_file)
            
            
            end
        end
    % end
    
    %% re plot defocus
    figure;
    for i = 1:length(defocus_arr)
        if ~isnan(defocus_arr(i))
            plot(i,defocus_arr(i),'x');hold on;
            axis([0,1000,-3,3])
        end
    end
    plot(defocus_arr,'x-');
    grid on;
    title('focal distances (dpt)');
    
    figure;
    plot(coeffs5_arr(:,1),'.r');hold on;
    plot(coeffs5_arr(:,2),'.g');hold on;
    plot(coeffs5_arr(:,3),'.b');hold on;
    plot(coeffs5_arr(:,4),'.c');hold on;
    plot(coeffs5_arr(:,5),'.m');hold on;
    legend('z0','z1','z2','z3','z4');
    grid on;
    title('zernike first 5 coefficients');
    hold off;
    
    
    
    if DEBUG_COUNTFAKE
        save('fakespotsStatc.mat',"fakespots");
    end
    
    %% 
    format long
    peak_to_valley = max(max(zReconstructed)) - min(min(zReconstructed))
    %% 
    
    
    W_interp = interp2(zReconstructed, 3,'cubic');
    % Convert height to phase (in radians)
    phase = 2 * pi * W_interp / lambda;
    
    wrapped_phase = angle(exp(1i * phase));
    
    %figure;
    %imagesc(wrapped_phase);
    %colormap('gray');
    %title('Wrapped Phase Map');
    
    
    
    %% 
    %dwdxy_norm_reshaped = reshape(dwdxy_norm, 34, 34, 2);
    %dwdxxxx = dwdxy_norm_reshaped(:,:,1);
    %dwdyyyy = dwdxy_norm_reshaped(:,:,2);
    %dwdxxxx = dwdxxxx/1000;
    %dwdyyyy = dwdyyyy/1000;


end



