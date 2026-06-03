function [center_pix,radii_pix,spotsfull_coord_arr_pix] = SHfindpupil_v2t1(i_thd,gsSigma,threshold, minSpotsMode,maxSpotsMode, ref)

%% a upgraded version, using regionprops
%2024-04-26 
% only output all spots (rather than filtering out ones out of
%pupil area) *
% remove discretizing center_pix **
% i_thd = double(i_thd);

% Feel free to play with these settings. They are for processing the sensor
% image and finding the spots. 

% i_thd = double(i_thd);

if isempty(gsSigma)
    gsSigma = 6;
end
if ~ref
    % Gaussian filter
    filteredImg = imgaussfilt(i_thd, gsSigma);
    % Morphological background removal 
    % se = strel('rectangle', [8 8]);
    se = strel('rectangle', [8 8]);
    background = imopen(filteredImg, se);
    filteredImg = filteredImg - background;

    % Convert to gray image (not sure / dont remember why)
    filteredImg = im2gray(filteredImg);

    % Gamma correction
    gamma_corrected = imadjust(filteredImg, [], [], 1.0);
    i_thd = imgaussfilt(gamma_corrected, 2);
end

% Threshold to binarize spots and background
if isempty(threshold)
    threshold = graythresh(i_thd);  % Otsu method
    threshold = threshold;
end
% i_bw = imbinarize(i_thd, threshold);  
i_bw = uint8(imbinarize(double(i_thd), 1));  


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

% Centering of reconstruction pupil, either by centering it based on center
% of all found spots, or center of the sensor image

% Center on average position of all found spots
%center_pix = [mean(x),mean(y)];

% center on the spot closest to the center of the image
center_pix = [size(i_thd,2), size(i_thd,1)]/2;
[~, center_spot_idx] = min(sum(([x,y] - center_pix).^2, 2));
center_pix = centroids(center_spot_idx, :);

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
