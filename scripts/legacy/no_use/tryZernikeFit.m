% try zernike fit

% 示例：创建和显示面型
xData = linspace(-3, 3, 31);
yData = linspace(-3, 3, 31);
[xMesh, yMesh] = meshgrid(xData, yData);
zData = exp(-5*((xMesh/3).^2 + (yMesh/3).^2)); % 假设的原始面型数据

% 计算Zernike多项式系数（取前20项）
maxOrder = 4; % 根据需要的Zernike项数调整n的最大值，这里举例用4作为最大阶数
[n, m, coeffs] = fitZernike(xMesh, yMesh, zData, maxOrder);

% 重建面型
zReconstructed = reconstructZernike(xMesh, yMesh, n, m, coeffs);

% 显示面型
figure;
subplot(1,2,1);
surf(xMesh, yMesh, zData);
title('原始面型');
xlabel('X');
ylabel('Y');
zlabel('Z');

subplot(1,2,2);
surf(xMesh, yMesh, zReconstructed);
title('通过Zernike多项式重建的面型');
xlabel('X');
ylabel('Y');
zlabel('Z');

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

