

function SHsavecomplexfield_nointerp(wavefront, lambda, save_location, crop_mm, color, ind_file)
    
    wavefront = wavefront - wavefront(10, 10);
    filename = strcat('wavefront_', num2str(ind_file), '.mat');
    filename_full = fullfile(save_location, filename);
    save(filename_full, 'wavefront');

end