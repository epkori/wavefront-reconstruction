%% --- 1. Define Parameters ---

N = 3816;             % Grid dimension (pixels)
pixel_size = 1.31e-6;   % Sampling pitch (meters)
R_focus = 1.0;          % Focal length / Radius of curvature (meters)


lambda = 538e-9;      % Wavelength of light (meters) (e.g., 550nm)


%% --- 2. Create Coordinate Grid ---

% Create a 1D coordinate vector (from -N/2 to N/2-1)
% This centers the grid at (0,0)
ax_vec = (-N/2 : N/2-1) * pixel_size;

% Create 2D coordinate grids
[X, Y] = meshgrid(ax_vec, ax_vec);

% Calculate the radial coordinate for each point
R_coords = sqrt(X.^2 + Y.^2);


%% --- 3. Define Amplitude (Pupil) ---

% We assume the circular pupil fills the entire 3816x3816 grid.
% The pupil radius is half the grid's total width.
pupil_radius = (N/2) * pixel_size;

% Amplitude A(x,y) is 1 inside the pupil and 0 outside.
A = double(R_coords <= pupil_radius);


%% --- 4. Calculate Phase ---

% The Optical Path Difference (OPD) for a paraxial spherical wave 
% (which is a pure "defocus" term) is given by the sag formula:
% OPD(r) = r^2 / (2 * R)
OPD = (R_coords.^2) / (2 * R_focus);

% Convert the OPD map (in meters) to a phase map (in radians)
% phi = (2 * pi / lambda) * OPD
phi_radians = (2 * pi / lambda) * OPD;


%% --- 5. Create the Complex Field ---

% The complex field E = A * exp(i * phi)
% We apply the amplitude mask A to set the field to zero outside the pupil.
complex_field = A .* exp(1i * phi_radians);


%% --- 6. Save to .mat File ---

% This saves the complex field and the key parameters used to create it.
filename = 'complex_field.mat';
save(filename, 'complex_field', 'pixel_size', 'lambda', 'R_focus');

fprintf('Complex field (3816x3816) saved to %s\n', filename);

% --- Optional: Visualize the results ---
figure('Name', 'Generated Complex Field');

subplot(1, 2, 1);
imagesc(ax_vec, ax_vec, abs(complex_field));
axis square;
title('Amplitude (Pupil)');
xlabel('Position (meters)');
ylabel('Position (meters)');

subplot(1, 2, 2);
% Mask the phase with the pupil for a clearer view
imagesc(ax_vec, ax_vec, angle(complex_field) .* A);
axis square;
title('Phase (radians)');
xlabel('Position (meters)');
ylabel('Position (meters)');
colormap(gca, 'hsv');
colorbar;