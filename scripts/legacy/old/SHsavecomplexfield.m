

function W_interp = SHsavecomplexfield(wavefront, lambda, save_location, crop_mm, color, ind_file)
    
    dx_mm = 0.3; % Original sampling in mm
    output_sampling_mm = 1.31 / 1e3;
    [rows, cols] = size(wavefront);
    
    total_width_mm = (cols - 1) * dx_mm;
    total_height_mm = (rows - 1) * dx_mm;
    
    x_vec_orig = linspace(0, total_width_mm, cols);
    y_vec_orig = linspace(0, total_height_mm, rows);
    [X, Y] = meshgrid(x_vec_orig, y_vec_orig);
    
    x_vec_new = 0:output_sampling_mm:total_width_mm;
    y_vec_new = 0:output_sampling_mm:total_height_mm;
    [Xq, Yq] = meshgrid(x_vec_new, y_vec_new);
    
    W_interp = interp2(X, Y, wavefront, Xq, Yq, 'cubic');

    centerX_mm = total_width_mm / 2;
    centerY_mm = total_height_mm / 2;
    radius_mm = min(centerX_mm, centerY_mm);
    
    % Mask
    Rmask_mm = sqrt((X - centerX_mm).^2 + (Y - centerY_mm).^2);
    mask = Rmask_mm <= radius_mm;
    mask_interp = interp2(X, Y, double(mask), Xq, Yq, 'nearest') > 0.5;
    W_interp(~mask_interp) = NaN;

    % Convert to complex
    phase = (2 * pi / lambda) * W_interp;
    complex_field = exp(1i * phase);
    complex_field(isnan(phase)) = 0;
    
    [new_rows, new_cols] = size(complex_field);
    
    crop_px = round(crop_mm / output_sampling_mm);
    half_crop = floor(crop_px / 2);
    
    cx = floor(new_cols / 2) + 1;
    cy = floor(new_rows / 2) + 1;
    
    r_start = cy - half_crop + 1;
    r_end = cy + half_crop;
    c_start = cx - half_crop + 1;
    c_end = cx + half_crop;

    r_start = max(r_start, 1);
    c_start = max(c_start, 1);
    r_end = min(r_end, new_rows);
    c_end = min(c_end, new_cols);
    
    complex_field = complex_field(r_start:r_end, c_start:c_end);

    figure;
    subplot(1,2,1);
    imagesc(abs(complex_field));
    axis image;
    title('Amplitude (Cropped)');
    colorbar;
    
    subplot(1,2,2);
    imagesc(angle(complex_field));
    axis image;
    title('Phase (Cropped)');
    colorbar;
    

    filename = strcat('complex_field_', num2str(ind_file), '.mat');
    filename_full = fullfile(save_location, filename);
    save(filename_full, 'complex_field');

end