clear all;
close all;

addpath('util') 


%% 

SH_sensor = "thorlabs"; % 'thorlabs' (new sensor) 'okotech' (old sensor)

pupilradius_mm_max = 3; % Radius of reconstructed wavefront

IGNORE_TIP_TILT = 0; % Set coefficients 2 and 3 to 0
IGNORE_DEFOCUS = 0; % Set defocus coefficient to 0

zernike_poly_count = 66; % Number of coefficients used/saved % [was 60 i changed to 66 ]
SAVE_WAVEFRONT = 1; % Save into file
SAVE_COEFFS = 1; % Save into file


METHOD = 2;  % 1: linear integration  2: using derivatives (up to first 21 terms)
MODE = "zernike"; % Spot sorting algorithm. Modes are "minimum", "zernike", "searchbox". Use zernike for extended dynamic range

% Files to be processed from the selected folder. Check variable file_to_test_arr
%Nfiles = NaN;
file_start = 1; % Starting index for images found in measurement folder
file_end = 1; % Ending index... Set to Nfiles and uncomment above to run to the last index
file_spacing = 1; % Reconstruct every 'x' image within the measurement folder

DEBUG_COUNTFAKE = false;
DEBUG_PLOTFIGURES_MAINFUNC = true;
DEBUG_WFRECON = true;

BOOL_REFINEDXY_OR_NOT = 0;
BOOL_REFERENCE_MODE = 1; %tagUsingRef
BOOL_PUPILRADIUS_LIMITATION = 1;

% Which information to plot
BOOL_PLOT_MEAS_AND_DET = 1;
BOOL_PLOT_RECONSTRUCTION = 1;
BOOL_PLOT_FOCAL_DISTANCE = 0;
BOOL_PLOT_COEFFICIENTS = 0;
BOOL_PLOT_MAX_SHIFT = 0;
BOOL_PLOT_PUPIL_DIA = 0;
BOOL_PLOT_DEFOCUS = 0;
BOOL_PLOT_FINAL_DET = 0;


% Ask the measurement folder with file explorer. Alternatively just set the
% path to measurement image folder.
measurement_img_folder = uigetdir("../data");

% Stop running code if folder not selected
if ~measurement_img_folder
    return
end

