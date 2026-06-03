

% Plot Zernike polynomial Z5 (defocus) with a given coefficient
coeff_1 = 0.0000066;
coeff_2 = -0.000488;
coeff_3 = -0.000256;
%coeff_2 = 0;
%coeff_3 = 1;

% Create a polar grid
N = 400;
r = linspace(0, 1, N);
theta = linspace(0, 2*pi, N);
[R, T] = meshgrid(r, theta);

% Convert to Cartesian coordinates
X = R .* cos(T);
Y = R .* sin(T);

% Define Zernike Z5 (defocus): Z5 = 2*r^2 - 1
Z5 = 2 * R.^2 - 1;
Z11 = 6 * R.^4 - 6 * R.^2 + 1;
Z22 = 20 * R.^6 - 30 * R.^4 + 12 * R.^2 - 1;


% Apply the coefficient
Z = coeff_1 * Z5 + coeff_2 * Z11 + coeff_3 * Z22;


% Mask outside the unit circle
mask = R <= 0.004;
Z(~mask) = NaN;

% Plot
figure;
surf(X, Y, Z, 'EdgeColor', 'none');
colormap jet;
colorbar;
axis equal;
xlabel('X'); ylabel('Y'); zlabel('Wavefront');

title(['Zernike Z5 (Defocus) with Coefficient = ']);
view(3);



