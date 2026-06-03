%% Try Zernike fit from SH sensor data

%% init
mla_focal_length = 19;  % unit: mm
mla_lenslet_pitch = 0.3; % unit: mm
mla_N = 30;
% randomly create point grid
rng(120);
dxx = rand(mla_N, mla_N) * 0.1; 
rng(40);
dyy = rand(mla_N, mla_N) * 0.1; 

x_ = mla_lenslet_pitch * (-1*mla_N/2 : mla_N/2-1);
y_ = x_;
[xx_center,yy_center] = meshgrid(x_,y_);

xx_shift = xx_center + dxx;
yy_shift = yy_center + dyy;

figure;
plot(xx_center(:),yy_center(:),'.'); hold on;
plot(xx_shift(:),yy_shift(:),'x');
axis equal;
grid on;
xlabel('sensor X (mm)');
ylabel('sensor Y (mm)');
title('spot locations on sensor');

%%
% calculate gradient;
grad_xx = dxx / mla_focal_length;
grad_yy = dyy / mla_focal_length;

wavefront = cumsum(grad_xx, 2) * mla_lenslet_pitch + cumsum(grad_yy, 1) * mla_lenslet_pitch;
% wavefront = cumsum(grad_xx, 2)  + cumsum(grad_yy, 1) ;
figure;
surf(xx_center,yy_center,wavefront);

%%
% Zernike多项式的最大阶数
maxOrder = 7; 
xMesh = xx_center+mla_lenslet_pitch*0.5;
yMesh = yy_center+mla_lenslet_pitch*0.5;
r = sqrt(max(abs(xMesh(:)))^2+max(abs(yMesh(:)))^2);
xmesh_norm = xMesh/r;
ymesh_norm = yMesh/r;

% [n, m, coeffs] = fitZernike(xMesh, yMesh, wavefront, maxOrder);
[n, m, coeffs] = fitZernike(xmesh_norm, ymesh_norm, wavefront, maxOrder);
zReconstructed = reconstructZernike(xmesh_norm, ymesh_norm, n, m, coeffs);

% own functions
j_max = 36;
coeffs2 = fitZernike_v2(xmesh_norm, ymesh_norm, wavefront, j_max);
zReconstructed2 = reconstructZernike2(xmesh_norm, ymesh_norm,j_max, coeffs2);




%% check what are the features of the first 4 zernike polynomials

coeffs3 = zeros(size(coeffs2));

coeffs3(10) =  1;
zReconstructed3 = reconstructZernike2(xmesh_norm, ymesh_norm,j_max, coeffs3);

% figure;
surf(xMesh,yMesh,zReconstructed3);


%%
coeffs4 = fitGradZernike_v2(xmesh_norm, ymesh_norm, grad_xx,grad_yy, j_max);
zReconstructed4 = reconstructZernike2(xmesh_norm, ymesh_norm,j_max, coeffs4);


%% 显示面型
figure;
subplot(1,4,1);
surf(xMesh, yMesh, wavefront);
title('原始面型');
xlabel('X');
ylabel('Y');
zlabel('Z');

subplot(1,4,2);
surf(xMesh, yMesh, zReconstructed);
title('通过Zernike多项式重建的面型');
xlabel('X');
ylabel('Y');
zlabel('Z');

subplot(1,4,3);
surf(xMesh, yMesh, zReconstructed2);
title('通过Zernike多项式重建的面型');
xlabel('X');
ylabel('Y');
zlabel('Z');

subplot(1,4,4);
surf(xMesh, yMesh, zReconstructed4);
title('通过Zernike多项式重建的面型');
xlabel('X');
ylabel('Y');
zlabel('Z');

figure;
err = zReconstructed-zReconstructed2;
imagesc(err);
axis equal;
colorbar;

%%
for jj = 0:30
    nn = ceil((-3+sqrt(9+8*jj))/2);
    mm = 2*jj - nn*(nn+2);
    [jj,nn,mm]
end



%%

% for j = 9
% 
%     n = ceil((-3+sqrt(9+8*j))/2);
%    if n<0
%        n = 0;
%    end
%    m = 2*j-n*(n+2);
% 
% j
% n
% m
% end
%%
function [n, m, coeffs] = fitZernike(x, y, z, maxOrder)
    % 计算Zernike多项式系数
    % 这里只是一个示意性的实现，实际上需要根据Zernike多项式进行适配
    Z = zernikeBasis(maxOrder, x, y);
    coeffs = Z\z(:); % 最小二乘拟合
    [n, m] = zernikeOrder(maxOrder);
end

function Z = zernikeBasis(maxOrder, x, y)
    % 生成Zernike多项式的基
    rho = sqrt(x.^2 + y.^2);
    theta = atan2(y, x);
    Z = [];
    index = 1;
    for n = 0:maxOrder
        for m = -n:2:n
            Z(:, index) = zernikePolynomial(n, m, rho, theta);
            index = index + 1;
        end
    end
end

function [n, m] = zernikeOrder(maxOrder)
    % 生成Zernike多项式的n和m序列
    n = [];
    m = [];
    for ni = 0:maxOrder
        for mi = -ni:2:ni
            n(end+1) = ni;
            m(end+1) = mi;
        end
    end
end

function Z = zernikePolynomial(n, m, rho, theta)
    % 计算单个Zernike多项式
    if m >= 0
        Z = zernikeRadial(n, m, rho) .* cos(m * theta);
    else
        Z = zernikeRadial(n, -m, rho) .* sin(-m * theta);
    end
    Z = Z(:);
end

function R = zernikeRadial(n, m, rho)
    % 计算Zernike多项式的径向部分
    R = zeros(size(rho));
    for s = 0:(n-m)/2
        R = R + ((-1)^s * factorial(n-s)) / (factorial(s) * factorial((n+m)/2 - s) * factorial((n-m)/2 - s)) * rho.^(n-2*s);
    end
end

function zReconstructed = reconstructZernike(x, y, n, m, coeffs)
    % 使用Zernike多项式重建面型
    rho = sqrt(x.^2 + y.^2);
    theta = atan2(y, x);
    Z = zernikeBasis(max(n), x, y);
    zReconstructed = reshape(Z * coeffs, size(x));
end
