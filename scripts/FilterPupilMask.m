%% 1. Load Image Interactively
[filename, pathname] = uigetfile({'*.png;*.jpg;*.jpeg;*.tif;*.bmp', 'Image Files'}, 'Select an image');
if isequal(filename, 0), error('No file selected.'); end
img = imread(fullfile(pathname, filename));

% Ensure image is RGB (handles grayscale conversion seamlessly)
if ndims(img) == 2
    img_rgb = repmat(img, [1, 1, 3]);
else
    img_rgb = img(:, :, 1:3); % Ignores alpha channel if present
end

[h, w, ~] = size(img_rgb);

%% 2. User Parameters & Physical Dimension Scaling
sensor_mm = 8.45;               % Physical size of full image in mm
pupil_diameter_mm = 6.0;        % Desired pupil diameter in mm
pupil_center_offset_mm = [0, 0];% Offset from center [x, y] in mm (positive = right/down)

% Convert physical dimensions to pixels
mm_per_px = sensor_mm / max(h, w);
pupil_radius_px = (pupil_diameter_mm / 2) / mm_per_px;

% Define pupil center coordinates
cx_px = round(w/2) + round(pupil_center_offset_mm(1) / mm_per_px);
cy_px = round(h/2) + round(pupil_center_offset_mm(2) / mm_per_px);

%% 3. Create and Apply Circular Mask
[xGrid, yGrid] = meshgrid(1:w, 1:h);
mask = (xGrid - cx_px).^2 + (yGrid - cy_px).^2 <= pupil_radius_px^2;

% Vectorized application: Multiplies mask across all 3 color channels instantly
out = img_rgb .* cast(mask, class(img_rgb));

%% 4. Display Verification Results
figure('Name', 'Pupil Mask Verification', 'NumberTitle', 'off');
subplot(1, 2, 1);
imshow(img_rgb); hold on;
visboundaries(mask, 'Color', 'r', 'LineWidth', 1);
title(sprintf('Pupil Location (Dia: %.1fmm)', pupil_diameter_mm));
hold off;

subplot(1, 2, 2);
imshow(out);
title('Masked Output');

%% 5. Save the Filtered Image
defaultDir = 'C:\Users\civit\Desktop\Aleksi_SH_codes - Copy\wavefront_reconstruction\scripts\data';
if ~exist(defaultDir, 'dir')
    try mkdir(defaultDir); catch, defaultDir = pwd; end
end

[~, name, ext] = fileparts(filename);
saveFull = fullfile(defaultDir, [name '_pupil1' ext]);

try
    imwrite(out, saveFull);
    fprintf('Successfully saved masked image to:\n%s\n', saveFull);
catch ME
    fallbackName = [name '_pupil.png'];
    imwrite(out, fallbackName);
    warning('Primary save failed (%s). Saved fallback to:\n%s', ME.message, fullfile(pwd, fallbackName));
end