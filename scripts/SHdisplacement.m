function [grid_zzdx,grid_zzdy,countfakespots,pcenter,pradius,miscorrspotsxy] = SHdisplacement(spotsxy,mlcinpupilxy,refinpupil_dxdy,sh_gridsize_pix,USEREF,MODE, ref, f)
% Test spot displacement vectors at every effective microlens centers (MLCs) or the reference spot centers (which again correspond to MLCs one by one)
% 
% --- Input args ---
% spotsxy: pixel coordinates (not centered) of test spots. Column 1 (x) and Column 2 (y). size(spotsxy,1) is the number of the spots. 
% mlcinpupilxy: pixel coordinates (not centered) of MLCs. Only includes a subset of MLCs which just covers the pupil area. 
% refinpupil_dxdy: pixel displacements (vectors) of the reference spots. Only includes these the area of which covers the pupil. 
% sh_gridsize_pix: how many pixels fill the microlens pitch. 
% USEREF: the flag indicating whether the reference is included or not. If false, this works in the absolute mode. 
% MODE: toggles spot matching modes. Empty ([] or '') or 'searchbox' for classic search box (Frank's original) method. 'minimum' for minimum-distance spot matching.
% 
% --- Output args ---
% grid_zzdx: Test spot displacements in x dir. Same shape (dims) to mlcinpupilxy. May include NaN where no spot is found (or confused) in the microlens search box. 
% grid_zzdy: Test spot displacements in y dir.
% countfakespots: Number of the false spots (confusing microlens search box, having more than one spots in it)
% pcenter: Pupil center in pixels calculated from the microlens boxes
% pradius: Pupil radius in pixels calculated from the microlens boxes
% miscorrspotsxy: For debugging use. Pixel coordinates (not centered) of spots that aren't corresponded one for each to microlens box. Column 1 (x) and Column 2 (y). size(spotsxy,1) is the number of the spots. 

VISUALIZE = false;

PXPITCH = 5.5 * 1e-3; % pixel pitch in mm
MLFocLen = f; % Focal length of microlenses in mm

if nargin < 6
    MODE = [];
end

if isempty(MODE) || isequal(MODE,'')
    MODE = "searchbox";
end

countfakespots = [];
miscorrspotsxy = [];

if strcmp(MODE,"zernike")
    %% Zernike polynomial sorting
    if VISUALIZE
        fzer = figure("Units","pixels","Position",[300,120,900,800]);
        clrs = lines;
    end

    if USEREF
        refspotsxy = mlcinpupilxy + refinpupil_dxdy;
    else
        refspotsxy = mlcinpupilxy;
    end
    [mlcinpupilxy,idx_mlcsort] = sortrows(mlcinpupilxy,[2,1]);
    refspotsxy = refspotsxy(idx_mlcsort,:);
    %disp(["Size of refspotsxy: ", size(refspotsxy)]);
    %disp(["Size of refinpupil_dxdy: ", size(refinpupil_dxdy)]);
    %disp(["Size of idx_mlcsort: ", size(idx_mlcsort)]);
    if ~ref
        refinpupil_dxdy = refinpupil_dxdy(idx_mlcsort,:);
    end
    % Initial pairing by minimum distance
    [spotsxy_eachref,ispaired_refspots] = minDistSpotPairing(spotsxy,refspotsxy);
    
    %{
    finit = figure;
    tiledlayout(finit,1,2,"TileSpacing","tight");
    nexttile
    scatter(mlcinpupilxy(:,1),mlcinpupilxy(:,2),[],0.2*ones(1,3),"Marker","+");
    hold on
    scatter(refspotsxy(:,1),refspotsxy(:,2),[],"blue","Marker","+");
    axis equal
    nexttile
    plot(spotsxy_eachref(:,1),spotsxy_eachref(:,2),"LineStyle","none","Marker","x")
    hold on 
    plot(refspotsxy(ispaired_refspots,1),refspotsxy(ispaired_refspots,2),"LineStyle","none","Marker","+","Color","k")
    plot(refspotsxy(~ispaired_refspots,1),refspotsxy(~ispaired_refspots,2),"LineStyle","none","Marker","+","Color","m")
    axis equal
    % plot(spotsxy(:,1),spotsxy(:,2),"LineStyle","none","Marker",".","Color",[0.1,0.4,0.9])
    %}

    % Initial estimation of pupil size in mm
    [pradius,pcenter,omittedmlc] = populationPupilDiam(mlcinpupilxy(ispaired_refspots,:),2);
    
    mlcNxdir = length(unique(mlcinpupilxy(:,1))); % Number of x-direction grids of MLCs (that covers pupil)
    mlcNydir = length(unique(mlcinpupilxy(:,2))); % Number of y-direction grids of MLCs (that covers pupil)
    assert(mlcNxdir * mlcNydir == size(refspotsxy,1), "Error in Zernike-polynomial spot sorting. Microlens grid has irregular shape.") % Make sure ref spots shape a complete rectangle
    
    % Ref spot coords (page1:x, page2:y) in the shape of MLC grids (row & column in matrix correspond to spot rows and spot columns in HS images)
    % This is for making it easy to find the first "central" 3x3 spots and expanding the spots to be sorted in further steps.
    refspots_grid(:,:,1) = reshape(refspotsxy(:,1),mlcNxdir,mlcNydir)'; % Ref spots are sorted in x-direction-in-HS-first order. reshape() fills column-first, so do it in permuted mat in the first step. 
    refspots_grid(:,:,2) = reshape(refspotsxy(:,2),mlcNxdir,mlcNydir)'; 

    % MLCs in the same manner
    mlcs_grid(:,:,1) = reshape(mlcinpupilxy(:,1),mlcNxdir,mlcNydir)'; 
    mlcs_grid(:,:,2) = reshape(mlcinpupilxy(:,2),mlcNxdir,mlcNydir)';

    % Positions of the grid normalized to the unit circle of pupil radius at its center
    % pradius = pradius + 0.27 / 2 / PXPITCH; % Given that the population-based pupil *diameter* has a constant error of -0.27 mm from observation. 
    pradius = pradius * 1.4; % Intentionally enlarge the size of unit circle so that it may cover all the MLCs even when some peripheral MLCs are not included in the initial pairing.  
    % pradius = pradius * 1.1; %%%% [I reduced the enlargement factor for the wavefront reconstruction to have a pupil diameter closer to 6 mm as it should be for my AR display]
    mlcs_grid_norm(:,:,1) = (mlcs_grid(:,:,1)-pcenter(1)) / pradius;
    mlcs_grid_norm(:,:,2) = (mlcs_grid(:,:,2)-pcenter(2)) / pradius;
    mlcs_isinpupil = (vecnorm(mlcs_grid_norm,2,3) <= 1);

    % Put the test spot coords (tentatively paired to ref spots of minimum distance) in the MLC-grid matrix as well. 
    spots_grid(:,:,1) = reshape(spotsxy_eachref(:,1),mlcNxdir,mlcNydir)'; 
    spots_grid(:,:,2) = reshape(spotsxy_eachref(:,2),mlcNxdir,mlcNydir)'; 

    % Visualization 
    if VISUALIZE
        sref = scatter(refspots_grid(:,:,1),refspots_grid(:,:,2),[],[0.2,0.2,0.2],"Marker","+","DisplayName","Reference spots","LineWidth",1);
        hold on
        stest = scatter(spots_grid(:,:,1),spots_grid(:,:,2),[],clrs(1,:),"Marker","x","DisplayName","Test spots","LineWidth",2);
        plot(spotsxy(:,1),spotsxy(:,2),"LineStyle","none","Marker",".","Color",[0.1,0.4,0.9])
        srefxy(:,:,1) = cat(1,sref.XData); % Each sref(i).X/YData is a row vector, now piled up along rows
        srefxy(:,:,2) = cat(1,sref.YData);
        xt = @(t) pradius*cos(t)+pcenter(1);
        yt = @(t) pradius*sin(t)+pcenter(2);
        fplot(xt,yt,[-pi,pi],"LineStyle","--")
        axis equal
        title("Test and reference spot sorting/pairing: Zernike fitting")
    end
    % End of visualization

    %assert(mlcNxdir == mlcNydir,"Error in Zernike-polynomial spot sorting. Microlens grid has to be square-shaped.")

    spotsxy_ispaired = zeros(size(spotsxy,1),1,'logical'); % This doesn't have to be spots_xy (obtained from permuted form = grid2vectorxy(spots_grid)), because it is solely identified by its elements (xy vectors), not index. 

    OSAidx_upto = 5;
    idx_GRIDCENTERxy = ceil([mlcNxdir,mlcNydir]./2); % Naive way of locating initial search boxes (center of the pupil)
    for subgridlen = 3:2:max(mlcNxdir, mlcNydir) % Zernike polynomial fitting starts with 3x3 subgrids. 
        % original row: ydiridx = idx_GRIDCENTERxy(2)-(subgridlen-1)/2 : idx_GRIDCENTERxy(2)+(subgridlen-1)/2;
        % original row: xdiridx = idx_GRIDCENTERxy(1)-(subgridlen-1)/2 : idx_GRIDCENTERxy(1)+(subgridlen-1)/2;
        ydiridx_full = idx_GRIDCENTERxy(2)-(subgridlen-1)/2 : idx_GRIDCENTERxy(2)+(subgridlen-1)/2;
        xdiridx_full = idx_GRIDCENTERxy(1)-(subgridlen-1)/2 : idx_GRIDCENTERxy(1)+(subgridlen-1)/2;
        ydiridx = ydiridx_full(ydiridx_full > 0 & ydiridx_full <= mlcNydir);
        xdiridx = xdiridx_full(xdiridx_full > 0 & xdiridx_full <= mlcNxdir);
        subrefspots = refspots_grid(ydiridx,xdiridx,:);
        subtestspots = spots_grid(ydiridx,xdiridx,:);

        if subgridlen == 3 % If this is in the first iteration, central 3x3 grid is already paired. 
            spotsxy_ispaired(ismember(spotsxy,grid2xyvector(subtestspots),'rows')) = true;
        else
            OSAidx_upto = 14;
        end

        if nnz(~isnan(subtestspots(:,:,1))) < OSAidx_upto
            % Too many NaNs (invalid test spots) in the subgrid to be fitted so that the problem is ill-posed
            warning("Too many invalid test spots in Zernike sorting. Skip the sorting and substitute minimum distance pairing as a fallback.")
            [grid_zzdx,grid_zzdy,countfakespots,pcenter,pradius,miscorrspotsxy] = SHdisplacement(spotsxy,mlcinpupilxy,refinpupil_dxdy,sh_gridsize_pix,USEREF,'minimum');
            return
        end

        % Visualization of spots in interest
        if VISUALIZE
            % Loop through each handle in case scatter created multiple objects
            for isctr = 1:length(sref)
                % On each iteration, reset the colors of all spots to a default
                if ~isempty(sref(isctr).XData)
                    sref(isctr).CData = repmat([0.2, 0.2, 0.2], length(sref(isctr).XData), 1);
                end
                if ~isempty(stest(isctr).XData)
                    stest(isctr).CData = repmat(clrs(1,:), length(stest(isctr).XData), 1);
                end
        
                % Get coordinates of plotted test spots for this handle
                all_test_spots_xy = [stest(isctr).XData; stest(isctr).YData]';
        
                % Color already paired test spots (green)
                if ~isempty(all_test_spots_xy)
                    pairedtestidx = ismember(all_test_spots_xy, spotsxy(spotsxy_ispaired,:), 'rows');
                    if nnz(pairedtestidx) > 0
                        stest(isctr).CData(pairedtestidx,:) = repmat(clrs(3,:), nnz(pairedtestidx), 1);
                    end
                end
        
                % Get coordinates of reference spots in the current subgrid
                x_coords = subrefspots(:,:,1);
                y_coords = subrefspots(:,:,2);
                subrefspots_xy = [reshape(x_coords, [], 1), reshape(y_coords, [], 1)];
                
                all_ref_spots_xy = [sref(isctr).XData; sref(isctr).YData]';
        
                % Color reference spots in the current subgrid (red)
                if ~isempty(all_ref_spots_xy)
                    srefsubidx = ismember(all_ref_spots_xy, subrefspots_xy, 'rows');
                    if nnz(srefsubidx) > 0
                        sref(isctr).CData(srefsubidx,:) = repmat(clrs(2,:), nnz(srefsubidx), 1);
                    end
                end
            end % End of loop over handles
        
            % Visualize tentative spot displacement vectors
            if exist("qdiff",'var') && isvalid(qdiff)
                delete(qdiff)
            end
            diffvecs = subtestspots - subrefspots;
            qdiff = quiver(subrefspots(:,:,1), subrefspots(:,:,2), diffvecs(:,:,1), diffvecs(:,:,2), 'off', 'Color', clrs(3,:), "LineWidth", 1.5);
        
            drawnow;
        end


        % End of Visualization

        % Create a full-size grid of NaNs
        diffxy_subgrids = NaN(mlcNydir, mlcNxdir, 2);
        % Place the calculated displacements directly into the correct sub-region
        diffxy_subgrids(ydiridx, xdiridx, :) = subtestspots - subrefspots;
        diffxy_subgrids_normcirc = diffxy_subgrids .* PXPITCH .* (pradius .* PXPITCH) ./ MLFocLen; % "Normalized" derivatives of the measured wavefront

        assert(isequal(isnan(diffxy_subgrids_normcirc(:,:,1)),isnan(diffxy_subgrids_normcirc(:,:,2)))) % Make sure x and y test derivatives at the same grid position may be either both NaN or both real. 
        testspots_isnan = isnan(diffxy_subgrids_normcirc(:,:,1)); % Flags that indicate NaN positions in diffxy_subgrids_normcirc

        % Fitting Zernike functions to the spot displacements
        xx = mlcs_grid_norm(:,:,1);
        xx = xx(mlcs_isinpupil & ~testspots_isnan);
        yy = mlcs_grid_norm(:,:,2);
        yy = yy(mlcs_isinpupil & ~testspots_isnan);
        ZerGrads = zernikeDerivatives(xx,yy,OSAidx_upto);

        test_gradx = diffxy_subgrids_normcirc(:,:,1);
        test_gradx = test_gradx(mlcs_isinpupil & ~testspots_isnan);
        test_grady = diffxy_subgrids_normcirc(:,:,2);
        test_grady = test_grady(mlcs_isinpupil & ~testspots_isnan);

        test_gradxy = [test_gradx;test_grady];
        coeffs4 = ZerGrads(:,2:end) \ test_gradxy;
        coeffs = [0;coeffs4];

        if subgridlen == mlcNxdir
            % If the subgrid reaches the whole grid, there is no "next" MLCs, thus end the sorting iteration. 
            break
        end
        % Compute the local gradients at the next searching boxes (MLCs) in the grid

        % Locate the "next" MLCs = the surrounding search boxes

        % Define the full range for the next subgrid
        next_ydiridx_full = idx_GRIDCENTERxy(2)-(subgridlen+1)/2 : idx_GRIDCENTERxy(2)+(subgridlen+1)/2;
        next_xdiridx_full = idx_GRIDCENTERxy(1)-(subgridlen+1)/2 : idx_GRIDCENTERxy(1)+(subgridlen+1)/2;
        
        % Clip the ranges to be within the actual grid boundaries
        next_ydiridx_clipped = next_ydiridx_full(next_ydiridx_full > 0 & next_ydiridx_full <= mlcNydir);
        next_xdiridx_clipped = next_xdiridx_full(next_xdiridx_full > 0 & next_xdiridx_full <= mlcNxdir);
        
        % Create the meshgrid from the valid, clipped indices
        [idx_xx, idx_yy] = meshgrid(next_xdiridx_clipped, next_ydiridx_clipped);

        next_mlcidx_whole = sub2ind(size(mlcs_grid_norm(:,:,1)),idx_yy,idx_xx); % For some reason idx_yy and idx_xx should be in this order (I confirmed this with experiment)
        [idx_xx,idx_yy] = meshgrid(xdiridx,ydiridx);
        curr_mlcidx = sub2ind(size(mlcs_grid_norm(:,:,1)),idx_yy,idx_xx);
        next_mlcidx_linear = setdiff(next_mlcidx_whole,curr_mlcidx); % Linear index indicating the MLCs (,the ref spots, and the tentative test spots) of the next search boxes
        next_mlcs_xy = grid2xyvector(mlcs_grid_norm);
        next_mlcs_xy = next_mlcs_xy(intersect(next_mlcidx_linear,find(mlcs_isinpupil)),:); % Positions (x and y in pixels) of the MLCs of the next (surrounding) search boxes

        if isempty(next_mlcs_xy)
            % All next MLCs fall outside the pupil area thus finish the iteration
            break
        end

        % Get the specific Zernike gradients (ones weighted by the fitted coeffs) at these next MLCs
        ZerGrads_nextmlcs = zernikeDerivatives(next_mlcs_xy(:,1),next_mlcs_xy(:,2),OSAidx_upto); % (Normalized) Zernike derivative functions evaluated at the next MLCs. First half of the rows are x derivatives, and the last half is for y derivatives.
        FittedZerGrads_nextmlcs = sum(coeffs'.*ZerGrads_nextmlcs,2); % Get the gradients the next MLCs, according to the fitted Zernike coeffs. First half of the rows is for x direction, the last half for y direction
        
        % Visualization
        if VISUALIZE
            gradvecs = reshape(FittedZerGrads_nextmlcs,size(next_mlcs_xy));
            next_mlcs_xy_pix = grid2xyvector(mlcs_grid);
            next_mlcs_xy_pix = next_mlcs_xy_pix(intersect(next_mlcidx_linear,find(mlcs_isinpupil)),:);
            if exist("qvlocgrad",'var')
                delete(qvlocgrad)
                clear qvlocgrad
            end
            qvlocgrad = quiver(next_mlcs_xy_pix(:,1),next_mlcs_xy_pix(:,2),gradvecs(:,1),gradvecs(:,2),"Color",clrs(2,:));
        end
        % End of visualization

        % Obtain the predicted spot displacements at the next MLCs by doing opposite
        next_mlcs_PredictedSpotDisp_xy_pix = FittedZerGrads_nextmlcs * MLFocLen / (pradius * PXPITCH.^2);
        next_mlcs_PredictedSpotDisp_xy_pix = reshape(next_mlcs_PredictedSpotDisp_xy_pix,size(next_mlcs_xy));
        refspots_xy_next_mlcs = grid2xyvector(refspots_grid);
        refspots_xy_next_mlcs = refspots_xy_next_mlcs(intersect(next_mlcidx_linear,find(mlcs_isinpupil)),:); % Positions of ref spots corresponding to the next MLCs (if exist)
        next_mlcs_PredictedSpotPos_xy_pix = refspots_xy_next_mlcs + next_mlcs_PredictedSpotDisp_xy_pix; % Predicted positions of the test spots for the next MLC search boxes = centers of the next search boxes
        
        % Test spots that are the subject of pairing this time (all tests - already sorted in the current idx)
        % 
        % --- Based on MLC grid. May cause fail (some test spots left unpaired because of initial minimum-distance pairing). 
        spots_xy = grid2xyvector(spots_grid); % Note this is different from spotsxy, which is vectorized *before* permutation for HS grid (spots_grid)
        % idx_entire_testspotgrid = 1:numel(spots_grid(:,:,1));
        % idx_spots_candidates_next = setdiff(idx_entire_testspotgrid,curr_mlcidx);
        % spots_candidates_next0 = spots_xy(idx_spots_candidates_next,:);
        % --- Based on the marker. 
        spots_candidates_next = spotsxy(~spotsxy_ispaired,:);
        % disp(nnz(~spotsxy_ispaired))

        % Visualization: predicted reference spots for the next MLCs = positions of the centers of the next search boxes
        if VISUALIZE
            if exist("scpredref",'var')
                delete(scpredref)
                clear scpredref
            end
            scpredref = scatter(next_mlcs_PredictedSpotPos_xy_pix(:,1),next_mlcs_PredictedSpotPos_xy_pix(:,2),48,clrs(4,:),"Marker","square","LineWidth",1.5);

            stestxy(:,:,1) = cat(1,stest.XData); % Each sref(i).X/YData is a row vector, now piled up along rows
            stestxy(:,:,2) = cat(1,stest.YData);
            stestsubidx = ismember(stestxy(:,:,1),spots_candidates_next(:,1)) & ismember(stestxy(:,:,2),spots_candidates_next(:,2));
            for itctr = 1:length(stest)
                stest(itctr).CData(stestsubidx(itctr,:),:) = clrs(7,:).*ones(nnz(stestsubidx(itctr,:)),1);
            end
            %pause(0.2);
        end
        % End of visualization
        
        % Pair the predicted "next" ref spots computed from fitted Zernike above 
        % to the candidates of test spots = all except already paired (in the current MLCs). 
        % Note that predicted next refs are much fewer than the all possible test spots, thus the function is used in the opposite way than simple pairing
        
        % Note that test spot candidates here are much more than PredictedSpotPos = "smarter" ref spots, thus this function automatically works differently from classic minimum-distance matching like in the beginning (see function code for detail). 
        testxy_eachnextref = minDistSpotPairing(spots_candidates_next, next_mlcs_PredictedSpotPos_xy_pix); 
        spots_xy(intersect(next_mlcidx_linear,find(mlcs_isinpupil)),:) = testxy_eachnextref; % Update spots_grid (test spots' x and y pos corresponding to MLCs) with ones paired to ref spots based on predicted from fitted Zernike
        spotsxy_ispaired(ismember(spotsxy,testxy_eachnextref,'rows')) = true;
        spots_grid = reshape(spots_xy,size(spots_grid)); 

        if all(spotsxy_ispaired)
            % All test spots are paired (marked true), finish iteration
            break
        end
    end
    diffvecs = spots_grid - refspots_grid;

    % Get the final estimation of pupil size and position from properly paired MLCs
    MLCxy_valid_final = grid2xyvector(refspots_grid);
    spots_xy = grid2xyvector(spots_grid);
    MLCxy_valid_final = MLCxy_valid_final(~isnan(spots_xy(:,1)),:);
    [pradius,pcenter,omittedmlc] = populationPupilDiam(MLCxy_valid_final,2);
    % [pradius_old,pcenter_old,omittedmlc_old] = populationPupilDiam(MLCxy_valid_final,[]); 

    % Visualization: end of sorting
    if VISUALIZE
        if exist("scpredref",'var')
            delete(scpredref)
            clear scpredref
        end
        if exist("qvlocgrad",'var')
            delete(qvlocgrad)
            clear qvlocgrad
        end
        if exist("qdiff",'var')
            delete(qdiff)
            clear qdiff
        end
        qdiff = quiver(refspots_grid(:,:,1),refspots_grid(:,:,2),diffvecs(:,:,1),diffvecs(:,:,2),'off','Color',clrs(3,:),"LineWidth",2);
        fplot(@(t) pradius*cos(t)+pcenter(1),@(t) pradius*sin(t)+pcenter(2),[-pi,pi],"Color",'r')
    end

    grid_zzdx = diffvecs(:,:,1);
    grid_zzdy = diffvecs(:,:,2);
    
elseif strcmp(MODE,"minimum")
    %% Minimum-distance spot matching
    % Practically almost equivalent to the classic search box method (see Apaolaza's thesis).

    if USEREF
        refspotsxy = mlcinpupilxy + refinpupil_dxdy;
    else
        refspotsxy = mlcinpupilxy;
    end

    %{
    % Visually check the MLCs and the reference spots
    figure;
    plot(mlcinpupilxy(:,1),mlcinpupilxy(:,2),"LineStyle","none","Marker","+")
    hold on
    plot(refspotsxy(:,1),refspotsxy(:,2),"LineStyle","none","Marker","+")
    axis equal
    %}

    % Calculate distances between each pair of test spots and ref points.
    % diffxy is (N_tests x N_refs x 2) matrix, Page 1 is about x, Page 2 is about y.
    diffxy(:,:,1) = spotsxy(:,1)-refspotsxy(:,1)';
    diffxy(:,:,2) = spotsxy(:,2)-refspotsxy(:,2)';
    % normxy is (N_tests x N_refs) matrix, [ir,ic] element indicates the distance from ic-th ref point to ir-th test spot.
    distxy = vecnorm(diffxy,2,3);
    % For each ref point (= column), find the linear index to the nearest spot (linear indice over entire normxy)
    [mindist,mindistidx] = min(distxy,[],1,"linear"); % Linear indice (indice over entire normxy)
    [~,mindistcolidx] = min(distxy,[],1); % Column-wise indice of minimums
    idx_mindist_valid = (mindist < sh_gridsize_pix/2);

    if length(unique(mindistcolidx(idx_mindist_valid))) == length(mindistcolidx(idx_mindist_valid))
        % No duplication = every ref point is paired to single test spot (its uniquely nearest spot)
    else
        % There is duplication = some ref points are paired to a single test spot
        warning('Erroneous spot pairing')
    end

    idx_testspots_notpaired = setdiff(1:size(spotsxy,1),mindistcolidx);
    if isempty(idx_testspots_notpaired)
        spotsxy_notpaired = [];
    else
        warning('There are test spots that are not paired.')
        spotsxy_notpaired = spotsxy(idx_testspots_notpaired,:); % For visualization part at the bottom of this code
    end
    miscorrspotsxy = spotsxy_notpaired;

    diffx = diffxy(:,:,1);
    diffy = diffxy(:,:,2);
    spotdispxy(1,:) = diffx(mindistidx); % This still includes pairs the displacement of which is more than half of microlens pitch (out of search box)
    spotdispxy(2,:) = diffy(mindistidx);
    spotdispxy_valid = spotdispxy(:,idx_mindist_valid); % For visualization part at the bottom of this code

    refspotsxy_valid = refspotsxy(idx_mindist_valid,:); % For visualization part at the bottom of this code
    mlcxy_valid = mlcinpupilxy(idx_mindist_valid,:); % For estimation of pupil size in MLA plane

    % Recover MLC rectangular grids.
    % Assume that the MLCs provided (mlcinpupilxy) shape a complete rectangle.
    % Spot displacements are defined over this grids; if no corresponding test spot for a grid (MLC/ref spot), NaN for that.
    [mlc_xx,mlc_yy] = meshgrid(...
        unique(mlcinpupilxy(:,1)),...
        unique(mlcinpupilxy(:,2)));

    mlcinpupilxy_colfirst = sortrows(mlcinpupilxy,[1,2]);
    assert(isequal(mlc_xx,reshape(mlcinpupilxy_colfirst(:,1),size(mlc_xx)))) % Does reshape work in this case?

    grid_zzdx = reshape(spotdispxy(1,:),size(mlc_xx));
    grid_zzdy = reshape(spotdispxy(2,:),size(mlc_yy)); % These two still include invalid pairs

    grid_zzdx(~idx_mindist_valid) = NaN;
    grid_zzdy(~idx_mindist_valid) = NaN; % Now they include only valid spot displacements

    grid_buff = reshape(idx_mindist_valid,size(mlc_xx)); % For compatibility. Not really in use.

    [mlcXYmin,mlcXYmax] = bounds(mlcxy_valid,1); % For visualization part at the bottom of this code: simple bounding box

    [pradius,pcenter] = populationPupilDiam(mlcxy_valid);

    if VISUALIZE
        figure("Units","pixels","Position",[300,120,900,800]);
        plot(refspotsxy(:,1),refspotsxy(:,2),"LineStyle","none","Marker","+","Color","k")
        hold on
        plot(spotsxy(:,1),spotsxy(:,2),"LineStyle","none","Marker","x","Color",[0.1,0.4,0.9],"LineWidth",2)
        quiver(refspotsxy(idx_mindist_valid,1),refspotsxy(idx_mindist_valid,2),spotdispxy(1,idx_mindist_valid)',spotdispxy(2,idx_mindist_valid)',"off","LineWidth",2);
        axis equal
        title("Test and reference spot sorting/pairing: minimum-distance")
    end

elseif strcmp(MODE,"searchbox")
    %% assign displacement values to the reshaped pupil grid

    spot_x_in_grid_hash=  round((spotsxy(:,1) - min(mlcinpupilxy(:,1)))/sh_gridsize_pix)+1;
    spot_y_in_grid_hash = round((spotsxy(:,2) - min(mlcinpupilxy(:,2)))/sh_gridsize_pix)+1;

    spot_in_grid_hash = [spot_x_in_grid_hash,spot_y_in_grid_hash]; % [col row]

    % re-order the cropped sub-regions

    % 2024-06-13 the commented code may exclude the last elements.
    % grid_x = min(lensarrinpupil_coord_arr_pix(:,1)):sh_gridsize_pix:max(lensarrinpupil_coord_arr_pix(:,1));
    % grid_y = min(lensarrinpupil_coord_arr_pix(:,2)):sh_gridsize_pix:max(lensarrinpupil_coord_arr_pix(:,2));

    grid_x = unique(mlcinpupilxy(:,1));
    grid_y = unique(mlcinpupilxy(:,2));

    [grid_xx,grid_yy] = meshgrid(grid_x,grid_y);

    if USEREF
        ref_zzdx = reshape(refinpupil_dxdy(:,1),size(grid_xx));
        ref_zzdy = reshape(refinpupil_dxdy(:,2),size(grid_xx));
    else
        ref_zzdx = zeros(size(grid_xx));
        ref_zzdy = zeros(size(grid_xx));
    end

    grid_zzdx = nan(size(grid_xx));
    grid_zzdy = grid_zzdx;
    grid_buff = zeros(size(grid_xx));  % record region with multiple values
    countfakespots = 0;

    miscorrspotsxy = [];

    for i = 1:size(spot_in_grid_hash,1)
        col = spot_in_grid_hash(i,1);
        row = spot_in_grid_hash(i,2);

        if col<1 || col> size(grid_xx,2) || row<1 || row> size(grid_xx,1)
            continue; % sometimes spot values are still outside pupil grids, don't konw why
        end

        if isnan(grid_zzdx(row,col)) && grid_buff(row,col) == 0
            grid_zzdx(row,col) = spotsxy(i,1) - grid_xx(row,col) - ref_zzdx(row,col) ;
            grid_zzdy(row,col) = spotsxy(i,2) - grid_yy(row,col) - ref_zzdy(row,col) ;
            grid_buff(row,col) = 1;
        elseif  grid_buff(row,col) ==1  % 1 means it already assigned one or more values
            countfakespots = countfakespots+1;
            grid_zzdx(row,col) = nan;   % remove assigned values
            grid_zzdy(row,col) = nan;
            miscorrspotsxy(countfakespots,:) = spotsxy(i,:);
        end
    end
    %% re-calculate pupil center and radius
    % {
    px_hash_range = [min(spot_in_grid_hash(:,1)),max(spot_in_grid_hash(:,1))];
    py_hash_range = [min(spot_in_grid_hash(:,2)),max(spot_in_grid_hash(:,2))];

    pcenter_hash = [mean(px_hash_range),mean(py_hash_range)];  % [col row]

    px = grid_xx(floor(pcenter_hash(2)),floor(pcenter_hash(1))) + sh_gridsize_pix* (pcenter_hash(1)-floor(pcenter_hash(1)));
    py = grid_yy(floor(pcenter_hash(2)),floor(pcenter_hash(1))) + sh_gridsize_pix* (pcenter_hash(2)-floor(pcenter_hash(2)));

    pcenter = [px,py];
    pradius = max(max(px_hash_range)-min(px_hash_range),max(py_hash_range)-min(py_hash_range))*sh_gridsize_pix/2;
    % pradius = max(sqrt((spot_in_grid_hash(:,1)-pcenter_hash(1)).^2 + (spot_in_grid_hash(:,2)-pcenter_hash(2)).^2))*sh_gridsize_pix;
    %}
else
    error("SHdisplacement: Check MODE. It must be chosen from ""searchbox"", ""minimum"", or ""zernike"".");
end

%% plot to varify
% figure;
% imagesc(zeros(2048));colormap gray;axis equal;hold on;
% plot(lensarrinpupil_coord_arr_pix(:,1),lensarrinpupil_coord_arr_pix(:,2),'+b'); hold on;
% 
% for ind_rect = 1:size(lensarrinpupil_coord_arr_pix,1)
%     pos = [lensarrinpupil_coord_arr_pix(ind_rect,1)-sh_gridsize_pix/2,...
%         lensarrinpupil_coord_arr_pix(ind_rect,2)-sh_gridsize_pix/2,...
%         sh_gridsize_pix,...
%         sh_gridsize_pix];
%     rectangle(Position=pos,EdgeColor='b'); hold on
% end
% % detected spots (insider pupil)
% plot(spot_coord_arr(:,1),spot_coord_arr(:,2),'xr'); hold on;
% text(spot_coord_arr(:,1),spot_coord_arr(:,2),num2str(spot_in_grid_hash)); hold on;
% plot(pcenter(1),pcenter(2),'or');hold on;
% viscircles(pcenter,pradius,LineStyle="--",Color='r');
% 

% Minimum-distance matching (Yuta) and the search box method (Frank's original)
%{
tmpfig = figure("Position",[1,100,1200,600]);
% fp = get(tmpfig,"Position");
% set(tmpfig,"Position",[fp(1),fp(2),1000,400])
tl = tiledlayout(1,2,"TileSpacing","compact");
nexttile;
quiver(refspotsxy_valid(:,1),refspotsxy_valid(:,2),spotdispxy_valid(1,:)',spotdispxy_valid(2,:)',"off","DisplayName","Paired spot displacements","LineWidth",2);
hold on 
plot(refspotsxy(~idx_mindist_valid,1),refspotsxy(~idx_mindist_valid,2),"LineStyle","none","Marker","x","DisplayName","MLCs missing pairing spot in search box","LineWidth",2)
if ~isempty(spotsxy_notpaired)
    plot(spotsxy_notpaired(:,1),spotsxy_notpaired(:,2),"LineStyle","none","Marker","*","DisplayName","Test spots not paired","LineWidth",2)
end
xline(mlcXYmin(1));
xline(mlcXYmax(1));
yline(mlcXYmin(2));
yline(mlcXYmax(2));
plot(refspotsxy_valid(intermlcdists_over95,1),refspotsxy_valid(intermlcdists_over95,2),"LineStyle","none","Marker","o")
plot(refspotsxy_valid(intermlcdists_over95_counterpart,1),refspotsxy_valid(intermlcdists_over95_counterpart,2),"LineStyle","none","Marker","o")

plot(pcenter_ests(:,1),pcenter_ests(:,2),"LineStyle","none","Marker","+","LineWidth",2,"DisplayName","Estimated centers from longest spot-to-spot distances")
plot(pcenter(1),pcenter(2),"LineStyle","none","Marker","+","LineWidth",3,"MarkerSize",10,"DisplayName","Average of the estimated center = final estimation")
viscircles(pcenter,pradius+(0.45/(5.5*1e-3)/2));
xlim(pcenter(1)+[-1,1]*1.2*pradius)
ylim(pcenter(2)+[-1,1]*1.2*pradius)
axis equal
title("Minimum-distance matching")
% legend show

%{
nexttile;
quiver(grid_xx+ref_zzdx,grid_yy+ref_zzdy,grid_zzdx,grid_zzdy,"off","DisplayName","Paired spot displacements","LineWidth",2);
hold on
plot(grid_xx(grid_buff ~= 1),grid_yy(grid_buff ~= 1),"LineStyle","none","Marker","x","DisplayName","MLCs missing pairing spot in search box","LineWidth",2)
% plot(miscorrspotsxy(:,1),miscorrspotsxy(:,2),"LineStyle","none","Marker","*","DisplayName","Test spots not paired","LineWidth",2)
% xlim(px+[-1,1]*1.2*pradius)
% ylim(py+[-1,1]*1.2*pradius)
axis equal
title("Search box method")
legend show
set(findobj(tmpfig,'Type','legend'),'Location','southoutside')
%}

%}

%% FUNCS
    function xy = grid2xyvector(xxyy)
        % xxyy must be (N_xdir) x (N_ydir) x 2 matrix (Page 1 = x, Page 2 = y) i.e. HS grid form. 
        % xy is (N_xdir x N_ydir) x 2 matrix. 
        xy = [reshape(xxyy(:,:,1),[],1),reshape(xxyy(:,:,2),[],1)];
    end
    % function xxyy = xyvector2grid(xy)
    %     % xy must be (N_xdir x N_ydir) x 2 matrix. 
    %     % xxyy is (N_xdir) x (N_ydir) x 2 matrix (Page 1 = x, Page 2 = y) i.e. HS grid form. 
    %     xxyy = reshape(xy,mlcNydir,mlcNxdir,2);
    % end
    function [spotxy_foreachref, refspots_ispaired] = minDistSpotPairing(testxy,refxy)
        % testxy, refxy must be Nx2 and Mx2. (N,M are the numbers of test/ref spots, respectively)
        % When N (test) <= M (ref), the function pairs the nearest ref spot to each of the tests. 
        % This case happens when pairing all tests and all refs at once (e.g. classic minimum-distance matching). 
        %
        % When N (test) > M (ref), the function pairs the nearest *test* spot to each of the refs. 
        % This case happens when finding the nearest tests to the predicted refs (out of fitted Zernike) in the next MLCs during Zernike sorting. 
        % In this case, the function returns just spotxy_foreachref, since all refs (hopefully) must be paired thus refspots_ispaired should be just ones. 
        %
        % refmask is optional, which masks (1 to pass) the refxys in the way ref_new = refxy(refmask,:) when pairing. 
        % All args must be in the unit of pixels. 
        %
        % spotxy_foreachref and refxy_rowfirst have the same size (Mx2). 
        % spotxy_foreachref has M rows, which are mapped to these in refxy_rowfirst; 
        % N out of M rows are valid (non-NaN), each of which contains spotxy of the nearest test spot. 

        MLPITCH_PX = 300 / 5.5;

        testxy_isvalid = ~isnan(testxy(:,1)); % testxy doesn't contain NaN only at the initial tentative minimum-distance pairing. 
        testxy_valid = testxy(testxy_isvalid,:);
        testrefdist = pdist2(testxy_valid,refxy); % Pair-wise distances between test spots (rows) and ref spots (columns)

        if size(testxy_valid,1) <= size(refxy,1) % If test spots are (equal to or) fewer than refs
            [mindists,nearestrefindice] = min(testrefdist,[],2); % Minimum distances *for each test spot* to the nearest ref spot
            nearestrefindice(mindists > MLPITCH_PX/2) = NaN;

            spotxy_foreachref = nan(size(refxy));
            spotxy_foreachref(nearestrefindice(~isnan(nearestrefindice)),:) = testxy_valid(~isnan(nearestrefindice),:); % Coords of test spots paired to each ref spot (row). If no test spot for that ref, NaN.
            refspots_ispaired = ~isnan(spotxy_foreachref(:,1)); % Should be directly obtained from nearestrefindice, but feeling lazy to think
        else
            [minref2testdist,nearesttestindice] = min(testrefdist,[],1); % Minimum distances *for each ref spot* to the nearest test spot
            if length(unique(nearesttestindice)) == length(nearesttestindice) % Different test spots are paired to the refs (no duplication of ref spots corresponded to a single test spot)
                spotxy_foreachref = testxy_valid(nearesttestindice,:);
                spotxy_foreachref(minref2testdist > (MLPITCH_PX/2),:) = NaN;
                refspots_ispaired = ones(size(refxy,1),1,'logical');
            else
                % There are cases that multiple refs "chose" a single test because of absence of a test around one (or more refs) for example at the edge of pupil. 
                % One way is to filter such pairing out based on spot distance (if > ML radius, that's miscorrespondence)
                % The other way is to pick the right pairing (only the proper ref for that test = the nearest one will survive). I will employ this. 
                spotxy_foreachref = testxy_valid(nearesttestindice,:); % This includes duplications. 
                spotxy_foreachref(minref2testdist > (MLPITCH_PX/2),:) = NaN; % Eliminate pairings that are out of the search boxes
                % [~,unqidx] = unique(nearesttestindice,'stable');
                % duplidx = setdiff(1:numel(nearesttestindice),unqidx); % Indice for the test spot indice (in nearesttestindice) that are paired by multiple refs, but includes duplication in it (if 3 refs paired to one test, that test appears twice here)
                % dupl_nearesttestindice = nearesttestindice;
                % dupl_nearesttestindice(unqidx) = []; % Eliminate unique elements (including the first appearance of duplicating element)
                % dupl_nearesttestindice = unique(dupl_nearesttestindice,'stable'); % List the indice that appears twice or more (with no duplication in this)
                [gcounts,uniq_nearesttestindice] = groupcounts(nearesttestindice');
                dupl_nearesttestindice = uniq_nearesttestindice(gcounts > 1)';
                spotxy_foreachref(ismember(nearesttestindice,dupl_nearesttestindice),:) = NaN; % Remove correspondence for refs with duplication pairing
                for thistestidx = dupl_nearesttestindice
                    nearesttestindice_thisdupl = (nearesttestindice == thistestidx); % Note that thisduplidx is a scalar so I have to do this like a stupid
                    competingdists = minref2testdist(nearesttestindice_thisdupl); % Competing pairs: pick distances for each pair
                    [mincompetingdist,minidx_competingdists] = min(competingdists); % Find which distance is the shortest
                    if mincompetingdist <= (MLPITCH_PX / 2) % Only when the nearest test spot is in the search box
                        minrefidx_nearesttestindice = feval(@(x) x(minidx_competingdists),find(nearesttestindice_thisdupl));
                        spotxy_foreachref(minrefidx_nearesttestindice,:) = testxy_valid(nearesttestindice(minrefidx_nearesttestindice),:);
                    end
                end
            end
        end
    end

    function [radius,center,mlcpairs_omitted] = populationPupilDiam(mlcvalid,OMITLONGEST)
        % Population-based pupil size (diameter) and center estimation
        % 
        % mlcvalid must be Kx2 matrix, containing x and y coords in 1st and 2nd cols, respectively. 
        % mlcvalid is coords of MLCs that are (tentatively) paired to test spots
        % 
        % The MLC pairs with up to the N longest distances will be ignored for robustness.

        if nargin < 2
            OMITLONGEST = [];
        end
        if isempty(OMITLONGEST)
            OMITLONGEST = 0;
        end
        mlcpairs_omitted = [];

        % mlc_valid_diffs(:,:,1) = mlcxy_valid(:,1) - mlcxy_valid(:,1)'; % X-coordinate difference of all pairs of valid MLCs.
        % mlc_valid_diffs(:,:,2) = mlcxy_valid(:,2) - mlcxy_valid(:,2)'; % Y-coordinate difference of all pairs of valid MLCs.
        % mlc_valid_norm = tril(vecnorm(mlc_valid_diffs,2,3)); % Remove redundant (symmetric) portion of the matrix of the 2-norms (distances) of all MLC pairs

        mlc_selfdists = tril(pdist2(mlcvalid,mlcvalid)); % Distances between all pairs of MLCs
        [maxmlcdist,maxmlcdistcolidx] = max(mlc_selfdists,[],1); % Longest spot-to-spot distance for each valid MLC (including ones inside the pupil area). 
        mlc_max_counterparts = mlcvalid(maxmlcdistcolidx,:);

        if OMITLONGEST > 0
            % Remove the pairs with up to the N-th longest distances for robustness (sometimes a corneal reflection detected as a 'spot' has the longest distance, which confuses the pupil size)
            % [~,sortidxmaxmlcdist] = sort(maxmlcdist,'descend');
            % longestNidx = ismember(sortidxmaxmlcdist,1:OMITLONGEST);
            [~,maxmaxidx] = max(maxmlcdist);
            mlcpairs_omitted(:,:,1) = mlcvalid(maxmaxidx,:);
            mlcpairs_omitted(:,:,2) = mlc_max_counterparts(maxmaxidx,:);

            mlc_expt_longestNpairs = mlcvalid;
            mlc_expt_longestNpairs([maxmaxidx,maxmlcdistcolidx(maxmaxidx)],:) = []; % Exclude the pair of the spots that give the longest distance between. 
            [radius,center,mlcpair_omit_child] = populationPupilDiam(mlc_expt_longestNpairs,OMITLONGEST - 1); % sortidxmaxmlcdist(~longestNidx) は実質mlcvalid(~longestNidx)と変わらないが、最大の距離のスポットを除いたうちスポット間距離でソートされた順になっている
            mlcpairs_omitted = cat(1,mlcpairs_omitted,mlcpair_omit_child);
        else
            % All MLCs' positions are taken into account. Assumes no noise (no erroneous spot e.g. corneal reflection ghost). 
            % 
            % With the grid interval p and circle diameter D, the ratio of the number of the spots on the circumference to total number of spots on and inside the circle is 4*p/D.
            % Assuming a complete circular area, suppose the total spot number is N and interval p, the estimated spot number ratio of circumference to the total on and inside is 2*sqrt(pi/N). (Where's p?)
            % However, heuristically I just use top 5% of MLC-to-MLC distances, assuming that they represent the diameter.
            idx_maxmlcdist_longests = (maxmlcdist >= prctile(maxmlcdist,98));

            avgmaxmlcdists = mean(maxmlcdist(idx_maxmlcdist_longests)); % Hopefully represent the diameter

            mlcs_circumf(:,:,1) = mlcvalid(idx_maxmlcdist_longests,:); % Endpoints of pairs of MLCs that gives mostly largest inter-MLC distances (one sides)
            mlcs_circumf(:,:,2) = mlc_max_counterparts(idx_maxmlcdist_longests,:); % The other endpoints of MLCs that gives mostly largest inter-MLC distances (the other sides)
            centers_estimate = mean(mlcs_circumf,3); % Midpoints of the pairs above
            center = mean(centers_estimate,1); % Averaged position of the midpoints
            radius = avgmaxmlcdists / 2;
        end

        %{
        mlcvalid_exptlongest = mlcvalid;
        mlcvalid_exptlongest(longestNidx,:) = [];
        maxmlcdist_exptlongest = maxmlcdist;
        maxmlcdist_exptlongest(longestNidx) = [];
        mlc_max_counterparts_exptlongest = mlc_max_counterparts;
        mlc_max_counterparts_exptlongest(longestNidx,:) = [];

        idx_mlcdists_top98_exptlongest = (maxmlcdist_exptlongest >= prctile(maxmlcdist_exptlongest,98));
        % mlcdists_top98_counterpart = maxmlcdistcolidx(idx_mlcdists_top98_exptlongest);
        mlc_counterpart_exptlongest = mlc_max_counterparts_exptlongest(idx_mlcdists_top98_exptlongest,:);

        avgmaxmlcdists = mean(maxmlcdist(idx_mlcdists_top98_exptlongest)); % Hopefully represent the diameter

        mlcs_circumf(:,:,1) = mlcvalid_exptlongest(idx_mlcdists_top98_exptlongest,:); % Endpoints of pairs of MLCs that gives mostly largest inter-MLC distances (one sides)
        mlcs_circumf(:,:,2) = mlc_counterpart_exptlongest; % The other endpoints of MLCs that gives mostly largest inter-MLC distances (the other sides)
        centers_estimate = mean(mlcs_circumf,3); % Midpoints of the pairs above
        center = mean(centers_estimate,1); % Averaged position of the midpoints
        radius = avgmaxmlcdists / 2;
        %}
    end

end