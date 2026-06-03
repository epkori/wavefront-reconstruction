%% --- 1. Define Parameters ---

N = 3816;               % Grid dimension (pixels)
pupil_diameter_m = 5.0e-3;% Assumed physical pupil diameter (5 mm)
pupil_radius_m = pupil_diameter_m / 2; % (2.5 mm)

% --- Zernike Coefficient (ASSUMED MICRONS) ---
% Coefficient for Defocus (Z4 / j=5)
% The unit is assumed to be microns (um) of OPD.
c_defocus_mm = 8.6468e-4;
c_defocus_m = c_defocus_mm * 1e-3; % Convert mm to meters


lambda = 538e-9;      % Wavelength of light (meters) (e.g., 550nm)


%% --- 2. Create Coordinate Grid ---

% Calculate the pixel size based on N and the desired 2.5mm radius
% The radius spans N/2 pixels.
pixel_size_m = pupil_radius_m / (N/2);

% Create a 1D coordinate vector (from -N/2 to N/2-1)
% This centers the grid at (0,0)
ax_vec = (-N/2 : N/2-1) * pixel_size_m;

% Create 2D coordinate grids
[X, Y] = meshgrid(ax_vec, ax_vec);

% Calculate the physical radial coordinate for each point
R_coords = sqrt(X.^2 + Y.^2);

% Create the normalized radial coordinate (rho), 
% where rho = 1 at the pupil edge.
rho = R_coords / pupil_radius_m;


%% --- 3. Define Amplitude (Pupil) ---

% Amplitude A(x,y) is 1 inside the pupil and 0 outside.
% Use rho for this, as it's already normalized.
A = double(rho <= 1.0);


%% --- 4. Calculate Phase ---

% Define the ANSI Zernike polynomial for defocus (Z4)
Z_defocus = sqrt(3) * (2 * rho.^2 - 1);

% Calculate the OPD map by multiplying the polynomial by the coefficient
% We set OPD to 0 outside the pupil using the amplitude mask A
OPD = c_defocus_m * Z_defocus .* A;

% Convert the OPD map (in meters) to a phase map (in radians)
% phi = (2 * pi / lambda) * OPD
phi_radians = (2 * pi / lambda) * OPD;


%% --- 5. Create the Complex Field ---

% The complex field E = A * exp(i * phi)
% The phase (phi_radians) is already masked, but we also mask
% the amplitude explicitly.
complex_field = A .* exp(1i * phi_radians);


%% --- 6. Save to .mat File ---

filename = 'complex_field.mat';
save(filename, 'complex_field');

fprintf('Complex field (3816x3816) saved to %s\n', filename);
fprintf('Based on 5mm pupil diameter, the new pixel size is %.3f um\n', pixel_size_m * 1e6);

% --- Optional: Visualize the results ---
figure('Name', 'Generated Complex Field (Zernike, 5mm Diam)');

subplot(1, 2, 1);
imagesc(ax_vec, ax_vec, abs(complex_field));
axis square;
title('Amplitude (Pupil)');
xlabel('Position (meters)');
ylabel('Position (meters)');

subplot(1, 2, 2);
imagesc(ax_vec, ax_vec, angle(complex_field)); % Phase is already masked
axis square;
title('Phase (radians)');
xlabel('Position (meters)');
ylabel('Position (meters)');
colormap(gca, 'hsv');
colorbar;