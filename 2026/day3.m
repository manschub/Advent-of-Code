clc; clearvars;
% Advent of code 2026 - day 3 - part 1+2
% Open file and take needed data
file_id = fopen("day3.dat");
data = textscan(file_id,strcat('%s'),'delimiter',', ','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);

% Rearrange data
map = '';
for i = 1:size(data{1,1},1)
    map(i,:) = data{1,1}{i,1};
end

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to count the number of squares existing in the map.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% We need 4 trees placed in a way to construct a square, i.e., the four
% trees construct two equal-sized sides of a rectangle
result1 = 0;

% Let's try it row-wise - we check each distances between trees on one row
% and if we find fitting trees, we have a square
for iRow = 1:size(map,2)
    % Now we get the tree positions in that row
    [~,cTree] = find(map(iRow,:)=='#');
    % Now for each tree (besides the last one), we check the distances to
    % neighboring trees and see if trees exist on the according rows below
    if (length(cTree)>=2)
        % If we don't have at least 2 trees in that row we cannot form a
        % square
        dist = 0;
        for iCol = 1:length(cTree)-1
            for jCol = iCol+1:length(cTree)
                % Get the distance between neighboring trees
                dist = cTree(jCol)-cTree(iCol);
                % Now check if there are trees at rows below that fit
                if ((iRow+dist)<=size(map,1))
                    % Only if we have enough space still on the map
                    if (map(iRow+dist,cTree(iCol))=='#' && ...
                            map(iRow+dist,cTree(jCol))=='#')
                        % We have a square
                        result1 = result1 + 1;
                    end
                end
            end
        end
    end
end

fprintf('%10f',result1)
fprintf('\n')
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - Now we need to find rotated squares as well. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Initialize
result2 = 0;

% Now we have to take all positions into account and cannot do it row-wise
% Get all positions
[rTree,cTree] = find(map(:,:)=='#');
posTree = [rTree,cTree];
posTree = sortrows(posTree,1);

% Let's get the distance to all other trees for each tree
while (size(posTree,1)>=4)
    dist = (posTree(:,1)-posTree(1,1)).^2 + ...
        (posTree(:,2)-posTree(1,2)).^2;
    % For all pairs of equal distances we would need a fitting fourth one
    % We assume the starting tree is always the top left corner and the
    % missing fourth one is the bottom right one
    % Unique distances
    dist_unique = unique(dist);
    % Logical indexing
    occDist = zeros(length(dist_unique),1);
    for iDist = 1:length(dist_unique)
        occDist(iDist) = sum(dist==dist_unique(iDist));
    end
    % Go through occurences and check for all with more than 1 occurence
    for j = 1:length(dist_unique)
        if(occDist(j)>1)
            posTree_tmp = posTree(dist==dist_unique(j),:);
            % Go through all pairings
            for k = 1:size(posTree_tmp,1)-1
                for l = k+1:size(posTree_tmp,1)
                    % AB = B-A
                    AB = posTree_tmp(l,:)-posTree_tmp(k,:);
                    % AP = P-A
                    AP = posTree(1,:)-posTree_tmp(k,:);
                    % Q = A + (dot(AP, AB) / dot(AB, AB)) * AB;
                    Q = posTree_tmp(k,:) + (dot(AP,AB)/dot(AB,AB)) * AB;
                    % P_mirrored = 2 * Q - P;
                    P_mirrored = 2*Q-posTree(1,:);
                    % If P_mirrored exists, we have a square
                    % Check first if we have a proper point
                    if ((mod(P_mirrored(1),1)~=0 && ...
                            mod(P_mirrored(2),1)~=0) ...
                            || P_mirrored(1,1)>size(map,1) ...
                            || P_mirrored(1,2)>size(map,2)...
                            || P_mirrored(1,1)<1 ...
                            || P_mirrored(1,2)<1)
                        continue
                    end
                    % Check if it actually is a square
                    % Get the distances
                    dist1 = (posTree(1,1)-posTree_tmp(l,1))^2 ...
                        + (posTree(1,2)-posTree_tmp(l,2))^2;
                    dist2 = (posTree_tmp(l,1)-P_mirrored(1,1))^2 ...
                        + (posTree_tmp(l,2)-P_mirrored(1,2))^2;
                    dist3 = (posTree_tmp(k,1)-P_mirrored(1,1))^2 ...
                        + (posTree_tmp(k,2)-P_mirrored(1,2))^2;
                    dist4 = (posTree_tmp(k,1)-posTree(1,1))^2 ...
                        + (posTree_tmp(k,2)-posTree(1,2))^2;
                    dist5 = (posTree(1,1)-P_mirrored(1,1))^2 ...
                        + (posTree(1,2)-P_mirrored(1,2))^2;
                    dist6 = (posTree_tmp(k,1)-posTree_tmp(l,1))^2 ...
                        + (posTree_tmp(k,2)-posTree_tmp(l,2))^2;
                    if (dist1==dist2 && dist1==dist3 && dist1==dist4 ...
                            && dist5 == dist6)
                    else
                        continue
                    end
                    if (map(P_mirrored(1,1),P_mirrored(1,2))=='#')
                        result2 = result2 + 1;
                        % map_tmp = map;
                        % map_tmp(P_mirrored(1,1),P_mirrored(1,2))='4';
                        % map_tmp(posTree(1,1),posTree(1,2))='1';
                        % map_tmp(posTree_tmp(l,1),posTree_tmp(l,2))='2';
                        % map_tmp(posTree_tmp(k,1),posTree_tmp(k,2))='3'
                    end
                end
            end
        end
    end
    posTree(1,:)=[];
end

fprintf('%10f',result2)
fprintf('\n')
toc
