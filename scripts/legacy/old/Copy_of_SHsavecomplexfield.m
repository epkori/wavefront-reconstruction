function W_interp = Copy_of_SHsavecomplexfield(wavefront, lambda, save_location, crop_mm, color, ind_file)
    dx_mm = 0.3;  % original sampling in mm/pixel (SH-array lenslet size in this case)
    output_sampling_um = 1.31; 
    % Parameters
    interp_factor = dx_mm * 1e3 / output_sampling_um
    interp_factor = round(dx_mm * 1e3 / output_sampling_um)

    % Sizes
    [rows, cols] = size(wavefront);
    %rows = rows-1
    %cols = cols-1
    dx_interp = dx_mm / interp_factor;
    new_rows = rows * interp_factor;
    new_cols = cols * interp_factor;

    % Interpolate wavefront
    [X, Y] = meshgrid(1:cols, 1:rows);
    [Xq, Yq] = meshgrid(linspace(1, cols, new_cols), linspace(1, rows, new_rows));
    W_interp = interp2(X, Y, wavefront, Xq, Yq, 'cubic');

    % Create circular mask on original
    centerX = (cols+1) / 2
    centerY = (rows+1) / 2
    [Xmask, Ymask] = meshgrid(1:cols, 1:rows);
    Rmask = sqrt((Xmask - centerX).^2 + (Ymask - centerY).^2);
    radius = min(centerX, centerY);
    mask = Rmask <= radius

    % Interpolate mask to match W_interp
    mask_interp = interp2(X, Y, double(mask), Xq, Yq, 'nearest') > 0.5;

    % Apply mask
    W_interp(~mask_interp) = NaN;

    save("Test_Wavefront", "W_interp")

    % Convert to phase and complex field
    phase = (2 * pi / lambda) * W_interp;
    complex_field = exp(1i * phase);
    complex_field(isnan(phase)) = 0;

    % Crop to physical size
    crop_px = round(crop_mm / dx_interp);
    half_crop = floor(crop_px / 2);
    cx = floor(new_cols / 2);
    cy = floor(new_rows / 2);
    

    complex_field = complex_field(cy - half_crop + 1 : cy + half_crop, ...
                                          cx - half_crop + 1 : cx + half_crop);
    
    % Show result
    figure;
    subplot(1,2,1);
    imshow(abs(complex_field), []);
    title('Amplitude');
    subplot(1,2,2);
    imshow(angle(complex_field), []);
    title('Phase');
    % Save
    filename = strcat('complex_field_', num2str(ind_file), '.mat');
    filename_full = fullfile(save_location, filename);
    save(filename_full, 'complex_field');

end