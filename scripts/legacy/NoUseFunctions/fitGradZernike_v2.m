function coeffs4 = fitGradZernike_v2(xx_norm,yy_norm,dwdxx_fill,dwdyy_fill,j_max)

%(x, y, grad_xx,grad_yy, j_max)
ii_isnan = isnan(dwdxx_fill)|isnan(dwdyy_fill);
ii_outpupil = xx_norm.^2+yy_norm.^2 >= 1;

GradZ = zernikeDerivatives(xx_norm(~ii_outpupil&~ii_isnan),yy_norm(~ii_outpupil&~ii_isnan),j_max);
dwdxx_inpupil = dwdxx_fill(~ii_outpupil&~ii_isnan);
dwdyy_inpupil = dwdyy_fill(~ii_outpupil&~ii_isnan);

gradz = [dwdxx_inpupil(:);dwdyy_inpupil(:)];

% GradZ_ = GradZ(:,2:end);
coeffs4_ = GradZ(:,2:end)\gradz;

coeffs4 = [0;coeffs4_];
end


% %%
% function GradZ = zernikeGrad(j_max,x,y)
% 
% GradZ = nan(2*length(x(:)),j_max+1);
% Z = zernikeBasis2(j_max,x,y);
% 
% for j1 = 0:j_max
%     n = ceil((-3+sqrt(9+8*j1))/2);
%     if n<0
%         n = 0;
%     end
%     m = 2*j1-n*(n+2);
% 
% 
%     if m>=0
%         m_absm = 1;
%     else
%         m_absm = -1;
%     end
% 
% 
%     dz_j_dx_term1 = zeros(length(x(:)),1);
%     dz_j_dx_term2 = zeros(length(x(:)),1);
%     dz_j_dy_term1 = zeros(length(x(:)),1);
%     dz_j_dy_term2 = zeros(length(x(:)),1);
% 
%     if  abs(m)+1 <= n-1
%         for n_prime1 = abs(m)+1 :2: n-1  
% 
%             m_prime1_x = m_absm*(abs(m)+1);                 
%             j_prime_x = (n_prime1*(n_prime1+2) + m_prime1_x)/2;          
%             Z_nm_prime1_x =  Z(:,j_prime_x+1);       
%             dz_j_dx_term1 = dz_j_dx_term1 + (n_prime1+1)* Z_nm_prime1_x;
% 
%             m_prime1_y = -m_absm*(abs(m)+1);
%             j_prime_y = (n_prime1*(n_prime1+2) + m_prime1_y)/2;  
%             Z_nm_prime1_y =  Z(:,j_prime_y+1);
%             dz_j_dy_term1 = dz_j_dy_term1 + (n_prime1+1)* Z_nm_prime1_y;
%         end
%     end
% 
%     for n_prime2 = abs(m)-1 :2: n-1
%         if m ~= 0 && m~=-1
%             m_prime2_x =  m_absm*(abs(m)-1);
%             j_prime_x = (n_prime2*(n_prime2+2) + m_prime2_x)/2;
%             Z_nm_prime2_x =  Z(:,j_prime_x+1);  
%             dz_j_dx_term2 = dz_j_dx_term2 + (1-double(m==0))*(1-double(m==-1))*(n_prime2+1)*Z_nm_prime2_x;
%         elseif m ~=0 && m ~= 1
%             m_prime2_y =  -m_absm*(abs(m)-1);
%             j_prime_y = (n_prime2*(n_prime2+2) + m_prime2_y)/2;
%             [j1,m,n]
%             [j_prime_y,m_prime2_y,n_prime2]
%             Z_nm_prime2_y =  Z(:,j_prime_y+1); 
%             dz_j_dy_term2 = dz_j_dy_term2 + (1-double(m==0))*(1-double(m==1))*(n_prime2+1)*Z_nm_prime2_y;
%         end
%     end
%     dz_j_dx = (1+double(m==0))* (dz_j_dx_term1+dz_j_dx_term2);
%     dz_j_dy = (1+double(m==0))*m_absm*(dz_j_dy_term1 - dz_j_dy_term2 );
% 
%     GradZ(:,j1+1) = [dz_j_dx(:);dz_j_dy(:)];
% end
% 
% end