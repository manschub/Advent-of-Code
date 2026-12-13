clc; clearvars;
% Advent of code 2026 - day 10 - part 1+2
% Open file and take needed data
file_id = fopen("day10.dat");
data = textscan(file_id,strcat('%s'), ...
    'delimiter','!','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);
% Get maps
data = data{1,1};
map(1,:) = data{1,1};
iMap = 1;
% Get seed, password start and length
for i = 2:size(data,1)
    % We need to store the different regions separately
    if ((length(data{i,1}(:))~=length(data{i-1,1}(:))) ...
            || (all(data{i,1}(:)=='#') && all(data{i-1,1}(:)=='#')))
        all_map{iMap,1} = map;
        iMap = iMap+1;
        map = '';
        map(1,:) = data{i,1};
    else
        map(end+1,:) = data{i,1};
    end
end
% Add the last one
all_map{iMap,1} = map;
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to bring robots on their shortest path to their shelter.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

result1 = 1;
% Go through each region
for i = 1:size(all_map,1)
    % We do BFS
    [lowest] = RobotToShelterBFS(all_map{i,1});
    result1 = result1*sum(lowest);
end

fprintf('%10f\n',result1)
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - Now we need to do it in broadcast mode. 
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

result2 = 1;
% Go through each region
for i = 1:size(all_map,1)
    % We do BFS
    [lowest] = RobotToShelterBFS2(all_map{i,1});
    result2 = result2*sum(lowest);
end

fprintf('%10f\n',result2)
toc


% BFS function to find shortest paths from robot to shelter
function [lowest] = RobotToShelterBFS(map)
    
    % Find robots
    [r_R,c_R] = find(map=='@');
    % Find shelters
    [r_S,c_S] = find(map=='S');
    % We need a todo list per robot
    % [row, col, direction, steps]
    nR = numel(r_R);
    todo = cell(nR, 1);
    for i = 1:nR
        todo{i} = [r_R(i), c_R(i), 0, 0];
    end

    % Go through BFS loop - since we according to the rules freely choose
    % which robot to move when, we don't need to worry about collisions at
    % all (maybe part 2). We can just do the BFS for each robot and 
    % find the shortest path to each shelter.
    % Initialize 
    lowest = inf(nR,1);
    % Robot loop outside
    % Each robot can only reach one shelter with the given input
    for iR = 1:nR
        while ~isempty(todo{iR})
            % Get current todo
            cur = todo{iR}(1,:);
            todo{iR}(1, :) = [];
            % Always take the first todo and check if we reached a shelter
            if cur(3) ~= 0
                if (cur(1,3)==1) 
                    r_tmp = cur(1,1)+1;
                    c_tmp = cur(1,2);
                elseif (cur(1,3)==2)
                    r_tmp = cur(1,1);
                    c_tmp = cur(1,2)-1;
                elseif (cur(1,3)==3)
                    r_tmp = cur(1,1)-1;
                    c_tmp = cur(1,2);
                else
                    r_tmp = cur(1,1);
                    c_tmp = cur(1,2)-1;
                end
                if map(r_tmp, c_tmp) == '@' 
                    map(r_tmp, c_tmp) = '.';
                end
            end
            map(cur(1,1),cur(1,2)) = '@';
            if (ismember(cur(1,1),r_S) && ismember(cur(1,2),c_S))
                % Check if our robot is in her shelter
                lowest(iR) = cur(1,4);
                % We are done
                break
            else
                % We continue
                % Check all possible moves
                % Up if we didn't just come from there and it is a '.'
                if (cur(1,3)~=3 && any(map(cur(1,1)-1,cur(1,2))==['.','S']))
                    % Set todo
                    todo{iR}(end+1,:) = [cur(1,1)-1,cur(1,2), ...
                        1,cur(1,4)+1];
                end
                % Right if we didn't just come from there and it is a '.'
                if (cur(1,3)~=4 && any(map(cur(1,1),cur(1,2)+1)==['.','S']))
                    % Set todo
                    todo{iR}(end+1,:) = [cur(1,1),cur(1,2)+1, ...
                        2,cur(1,4)+1];
                end
                % Down if we didn't just come from there and it is a '.'
                if (cur(1,3)~=1 && any(map(cur(1,1)+1,cur(1,2))==['.','S']))
                    % Set todo
                    todo{iR}(end+1,:) = [cur(1,1)+1,cur(1,2), ...
                        3,cur(1,4)+1];
                end
                % Left if we didn't just come from there and it is a '.'
                if (cur(1,3)~=2 && any(map(cur(1,1),cur(1,2)-1)==['.','S']))
                    % Set todo
                    todo{iR}(end+1,:) = [cur(1,1),cur(1,2)-1, ...
                        4,cur(1,4)+1];
                end
            end
        end
    end
end

% BFS function to find shortest paths from robot to shelter for part 2
% where all robots have to do the same move
function [lowest] = RobotToShelterBFS2(map)

    % Work with 1-dimensional indices
    % Find robots
    startIdx = find(map=='@');
    nR = numel(startIdx);
    % Find shelters
    shelter = find(map=='S');
    % Robots are tracked in pos; the map should only show walls and floor, 
    % and shelter 
    map(map == '@') = '.';

    % 1-D offsets for steps: up, right, down, left
    H = size(map,1);

    % We need to precompute pair-wise for each starting position 
    % to get a lower bound for the distance from each tile
    walkable = find(map=='.' | map=='S');
    nW = numel(walkable);
    cellId = zeros(size(map));
    cellId(walkable) = 1:nW;

    % Next(m,a) = tile where we end up after move m from cell a 
    % (stay if blocked)
    step = [-1, H, 1, -H];        % up, right, down, left
    Next = zeros(4, nW);
    for m = 1:4
        nxt = walkable + step(m);
        ok  = cellId(nxt) > 0;
        Next(m,:)  = 1:nW;
        Next(m,ok) = cellId(nxt(ok));
    end

    % D(a,b) = fewest moves to get robots at a and b onto shelters together
    isS = map(walkable) == 'S';
    Dist = inf(nW);
    Dist(isS, isS) = 0;
    while true
        Dn = Dist;
        for m = 1:4
            Dn = min(Dn, 1 + Dist(Next(m,:), Next(m,:)));
        end
        if isequal(Dn, Dist), break; end
        Dist = Dn;
    end

    % IDs we precomputed
    ids = cellId(startIdx);
    % Lower bound
    L = max(max(Dist(ids, ids))); 

    while isfinite(L)
        % Prepare a visited hashmap    
        % Only states that are actually reached get stored
        seen = dictionary(string.empty, logical.empty);
        startIdx = sort(startIdx(:).');
        seen(char(startIdx)) = true;
        % Start position
        todo = [startIdx, 0];
        nextL = inf; 
        % Robot loop outside
        % Each robot can only reach one shelter with the given input
        while (~isempty(todo))
            % Get current todo, which has to be applied to each robot
            cur = todo(1,:);
            todo(1,:) = [];
            % Current position and steps
            pos = cur(1:end-1);
            steps = cur(end);            
            % We are done if all robots are in shelter
            if (all(ismember(pos, shelter)))
                lowest = steps;
                return
            end
            % Go through all 4 possible moves
            for iMove = 1:4
                % Go through robots
                newPos = pos;
                for iR = 1:nR
                    % Check if each move is possible
                    % Up
                    if (iMove==1 && any(map(pos(iR)-1)==['.','S']))
                        newPos(iR) = pos(iR)-1;
                    end
                    % Right
                    if (iMove==2 && any(map(pos(iR)+H)==['.','S']))
                        newPos(iR) = pos(iR)+H;
                    end
                    % Down
                    if (iMove==3 && any(map(pos(iR)+1)==['.','S']))
                        newPos(iR) = pos(iR)+1;
                    end
                    % Left
                    if (iMove==4 && any(map(pos(iR)-H)==['.','S']))
                        newPos(iR) = pos(iR)-H;
                    end
                end
                % Lower bound check
                ids = cellId(newPos);
                f = steps + 1 + max(max(Dist(ids, ids)));
                if (f > L)
                    nextL = min(nextL, f);
                    continue
                end
                % Save this direction's result
                newPos = sort(newPos);
                key = char(newPos);                  
                if (~isKey(seen, key))
                    seen(key) = true;
                    todo(end+1, :) = [newPos, steps + 1];
                end
            end
        end
        L = nextL;
    end
    lowest = inf;
end