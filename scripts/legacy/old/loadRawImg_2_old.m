function [I,imgnum, imgname] = loadRawImg_2(dirname,imgidx)
% This is an AI generated version of the previous implementation.
% Supposedly it takes full paths also.


% loadRawImg(dirname,imgidx)
%
% Requires HSfiledir.mat in userpath.
% ... (rest of original help text) ...
%
% MODIFIED: Now accepts full absolute paths (e.g., 'D:/folder/subfolder')
% as 'dirname'. If 'dirname' is not an absolute path, it will
% fall back to the original behavior of searching in HSfiledir.mat.

%%% NEW: Initialize imgnum to prevent "not assigned" errors %%%
imgnum = 0;
I = []; % Initialize I as well for cleaner logic
imgname = [];

%%% NEW: Check if dirname is an absolute path %%%
% This Java method is a reliable, cross-platform way to check.
is_absolute = java.io.File(dirname).isAbsolute();

if ~is_absolute
    % --- ORIGINAL LOGIC: Search for 'dirname' in base paths ---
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
            if exist('I','var') && ~isempty(I) %%% Modified check %%%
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
            if exist('I','var') && ~isempty(I) %%% Modified check %%%
                warning('Loaded pupil image already exists. Probably there are multiple files with the same name.')
            end
            d_pupil{ii} = thisdir(~[thisdir.isdir]);
            
            %%% BUG FIX: Was d_HS{ii}, now d_pupil{ii} %%%
            imgnum = length(d_pupil{ii}); 
            
            if onlyimgN
                I = [];
            else
                I = imread(fullfile(d_pupil{ii}(imgidx).folder,d_pupil{ii}(imgidx).name));
            end
            return %%% NEW: Added return to exit after finding files %%%
        end
    end
    
else
    %%% NEW LOGIC: 'dirname' IS A FULL ABSOLUTE PATH %%%
    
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
    end
    
    imgnum = length(d_files);
    
    if onlyimgN
        I = [];
        % We are done, return the empty I and the imgnum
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
        return; % We found the image, we are done.
    end
end

% --- Fallback Warning ---
% This is now only reachable if the OLD (relative path) logic
% fails to find the path in any of the HSfiledir/Pupilfiledir loops.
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