% Path to reference image (You can also use full path to image)
%filelist_ref_str = fullfile('..', 'data', 'reference_map_0718','*.bmp'); % Measured reference map for old sensor (measurement of a collimated beam) 
% filelist_ref_str = fullfile('..', 'data', 'reference_map_1204', '*.bmp');  % Computer-generated reference map for new thorlabs sensor
filelist_ref_str = fullfile('..', 'data', 'reference_map_testthorlabs', '*.bmp');  % Computer-generated reference map for new thorlabs sensor [Custom one I created just for 1536x1536
% Set output directory inside measurement image folder
outputDir = strcat(measurement_img_folder, '\');
wavefront_save_location = strcat(outputDir, 'wavefronts');
coeffs_save_location = strcat(outputDir, 'zernike_coefficients');


% SH sensor spec
if strcmp(SH_sensor, 'thorlabs') % units in mm
    sh_sensorpitch = 5.5e-3; % pixel size of 5.5 mum x 5.5 mum  
    sh_lenspitch = 150e-3;
    sh_lensfocal = 5.2;   
    sh_lenspitch_pix = ceil(sh_lenspitch/sh_sensorpitch);
elseif strcmp(SH_sensor, 'okotech')
    sh_sensorpitch = 5.5e-3;
    sh_lenspitch = 300e-3;
    sh_lensfocal = 14.709;
    sh_lenspitch_pix = ceil(sh_lenspitch/sh_sensorpitch);
else
    disp("Unknown SH_sensor. Defaulted to 'thorlabs'")
    SH_sensor = 'thorlabs';
    sh_sensorpitch = 5.5e-3;  
    sh_lenspitch = 150e-3;
    sh_lensfocal = 5.2;   
    sh_lenspitch_pix = ceil(sh_lenspitch/sh_sensorpitch);
end

% lens arr
i_temp = zeros([1536,1536]); % [changed from [2048, 2048] to [1536, 1536]
lensarr_center_pix = round(size(i_temp)/2);
lensarr_center_pix(1) = lensarr_center_pix(1);lensarr_center_pix(2) = lensarr_center_pix(2);
[lensarr_coord_arr_pix_ori,lensarr_sz] = SHcreategrid(i_temp,lensarr_center_pix,sh_lenspitch_pix);

if ~exist(outputDir,'dir')
   mkdir(outputDir)
end
if (SAVE_WAVEFRONT && ~exist(wavefront_save_location, 'dir'))
   mkdir(wavefront_save_location)
end
if (SAVE_COEFFS && ~exist(coeffs_save_location, 'dir'))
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
    if BOOL_PLOT_MEAS_AND_DET
        fig_shimg = figure;
        set(gcf,"Position",[600,600,600,500]);
    end
    if BOOL_PLOT_RECONSTRUCTION
        fig_surf = figure;
        set(gcf,"Position",[1200,600,1000,500]);
    end
    if BOOL_PLOT_DEFOCUS
        fig_defocus = figure;
        set(gcf,"Position",[100,100,600,400]);
    end
    if BOOL_PLOT_COEFFICIENTS
        fig_coeffs = figure;
        set(gcf,"Position",[100,100,600,400]);
    end
    if BOOL_PLOT_MAX_SHIFT
        fig_maxvec = figure;
        plot(1:100000,sh_lenspitch_pix*ones([1,100000]),'--r'); hold on;
    end
    if BOOL_PLOT_PUPIL_DIA
        fig_radii_stats = figure;
    end
    if BOOL_PLOT_FINAL_DET
        fig_spe = figure;
    end
end

calib_init_eyeshift_mm = 0;
calib_init_refshift_dpt = 0;

%
%% reference 'map'fig

[ref_full_zdxdy,lensarr_coord_arr_pix,lensarr_offset] = SHgetrefmap(filelist_ref_str,lensarr_coord_arr_pix_ori,lensarr_sz,sh_lenspitch_pix, sh_lensfocal);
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
    [~,Nfiles, ~] = loadRawImg_2(measurement_img_folder,[]);

    file_to_test_arr =file_start:file_spacing:file_end;

    defocus_arr = nan([Nfiles,1]);
    confidence_arr = zeros([Nfiles,1]);
    coeffs5_arr = nan([Nfiles,5]);
    coeffs15_arr = nan([Nfiles,15]);
    coeffs_save_arr = nan([Nfiles,zernike_poly_count]);
    

    %% start loop
    for ind_file = file_to_test_arr %1:filelen

        [I, ~, filename] = loadRawImg_2(measurement_img_folder,ind_file);
        disp(["Current filename: ", filename])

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
        gsSigma = 4;
        threshold = [];
        minSpotsMode = 20;
        maxSpotsMode = 2000;
        [pupil_center_pix,pupil_radii_pix,spotsfull_coord_arr_pix] = SHfindpupil_v2t1(i_thd,gsSigma,threshold, minSpotsMode,maxSpotsMode, false);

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
        if pupil_dia_max_mm_est < 2.0 || eta_est < 0.2
            disp('unvalid data / too little valid data');
            focaldepth_diopter = nan;
            eta = eta_est;
            %disp(['focusing dist is ',num2str(focaldepth_diopter,'%.2f'),'D']);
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
        
        % Aligns the measurement grid with the reference grid by setting
        % the central spots of each grid on top of each other. 
        live_grid_centroid = lensarr_center_pix;
        [~, center_live_spot_idx] = min(sum((spot_coord_arr_pix - live_grid_centroid).^2, 2));
        center_live_spot_coord = spot_coord_arr_pix(center_live_spot_idx, :);
        [~, center_ref_spot_idx] = min(sum((lensarr_coord_arr_pix - center_live_spot_coord).^2, 2));
        center_ref_spot_coord = lensarr_coord_arr_pix(center_ref_spot_idx, :);
        dynamic_offset = center_live_spot_coord - center_ref_spot_coord;
        current_lens_grid = lensarr_coord_arr_pix + dynamic_offset;

        lensarr_coord_arr_relative = current_lens_grid - pupil_center_pix;
        ind_effective_rect = all(abs(lensarr_coord_arr_relative) <= pupil_radii_pix, 2);
        
        lensarrinpupil_coord_arr_pix = current_lens_grid(ind_effective_rect,:);
        ref_inpupil_zdxdy = ref_full_zdxdy(ind_effective_rect,:);
        

        [grid_zzdx,grid_zzdy,countfakespots_buff,pupil_center_refine,pupil_radii_refine] = SHdisplacement(spot_coord_arr_pix,lensarrinpupil_coord_arr_pix,ref_inpupil_zdxdy,sh_lenspitch_pix,BOOL_REFERENCE_MODE, MODE, 0, sh_lensfocal);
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


            [wfTest,wfXX,wfYY,zReconstructed,coeffs, dwdyy_inpupil, GradZ, xx_norm, yy_norm] = SHreconwf(dwdxy_norm,pupil_grid,sh_lenspitch,radii_grid, zernike_poly_count, METHOD, IGNORE_TIP_TILT, IGNORE_DEFOCUS);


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
            coeffs_save_arr(ind_file, :) = coeffs(1:zernike_poly_count);

            disp([num2str(ind_file),'of',num2str(Nfiles)]);

        end
        
        if SAVE_COEFFS
            coeffs_savefile_name = strcat("zernike_coefficients");%,num2str(coeff_save_count), "_", color);
            zernike_coefficients = coeffs_save_arr;
            save(strcat(coeffs_save_location, "/", coeffs_savefile_name), 'zernike_coefficients');
        end
        % plot(zoom,focaldepth_diopter,'ob',MarkerSize=2); hold on;
        % plot(zoom,focaldepth2_diopter,'og',MarkerSize=2);
        % grid on;
        % end
%% Save zReconstructed as an image
if SAVE_WAVEFRONT
    fig_temp = figure('Visible', 'off', 'Color', 'black', ...
                      'Units', 'pixels', 'Position', [100, 100, 800, 650]);

    ax_wf = axes('Parent', fig_temp, ...
                 'Color',      'black', ...
                 'XColor',     'white', ...
                 'YColor',     'white', ...
                 'FontSize',   11, ...
                 'FontName',   'Arial', ...
                 'TickDir',    'out', ...
                 'Box',        'off');

    % Wavefront in µm, X/Y axes in mm
    wf_um = zReconstructed * 1e3;
    imagesc(ax_wf, wfXX(1,:), wfYY(:,1), wf_um, ...
            'AlphaData', ~isnan(zReconstructed));
    set(ax_wf, 'YDir', 'normal');
    axis(ax_wf, 'equal', 'tight');

    % --- Colour limits: use percentile-based stretch to match original contrast ---
    valid_vals = wf_um(~isnan(wf_um));
    lo = prctile(valid_vals, 2);   % 2nd percentile
    hi = prctile(valid_vals, 98);  % 98th percentile
    % Expand symmetrically only if the data is roughly centred on zero,
    % otherwise just use the actual data range to preserve the colour spread
    if abs(lo + hi) < 0.5 * (hi - lo)   % data is roughly symmetric around 0
        clim_val = max(abs([lo, hi]));
        clim(ax_wf, [-clim_val, clim_val]);
    else
        clim(ax_wf, [lo, hi]);           % asymmetric: use the real data range
    end
    colormap(ax_wf, 'jet');

    % Axis labels
    xlabel(ax_wf, 'X (mm)', 'Color', 'white', 'FontSize', 12);
    ylabel(ax_wf, 'Y (mm)', 'Color', 'white', 'FontSize', 12);
    title(ax_wf, sprintf('Wavefront  [%s]', filename), ...
          'Color', 'white', 'FontSize', 12, 'Interpreter', 'none');

    % Colorbar
    cb = colorbar(ax_wf);
    cb.Label.String  = 'Wavefront error (\mum)';
    cb.Label.FontSize = 12;
    cb.Color         = 'white';
    ax_wf.XAxis.TickLabelColor = 'white';
    ax_wf.YAxis.TickLabelColor = 'white';

    % Fix axes background colour (MATLAB sometimes resets it after imagesc)
    ax_wf.Color = 'black';

    outputFilename = sprintf('wavefront_%04d.png', ind_file);
    fullOutputPath = fullfile(wavefront_save_location, outputFilename);
    print(fig_temp, fullOutputPath, '-dpng', '-r300');
    close(fig_temp);
end 
% %% Save zReconstructed as an image ORIGINAL
        % 
        % if SAVE_WAVEFRONT
        %     fig_temp = figure('Visible', 'off'); 
        %     backgroundColor = 'black';
        %     set(gca, 'Color', backgroundColor);
        %     hold on; 
        %     imagesc(zReconstructed, 'AlphaData', ~isnan(zReconstructed));
        %     colormap('jet'); 
        %     axis equal; 
        %     axis off;
        %     hold off;
        %     outputFilename = sprintf('wavefront_%04d.png', ind_file);
        %     fullOutputPath = fullfile(wavefront_save_location, outputFilename);
        %     exportgraphics(fig_temp, fullOutputPath, 'Resolution', 300, 'BackgroundColor', backgroundColor);
        %     close(fig_temp); % Close the hidden figure to free up memory
        % end
        %% plot all
        if DEBUG_PLOTFIGURES_MAINFUNC

            % Measurement image and detected spots
            if BOOL_PLOT_MEAS_AND_DET
                figure(fig_shimg);
                subplot(1,2,1)
                imagesc(I);
                axis image;
                colormap gray;
                title('Measurement image', 'FontSize', 24);
                set(gca, XTick=[])
                set(gca, YTick=[])
    
                subplot(1,2,2)
                imagesc(i_thd); 
                axis image; colormap gray; hold on;
                plot(pupil_center_pix(1),pupil_center_pix(2),'xr'); hold on;
                viscircles(pupil_center_pix,pupil_radii_pix,'LineStyle','--','LineWidth',0.1); hold on;
                plot(lensarrinpupil_coord_arr_pix(:,1),lensarrinpupil_coord_arr_pix(:,2),'xg','MarkerSize',3); hold on;
                plot(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),'b',Marker='diamond',LineStyle='none', MarkerFaceColor='blue'); hold on;
                plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'+c','MarkerSize',3); hold on;
                quiver(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),vec(:,1),vec(:,2),'off'); hold on;
                title('Detected spots', 'FontSize', 24);
                hold off;
                set(gca, XTick=[])
                set(gca, YTick=[])
                % set(gcf,"Position",[600,600,600,500]);
            end

            % Reconstruction (surf)
            if BOOL_PLOT_RECONSTRUCTION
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
                surf(wfXX,wfYY,zReconstructed);
                xlabel('X');
                ylabel('Y');
                zlabel('Z');
                title('Reconstructed surface', 'FontSize',24);
                xlim([-2,2]);
                ylim([-2,2]);
                zlim([-5e-3,1e-2]);
                set(gca, 'YDir', 'reverse')
                %set(gca, "ZTick", [])
                % set(gcf,"Position",[1200,600,1000,500]);
    
                drawnow;
                %pause(0.1);
            end

            % Defocus (focal distance)
            if BOOL_PLOT_DEFOCUS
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
                title(['Focal Distance'],'Interpreter','none');
            end


            % Coefficients
            if BOOL_PLOT_COEFFICIENTS
                figure(fig_coeffs);
                yyaxis left;
                % stem(ind_file,focaldepth_diopter,'ob', 'filled',LineStyle='--',MarkerSize=2,LineWidth=0.1);
                plot(ind_file,coeffs(5),'.b',MarkerSize=20,DisplayName='Defocus', color="green"); hold on;
    
                plot(ind_file,coeffs(4),'.g',MarkerSize=20,DisplayName='Astigmatism1', color="red"); hold on;
                plot(ind_file,coeffs(6),'.g',MarkerSize=20,DisplayName='Astigmatism2', color="blue"); hold on;
                plot(ind_file,coeffs(8),'.g',MarkerSize=20,DisplayName='Coma1', color="magenta"); hold on;
                plot(ind_file,coeffs(9),'.g',MarkerSize=20,DisplayName='Coma2', color="cyan"); hold on;
                ylabel('Coeffs');
                ylim([-0.010,0.010]);hold on;
    
                yyaxis right;
                plot(ind_file,eta*100,'ro-','MarkerSize',2);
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
            end

            % Max shift
            if BOOL_PLOT_MAX_SHIFT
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
                title(['Max shift'],'Interpreter','none');
                set(gcf,"Position",[1600,100,600,400]);
            end

            % Pupil diameter
            if BOOL_PLOT_PUPIL_DIA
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
                title(['Pupil dia'],'Interpreter','none');
                % set(gcf,"Position",[100,100,600,400]);
            end

            % Final detected regions
            if BOOL_PLOT_FINAL_DET
                figure(fig_spe)
                imagesc(i_thd); axis image; colormap gray; hold on;
    
                plot(pupil_center_pix(1),pupil_center_pix(2),'xr'); hold on;
                viscircles(pupil_center_pix,pupil_radii_pix,'LineStyle','--','LineWidth',0.1); hold on;
                plot(lensarrinpupil_coord_arr_pix(:,1),lensarrinpupil_coord_arr_pix(:,2),'xg','MarkerSize',3); hold on;
                plot(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),'b',Marker='diamond',LineStyle='none'); hold on;
                plot(spot_coord_arr_pix(:,1),spot_coord_arr_pix(:,2),'+c','MarkerSize',3); hold on;
                quiver(ref_inpupil_zdxdy(:,1)+lensarrinpupil_coord_arr_pix(:,1),ref_inpupil_zdxdy(:,2)+lensarrinpupil_coord_arr_pix(:,2),vec(:,1),vec(:,2),'off'); hold on;
                title(['final detected regions,no ',num2str(ind_file)],'Interpreter','none');
                hold off;
                drawnow;
                % pause(1);
            end

        end

        %% a branch analysis to count fake pairs(points)
        if DEBUG_COUNTFAKE
            countFakePoints;        % /Analysis/..
        end


    end
% end

%% re plot defocus
if BOOL_PLOT_DEFOCUS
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
end



if DEBUG_COUNTFAKE
    save('fakespotsStatc.mat',"fakespots");
end



%% 
%dwdxy_norm_reshaped = reshape(dwdxy_norm, 34, 34, 2);
%dwdxxxx = dwdxy_norm_reshaped(:,:,1);
%dwdyyyy = dwdxy_norm_reshaped(:,:,2);
%dwdxxxx = dwdxxxx/1000;
%dwdyyyy = dwdyyyy/1000;






