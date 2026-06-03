function [center_pix,radii_pix,spotsfull_coord_arr_pix] = SHfindpupil_v2(i_thd,gsSigma,threshold, minSpotsMode,maxSpotsMode)

%% a upgraded version, using regionprops
%2024-04-26 
% only output all spots (rather than filtering out ones out of
%pupil area) *
% remove discretizing center_pix **
ORIG_FILTERING = true;
if ORIG_FILTERING
    % gaussian filter
    if isempty(gsSigma)
        gsSigma = 6;
    end
    filteredImg = imgaussfilt(i_thd, gsSigma);
    se = strel('rectangle', [20 20]);
    
    background = imopen(filteredImg, se);
    filteredImg = filteredImg - background;

    filteredImg = im2gray(filteredImg);
    gamma_corrected = imadjust(filteredImg, [], [], 0.95);

    if isempty(threshold)
        threshold = graythresh(gamma_corrected);  % Otsu method
    end
    i_bw = imbinarize(filteredImg, threshold);  
    %figure;
    %imshow(i_bw)
    
    
    %%
    if isempty(minSpotsMode)
        cleanImg = bwareaopen(i_bw, 100);  % remove spots smaller than 100pixels
    elseif minSpotsMode == 0
        cleanImg = i_bw;
    elseif minSpotsMode >= 1
        minSpotsPixels = minSpotsMode;
        cleanImg = bwareaopen(i_bw, minSpotsPixels);
    else
        error('error, unvalid min spotsize');
    end

else
    cleanImg = test_filtering_process(i_thd);
end

%%
[labeledImage, numSpots] = bwlabel(cleanImg);  % label contineous regions
props = regionprops(labeledImage, 'Area', 'PixelIdxList');
area_size_list = cat(1,props.Area);
if isempty(maxSpotsMode)
    % filter out larger spots
        maxArea = mean(area_size_list)+2*std(area_size_list);
        for k = 1:numel(props)
            if props(k).Area > maxArea
                labeledImage(props(k).PixelIdxList) = 0;
            end
        end
        cleanImg = labeledImage > 0;  % label image to binary image
elseif maxSpotsMode ~= 0
    if maxSpotsMode>=1
        maxSpotsPixels = maxSpotsMode;
        maxArea = maxSpotsPixels;
        for k = 1:numel(props)
            if props(k).Area > maxArea
                labeledImage(props(k).PixelIdxList) = 0;
            end
        end
        cleanImg = labeledImage > 0;  % label image to binary image
    else
        error('error, unvalid max spotsize');
    end
% maxSpotsMode = 0 不对  cleanImg 做处理
end
   

%% iterate once more to only include valid spots

[labeledImage, numSpots] = bwlabel(cleanImg);

properties = regionprops(labeledImage, 'Centroid');
centroids = cat(1, properties.Centroid);

% initial spots centers
x = centroids(:,1);
y = centroids(:,2);

%% get center and radii and keep only spots within the circle
%center_pix = [mean(x),mean(y)];
center_pix = [1024, 1024];
[~, center_spot_idx] = min(sum(([x,y] - [1024, 1024]).^2, 2));
center_pix = centroids(center_spot_idx, :);
%center_pix = [1400, 700];

%radii_pix = mean([range(x)/2,range(y)/2]);
dist2 = (centroids(:,1)- center_pix(1)).^2 + (centroids(:,2)- center_pix(2)).^2;
radii_pix = sqrt(max(dist2));
% radii_pix = radii_pix/2;

%*, **
spotsfull_coord_arr_pix = centroids;
% inpupil = (x-center_pix(1)).^2 + (y-center_pix(2)).^2 < radii_pix^2;
% spot_coord_arr_pix = centroids(inpupil,:);
% center_pix = round(center_pix);

% 
%figure;
%imagesc(i_bw); hold on; axis equal; colormap gray;
%plot(spotsfull_coord_arr_pix(:,1),spotsfull_coord_arr_pix(:,2),'+g'); 

end
