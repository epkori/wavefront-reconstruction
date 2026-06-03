function cleanImg = test_filtering_process(Img)


I = im2double(Img);
I = imgaussfilt(I, 2);

se = strel('rectangle', [20 20]);

background = imopen(I, se);
Isub = I - background;

I = imadjust(Isub, [], [], 0.6);
I = imgaussfilt(I, 2);
%imshow(background)

threshold = graythresh(I);
bw = imbinarize(I, 'adaptive', 'ForegroundPolarity', 'bright', 'Sensitivity', 0.02);
figure;
imshow(bw)
bw = bwareafilt(bw, [250 600]);
cleanImg = imclearborder(bw);


