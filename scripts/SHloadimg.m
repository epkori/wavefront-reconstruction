function data = SHloadimg(filepath,tag)
%-----load SH image and show it-----

data = imread(filepath);
if tag
    figure;
    imagesc(data);
    axis equal;
end

end