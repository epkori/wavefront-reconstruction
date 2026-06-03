
function [Z,Z_unnorm] = zernikeBasis2(j_max,x,y, USE_ONLY_SPHERICAL)
    arguments
        j_max
        x
        y 
        USE_ONLY_SPHERICAL = false 
    end
rho = sqrt(x.^2 + y.^2);
theta = atan2(y, x);
Z = nan(length(x(:)),j_max+1);
Z_unnorm = Z;

for j = 0:j_max
    n = ceil((-3+sqrt(9+8*j))/2);
    m = 2*j-n*(n+2);
    if (((m == 0) || (n <=3)) && USE_ONLY_SPHERICAL) || ~USE_ONLY_SPHERICAL
        if m ~=0
            delta_m0 = 0;
        else
            delta_m0 = 1;
        end
    
        Normfactor_n_m = sqrt(2*(n+1)/(1+delta_m0));
        R_n_absm = zeros(size(rho));
        for s = 0:(n-abs(m))/2
            R_n_absm = R_n_absm + ((-1)^s * factorial(n-s)) / (factorial(s) * factorial((n+abs(m))/2 - s) * factorial((n-abs(m))/2 - s)) * rho.^(n-2*s);
        end

        % Zernike polynomial creation
        if m>=0
            z_j = Normfactor_n_m .* R_n_absm .*cos(m.*theta);
        else
            z_j = Normfactor_n_m .* R_n_absm .*sin(abs(m).*theta);
        end

        Z(:,j+1) = z_j(:);
        Z_unnorm(:,j+1) = z_j(:)./Normfactor_n_m;
    
    else
        Z(:,j+1) = 0;
        Z_unnorm(:,j+1) = 0;
    end
end
end
