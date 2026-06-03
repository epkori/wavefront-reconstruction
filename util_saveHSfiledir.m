% Yuta Miyanishi
% Utility script for HS wavefront analysis
% Save .mat file that contains only directory path to the local (outside Git) directory for HS images
%
% USAGE
% 1. Change HSfiledir to path to root directory that contains all HS image directories in local
% 2. Run this code so that the directory path is saved.
%
% For compatibility across different platforms, the .mat file is saved in the userpath directory. 
% Make sure the userpath is not empty (by default it is $HOME/Documents/MATLAB). 
% 
% 2024-05-25 Support multiple paths (possibly local and external)
% 2024-05-06 Created

if isempty(userpath)
    error('Empty userpath. Assign some directory, by default $HOME/Documents/MATLAB, to userpath')
end

% ***** YOUR PATHS TO HS IMAGES (AND PUPIL IMAGES) HERE *****

%HSfiledir = {'/Users/yutamiya/Documents/MATLAB/LFacm_HSimages_local','/Volumes/YutaSSD/LFacm_HSimages'};
%Pupilfiledir = {'/Volumes/YutaSSD/LFacm_PupilMonitor'};
% **********

save(fullfile(userpath,'HSfiledir.mat'),"HSfiledir","Pupilfiledir")

for ii = 1:length(HSfiledir)
    fprintf('Path to the local directory for HS images (%s) is saved to .mat file in %s.\n',HSfiledir{ii},fullfile(userpath,'HSfiledir.mat'))
end
for ii = 1:length(Pupilfiledir)
    fprintf('Path to the local directory for pupil cam images (%s) is saved to .mat file in %s.\n',Pupilfiledir{ii},fullfile(userpath,'HSfiledir.mat'))
end

clear