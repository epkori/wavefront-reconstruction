function [I,imgnum, imgname] = loadRawImg_2(dirname,imgidx)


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


imgnum = 0;
I = []; 
imgname = [];
is_absolute = java.io.File(dirname).isAbsolute();

if ~is_absolute
    filedirdir = fullfile(userpath,'HSfiledir.mat');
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
            if exist('I','var') && ~isempty(I)
                warning('Loaded HS image already exists. Probably there are multiple files with the same name.')
            end
            d_HS{ii} = thisdir(~[thisdir.isdir]);
            names = {d_HS{ii}.name};
            nums = regexp(names,'^\d+','match','once');
            nums = cellfun(@str2double, nums);
            [~, order] = sort(nums);
            d_HS{ii} = d_HS{ii}(order);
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
            if exist('I','var') && ~isempty(I)
                warning('Loaded pupil image already exists. Probably there are multiple files with the same name.')
            end
            d_pupil{ii} = thisdir(~[thisdir.isdir]);
            names = {d_pupil{ii}.name};
            nums = regexp(names,'^\d+','match','once');
            nums = cellfun(@str2double, nums);
            [~, order] = sort(nums);
            d_pupil{ii} = d_pupil{ii}(order);
            imgnum = length(d_pupil{ii}); 
            
            if onlyimgN
                I = [];
            else
                I = imread(fullfile(d_pupil{ii}(imgidx).folder,d_pupil{ii}(imgidx).name));
            end
            return
        end
    end
    
else
    
    if nargin < 2
        imgidx = [];
    end
    onlyimgN = (isempty(imgidx) || (imgidx == 0));
    
    thisdir = dir(dirname); % 'dirname' is the full path
    
    if isempty(thisdir)
        % Path doesn't exist or is invalid. dir() of a non-existent path
        % returns empty.
        d_files = [];
    else
        % Filter out directories (like '.' and '..')
        d_files = thisdir(~[thisdir.isdir]);

        % Natural sort based on leading integer
        names = {d_files.name};
        nums = regexp(names,'^\d+','match','once');
        nums = cellfun(@str2double, nums);
        [~, order] = sort(nums);
        d_files = d_files(order);
    end
    
    imgnum = length(d_files);
    
    if onlyimgN
        I = [];
        return; 
    else
        % Need to load an image
        if imgnum == 0
            warning('No image files found in %s.', dirname);
            I = [];
            return;
        elseif imgidx < 1 || imgidx > imgnum
            warning('Invalid imgidx: %d. Folder only contains %d images.', imgidx, imgnum);
            I = [];
            return;
        end
        
        % Path is valid, imgnum > 0, and imgidx is valid. Load it.
        I = imread(fullfile(d_files(imgidx).folder, d_files(imgidx).name));
        imgname = d_files(imgidx).name;
        return; 
    end
end


clear ii thisdirpath thisdir
if onlyimgN
    % If we only wanted imgnum and failed, imgnum is 0 (from top)
    % and I is []. This is correct.
    return;
else
    % We wanted an image but failed to find it.
    warning('Image %d in %s was not found in any search path.',imgidx,dirname)
    I = [];
end

end