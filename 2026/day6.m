clc; clearvars;
% Advent of code 2026 - day 6 - part 1+2
% Open file and take needed data
file_id = fopen("day6.dat");
data = textscan(file_id,strcat('%f %f %f %f %f %f %f %f %f %f'), ...
    'delimiter',',-','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);

% Make single connections out of the input
connections = []; 
tmp = data{1,1};
for i = 2:size(data,2)
    tmp2 = data{1,i};
    for j = 1:size(tmp2,1)
        if (~isnan(tmp2(j)))
            connections(end+1,1:2) = [tmp(j),tmp2(j)];
        end
    end
end
connections = sortrows(connections,[1,2]);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to find the center wire.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Let's try our own solution - Breadth-first search
% Build adjacency matrix
x = min(min(connections));
y = max(max(connections));
A = zeros(y-x,y-x);
for i = 1:size(connections,1)
    A(connections(i,1),connections(i,2)) = 1;
end
% Make it bidirectional, otherwise our solution is messed up
A = A + A';  

% Now I need to get the distances from all other nodes
dists = inf(y,y);
dists = GetDist(dists,A,y);

% Eccentricity of each node (max distance to any other node)
% - Without not connected ones - remove inf
dists(isinf(dists)) = NaN;  
E = max(dists,[],2);
% Exclude zeros from E to avoid non-connected ones again
E(E == 0) = NaN;
% Minimum radius 
r = min(E);
% Center is the one with the minimum radius
n_center = find(E == r);
% Which is also the result
result1 = n_center;

fprintf('%10f',result1)
fprintf('\n')
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - We need to add coordinates to the whole grid.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Add coordinates to lights 1,2, and 3
coordinates(1:3,1:2) = [47,30;29,59;56,35];
% coordinates(1:3,1:2) = [11,20;10,22;12,20];
n_desired = 2026;
% n_desired = 7;

% We need to construct the whole grid from this
IDs = 1:y;
% Let's start by finding corners
corners = IDs(sum(A(:,:))==2);
% To build a square we need to find two with the same distance to the first
d = dists(corners(1),corners(2:4));
% Get distances from point 1,2, and 3, where we know the positions to those
% corners
d1 = dists(1,corners);
d2 = dists(2,corners);
d3 = dists(3,corners);
% Now we need to provide coordinates that fulfill all the three coordinates
% Brute force to try each x-y combination that equals the distance
% We can go in four different possible directions -x+y, -x-y, +x-y, +x+y
finished = 0;
for i = [1 -1]
    for j = [1 -1]
        for ix = 0:d1(1)
            iy = d1(1)-ix;
            % Get coordinates of first corner
            coordinates(corners(1),:) = coordinates(1,:) + [i*ix,j*iy];
            % Once we have that, we have four options of where the other
            % corner can be - up left, up right, down left, down right
            for iOpt = 1:4
                % Opposite corner of the first
                if (iOpt==1)
                    s1 = 1; s2 = 1;
                elseif (iOpt==2)
                    s1 = 1; s2 = -1;
                elseif (iOpt==3)
                    s1 = -1; s2 = -1;
                else
                    s1 = -1; s2 = 1;
                end
                [~,idx] = max(d);
                coordinates(corners(idx+1),:) = coordinates(corners(1),:) ...
                    + [s1*max(d)/2, s2*max(d)/2];
                % Depending on that we can put the other two corners
                % Again there are two options
                idx2 = find(d==min(d));
                tmp_c = corners(idx2+1);
                % Find where we have to put them
                x2 = coordinates(corners(idx+1),1);  
                y2 = coordinates(corners(1),2);
                x3 = coordinates(corners(1),1);      
                y3 = coordinates(corners(idx+1),2);
                for iOpt2 = 1:2
                    % First option
                    if (iOpt2 == 1)
                        coordinates(tmp_c(1),:) = [x2,y2];
                        coordinates(tmp_c(2),:) = [x3,y3];
                        % Second option
                    else
                        coordinates(tmp_c(2),:) = [x2,y2];
                        coordinates(tmp_c(1),:) = [x3,y3];
                    end
                    % For each option we need to check if all the
                    % conditions are correct - distances to points 1, 2
                    % and 3 must be correct as well
                    if(d1(1)==(abs(coordinates(1,1)- ...
                        coordinates(corners(1),1))+ ...
                        abs(coordinates(1,2)- ...
                        coordinates(corners(1),2))) ...
                        && ...
                        d1(2)==(abs(coordinates(1,1)- ...
                        coordinates(corners(2),1))+ ...
                        abs(coordinates(1,2)- ...
                        coordinates(corners(2),2))) ...
                        && ...
                        d1(3)==(abs(coordinates(1,1)- ...
                        coordinates(corners(3),1))+ ...
                        abs(coordinates(1,2)- ...
                        coordinates(corners(3),2))) ...
                        && ...
                        d1(4)==(abs(coordinates(1,1)- ...
                        coordinates(corners(4),1))+ ...
                        abs(coordinates(1,2)- ...
                        coordinates(corners(4),2)))) 
                        if(d2(1)==(abs(coordinates(2,1)- ...
                                coordinates(corners(1),1))+ ...
                                abs(coordinates(2,2)- ...
                                coordinates(corners(1),2))) ...
                                && ...
                                d2(2)==(abs(coordinates(2,1)- ...
                                coordinates(corners(2),1))+ ...
                                abs(coordinates(2,2)- ...
                                coordinates(corners(2),2))) ...
                                && ...
                                d2(3)==(abs(coordinates(2,1)- ...
                                coordinates(corners(3),1))+ ...
                                abs(coordinates(2,2)- ...
                                coordinates(corners(3),2))) ...
                                && ...
                                d2(4)==(abs(coordinates(2,1)- ...
                                coordinates(corners(4),1))+ ...
                                abs(coordinates(2,2)- ...
                                coordinates(corners(4),2))))
                            % First one fits - check second one
                            if(d3(1)==(abs(coordinates(3,1)- ...
                                coordinates(corners(1),1))+ ...
                                abs(coordinates(3,2)- ...
                                coordinates(corners(1),2))) ...
                                && ...
                                d3(2)==(abs(coordinates(3,1)- ...
                                coordinates(corners(2),1))+ ...
                                abs(coordinates(3,2)- ...
                                coordinates(corners(2),2))) ...
                                && ...
                                d3(3)==(abs(coordinates(3,1)- ...
                                coordinates(corners(3),1))+ ...
                                abs(coordinates(3,2)- ...
                                coordinates(corners(3),2))) ...
                                && ...
                                d3(4)==(abs(coordinates(3,1)- ...
                                coordinates(corners(4),1))+ ...
                                abs(coordinates(3,2)- ...
                                coordinates(corners(4),2))))
                                % Found a solution
                                finished = 1;
                            end
                        end
                    end
                    if(finished==1)
                        break
                    end
                end
                if(finished==1)
                    break
                end
            end
            if(finished==1)
                break
            end
        end
        if(finished==1)
            break
        end
    end
    if(finished==1)
        break
    end
end

% We got the correct orientation - now we need the position of 2026
% Check which corner the top left one is
xmin = min(coordinates(corners,1));  
xmax = max(coordinates(corners,1));
ymax = max(coordinates(corners,2));

c_tl = find(coordinates(corners,1) == xmin & coordinates(corners,2) == ymax);
c_tr = find(coordinates(corners,1) == xmax & coordinates(corners,2) == ymax);

dd_corners = dists(n_desired,corners);

% Now we can derive the final location
px = (xmin + xmax + dd_corners(c_tl) - dd_corners(c_tr)) / 2;
py = ymax - (dd_corners(c_tl) - (px - xmin));

fprintf('%d,%d',px,py)
fprintf('\n')
toc


% Function to find distances from each node to the others
function dists = GetDist(dists,A,n)

    IDs = 1:n;

    % Do for each node
    for n_start = 1:n
        % Create todo for breadth-first search
        todo = n_start;
        visited = false(1,n);
        visited(n_start) = true;
        dists(n_start,n_start) = 0;
        
        % Go into BFS
        while ~isempty(todo)
            % Current node
            n_current = todo(1);
            % Find direct neighbors
            neighbors = IDs(A(n_current,:)>0);
            % Process them
            for n_next = neighbors
                % We can skip if we visited the node already
                if ~visited(n_next)
                    % Get distance, mark visited, and add to todo
                    dists(n_start,n_next) = dists(n_start,n_current)+1;
                    visited(n_next) = true;
                    todo(end+1) = n_next;
                end
            end
            % Remove from todo
            todo(1) = [];
        end
    end
end