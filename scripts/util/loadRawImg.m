function [I,imgnum] = loadRawImg(dirname,imgidx)
% loadRawImg(dirname,imgidx)
%
% Requires HSfiledir.mat in userpath.
% Automatically seek the img (either HS or pupil) file in the dirname directory, then load and return the loaded image. 
% 
% When imgidx is not given (only dirname given) or it is zero/empty, it only returns number of images in the directory. 
%
% USAGE
% 1. Load N-th image in directory "dirname"
%    I = loadRawImg('dirname',N);
% 2. Fetch the number of images in the directory "dirname"
%    [~,N] = loadRawImg('dirname');
%
% It is fine to get these two at once ( [I,N] = loadRawImg('dirname',N) )

filedirdir = fullfile(userpath,'HSfiledir.mat')
d = dir(filedirdir);
if isempty(d)
    error('Can''t find HSfiledir.mat in userpath. Generate it with util_saveHSfiledir.m before running me.')
else
    load(fullfile(userpath,'HSfiledir.mat'),"HSfiledir","Pupilfiledir")
end
clear d

if nargin < 2
    imgidx = [];
end
onlyimgN = (isempty(imgidx) || (imgidx == 0)); % If true, this func only returns the number of images in the directory. 

d_HS = cell(size(HSfiledir));
d_pupil = cell(size(Pupilfiledir));

for ii = 1:length(HSfiledir)
    thisdirpath = fullfile(HSfiledir{ii},dirname);
    thisdir = dir(thisdirpath);
    if isempty(thisdir)
        d_HS{ii} = [];
    else
        if exist('I','var')
            warning('Loaded HS image already exists. Probably there are multiple files with the same name.')
        end
        d_HS{ii} = thisdir(~[thisdir.isdir]);
        imgnum = length(d_HS{ii});
        if onlyimgN
            I = [];
        else
            test = d_HS{ii}(imgidx).folder,d_HS{ii}(imgidx).name
            I = imread(fullfile(d_HS{ii}(imgidx).folder,d_HS{ii}(imgidx).name));
        end
        return
    end
end

assert(isequal(cellfun(@isempty,d_HS),ones(size(d_HS)))) % Make sure any image from HS image directories was not found. 
for ii = 1:length(Pupilfiledir)
    thisdirpath = fullfile(Pupilfiledir{ii},dirname);
    % d_pupil{ii} = dir(thisdirpath);
    thisdir = dir(thisdirpath);
    if isempty(thisdir)
        d_pupil{ii} = [];
    else
        if exist('I','var')
            warning('Loaded pupil image already exists. Probably there are multiple files with the same name.')
        end
        d_pupil{ii} = thisdir(~[thisdir.isdir]);
        imgnum = length(d_HS{ii});
        if onlyimgN
            I = [];
        else
            I = imread(fullfile(d_pupil{ii}(imgidx).folder,d_pupil{ii}(imgidx).name));
        end
    end
end

clear ii thisdirpath thisdir

if ~exist('I','var')
    warning('Image %d in %s was not found.',imgidx,dirname)
    I = [];
end