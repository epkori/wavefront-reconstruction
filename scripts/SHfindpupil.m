function [center,radii] = SHfindpupil(i_thd)
%----- identify pupil location and size

%% pupil center: mass center of all data
i_thd = double(i_thd);
buffx = 0;
buffy = 0;
for y = 1:size(i_thd,1)
    for x = 1:size(i_thd,2)
        buffx = buffx + x*i_thd(y,x);
        buffy = buffy + y*i_thd(y,x);
    end
end
center = [buffx,buffy]/sum(i_thd(:));
center = [round(center(1)),round(center(2))];

%% semi-aperture
[xx,yy] = meshgrid(1:size(i_thd,2),1:size(i_thd,1));
xyf = [xx(:),yy(:)];
index = i_thd(:)>max(i_thd(:))/2;
xyf_eff = xyf(index,:);
rf_eff = sqrt((xyf_eff(:,1)-center(1)).^2 + (xyf_eff(:,2)-center(2)).^2);

% radii = min(max(rf_eff),600);
radii = min([max(rf_eff),size(i_thd,2) - center(1)-1,size(i_thd,1) - center(2)-1,center(1)-1,center(2)-1]);
%% plot
% figure;
% imagesc(i_thd); colormap gray; hold on;
% plot(center(1),center(2),'xr'); hold on;
% viscircles(center,radii,'LineStyle','--','LineWidth',0.1);
% axis equal;
% title('pupil area after thd');

end