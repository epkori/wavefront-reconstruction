%% 20240513 try to fit zernike to find out the problem of the setting
sh_lenspitch = 0.3;
radii_grid = 15;

x = -15:15;
y = -15:15;
[xx,yy] = meshgrid(x,y);

rmax = radii_grid;

xx_norm = xx/rmax;
yy_norm = yy/rmax;

ind_inpupil = xx_norm.^2+yy_norm.^2 <=1;

x_dense = -15:0.01:15;
y_dense = -15:0.01:15;
[xx_dense,yy_dense] = meshgrid(x_dense,y_dense);
xx_d_norm = xx_dense/rmax;
yy_d_norm = yy_dense/rmax;

%%
j_max = 14;
Zc = zernikeBasis2(j_max,xx_norm,yy_norm);

coeff_gt = [0.43;
            0.44;
            -0.27;
            0.92;
            0.63;
            -0.59;
            0.1;
            -0.17;
            -0.03;
            0.0017;
            -0.02;
            0.05;
            0.2;
            -0.16;
            0.044];

wf_gt_ = Zc*coeff_gt;
wf_gt = reshape(wf_gt_,size(xx_norm));

% %% here do it in a reverse way
% Zc_inpupil = zernikeBasis2(j_max,xx_norm(ind_inpupil),yy_norm(ind_inpupil));
% 
% wf_gt_inpupil = wf_gt(ind_inpupil);
% coeff_rev = Zc_inpupil\wf_gt_inpupil;
% 
% err = coeff_rev-coeff_gt;

%% create dwdxy
Zc_dense = zernikeBasis2(j_max,xx_d_norm,yy_d_norm);
wf_gt_dense_ = Zc_dense * coeff_gt;
wf_gt_dense = reshape(wf_gt_dense_,size(xx_d_norm));

% create gradient
[dx_dense, dy_dense] = gradient(wf_gt_dense,0.01/rmax);%sh_lenspitch*0.01);

dx_gt = dx_dense(1:100:end,1:100:end);
dy_gt = dy_dense(1:100:end,1:100:end);

% [dx_gt,dy_gt] = gradient(wf_gt,1/rmax);


wf_gt(~ind_inpupil) = nan;


%%
% [wfTest1,wfXX1,wfYY1,zReconstructed1,coeffs] = SHreconwf(dwdxy,pupil_grid,sh_lenspitch,radii_grid,2);
ii_outpupil = ~ind_inpupil;
ii_isnan = isnan(dx_gt) | isnan(dy_gt);


[dZdxy,~] = zernikeDerivatives(xx_norm(~ii_outpupil&~ii_isnan),yy_norm(~ii_outpupil&~ii_isnan),j_max);
dwdxy = [dx_gt(~ii_outpupil&~ii_isnan);dy_gt(~ii_outpupil&~ii_isnan)];

coeff_deriv_2 = dZdxy(:,2:end)\dwdxy;
coeff_deriv = coeff_gt;
coeff_deriv(2:end) = coeff_deriv_2;

err2 = coeff_deriv - coeff_gt;

Z2 =  zernikeBasis2(j_max,xx_norm,yy_norm);
wf_te_ = Z2*coeff_deriv;
wf_te = reshape(wf_te_,size(xx));
wf_te(ii_outpupil) = nan;

%%
 figure
 subplot(1,2,1)
 surf(xx,yy,wf_gt);colorbar;
 xlabel('X');
 ylabel('Y');
 zlabel('Z');
 title('Original surface');
 xlim([-15,15]);
 ylim([-15,15]);
 % zlim([-5e-3,1e-2]);

 subplot(1,2,2)
 surf(xx,yy,wf_te);colorbar;
 xlabel('X')
 ylabel('Y');
 zlabel('Z');
 title('Reconstructed surface');
 xlim([-15,15]);
 ylim([-15,15]);
 % zlim([-5e-3,1e-2]);

%%
figure;
plot(coeff_gt,'.r');grid on; hold on;
plot(coeff_deriv,'xb');

%% 
wf_err = wf_te - wf_gt;
figure;
imagesc(wf_err); axis equal; colorbar;

