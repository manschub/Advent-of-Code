clc; clearvars;
% Advent of code 2026 - day 12 - part 1
% Open file and take needed data
file_id = fopen("day12.dat");
data = textscan(file_id,strcat('%s'), ...
    'delimiter','!','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);
% Reduce data structure
data = data{1,1};

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to find a shortest path again, but in a weird space.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% First we need to handle the input
% Go through data
rooms = ''; iRoom = 0;
for i = 1:size(data,1)
    line = data{i,1};
    if startsWith(line,'Room')
        % New room
        iRoom = iRoom+1;
        rooms(end+1,1) = line(7);
        deployment{iRoom,1} = '';
        map{iRoom,1} = '';
    elseif any(ismember(line,'#.'))
        % We have a map
        map{iRoom,1}(end+1,:) = line;
    else
        % We have the deployment
        deployment{iRoom,1}(end+1,:) = line;
    end
end

% We have to do 1 recursive deployment
% We have to perform 8 recursive expansions
% We have to deploy the final room T in mundane mode

% 1. Get the shortest path for each direction of every single room's map
% Do that for each room left to right, left to up, left to down, 
% up to down, up to right, down to right
% Sides: 1 = Left, 2 = Up, 3 = Right, 4 = Down
% Rows:  LR;  LU;  LD;  UD;  UR;  DR
pairs = [1 3; 1 2; 1 4; 2 4; 2 3; 4 3];
lowest_singleRoom = Inf(size(pairs,1),iRoom);
for i = 1:iRoom
    m = map{i,1};
    [H,W] = size(m);
    % One door per side, as [row, col]
    doors = [find(m(:,1)=='.'),   1; ...
             1,                   find(m(1,:)=='.'); ...
             find(m(:,end)=='.'), W; ...
             H,                   find(m(end,:)=='.')];
    % Now go through all directions
    for p = 1:size(pairs,1)
        lowest_singleRoom(p,i) = BFSRoom(m,doors(pairs(p,1),:), ...
            doors(pairs(p,2),:));
    end
end

% Now do BFS for all expansions: 0,1,2,3,4,5,6,7,8
lowestExp = cell(9,1);
lowestExp(:) = {Inf(size(pairs,1),iRoom)};
for iExp = 0:8
    for i = 1:iRoom
        d = deployment{i,1};
        [H,W] = size(d);
        % All candidate cells per side, each as an N-by-2 list of [row, col]
        doors = {[(1:H)',      ones(H,1)]; ...    % 1 = Left
                 [ones(W,1),   (1:W)'   ]; ...    % 2 = Up
                 [(1:H)',      W*ones(H,1)]; ...  % 3 = Right
                 [H*ones(W,1), (1:W)'   ]};       % 4 = Down
        % Now go through all directions
        for p = 1:size(pairs,1)
            if (iExp==0)
                lowestInp = lowest_singleRoom;
            else
                lowestInp = lowestExp{iExp,1};
            end
            lowestExp{iExp+1,1}(p,i) = BFSExpand(rooms,d,lowestInp, ...
                doors{pairs(p,1)},doors{pairs(p,2)},pairs(p,2));
        end
    end
end

% Result is the Left to Right entry of the last lowestExp for room T
idx = find(rooms=='T');
result1 = lowestExp{9,1}(1,idx);

fprintf('%10f\n',result1)
toc

% BFS on room level not map level
% We do have the lowest rooms with rooms in columns and the rows
% representing LR, LU, LD, UD, UR, DR
function [lowest] = BFSExpand(rooms,dep,low_room,start,finish,sideOut)

    % Initialization
    [H,W] = size(dep);
    % Put start nodes into todo
    % Prepare starting nodes
    todo(:,1:2) = start(:,1:2); todo(:,3) = 0; todo(:,4) = 0;
    if (all(todo(:,2)==1))
        todo(:,3) = 2;
    elseif (all(todo(:,1)==1))
        todo(:,3) = 3;
    elseif (all(todo(:,2)==W))
        todo(:,3) = 4;
    else 
        todo(:,3) = 1;
    end

    seen = dictionary(string.empty, double.empty);
    for i = 1:size(todo,1)
        seen(char(todo(i,1:3))) = 0;
    end

    lowest = inf;
    % Side we entered through, from direction 1=Up, 2=Right, 3=Down, 4=Left
    entrySide = [4 1 2 3];
    % Row in low_room for (sideIn,sideOut), sides 1=L, 2=U, 3=R, 4=D
    rowOf = [0 2 1 3; 2 0 5 4; 1 5 0 6; 3 4 6 0];

    % BFS
    while (~isempty(todo))
        cur = todo(1,:);
        todo(1,:) = [];
        tmp = [];
        % Find the current room
        idxR = find(rooms==dep(cur(1,1),cur(1,2)));
        % Can we leave through the wanted side from here?
        sideIn = entrySide(cur(1,3));
        if (sideIn~=sideOut && ismember(cur(1,1:2),finish,'rows'))
            lowest = min(lowest, cur(1,4)+ ...
                low_room(rowOf(sideIn,sideOut),idxR));
        end
        % Here we need to see which room we have at the current location
        % and see from low_room, where we can go with what cost
        % We can do all ways that are not infinite
        % If we come from left we can try R, U, D
        if (cur(1,3)==2)
            % LR
            if (cur(1,2)<W && ~isinf(low_room(1,idxR)))
                tmp(end+1,:) = [cur(1,1),cur(1,2)+1,2,cur(1,4)+ ...
                    low_room(1,idxR)+1];
            end
            % LU
            if (cur(1,1)>1 && ~isinf(low_room(2,idxR)))
                tmp(end+1,:) = [cur(1,1)-1,cur(1,2),1,cur(1,4)+ ...
                    low_room(2,idxR)+1];
            end
            % LD
            if (cur(1,1)<H && ~isinf(low_room(3,idxR)))
                tmp(end+1,:) = [cur(1,1)+1,cur(1,2),3,cur(1,4)+ ...
                    low_room(3,idxR)+1];
            end
        end
        % If we come from up we can try D, R, L
        if (cur(1,3)==3)
            % UD
            if (cur(1,1)<H && ~isinf(low_room(4,idxR)))
                tmp(end+1,:) = [cur(1,1)+1,cur(1,2),3,cur(1,4)+ ...
                    low_room(4,idxR)+1];
            end
            % UR
            if (cur(1,2)<W && ~isinf(low_room(5,idxR)))
                tmp(end+1,:) = [cur(1,1),cur(1,2)+1,2,cur(1,4)+ ...
                    low_room(5,idxR)+1];
            end
            % UL
            if (cur(1,2)>1 && ~isinf(low_room(2,idxR)))
                tmp(end+1,:) = [cur(1,1),cur(1,2)-1,4,cur(1,4)+ ...
                    low_room(2,idxR)+1];
            end
        end
        % If we come from down we can try R, U, L
        if (cur(1,3)==1)
            % DR
            if (cur(1,2)<W && ~isinf(low_room(6,idxR)))
                tmp(end+1,:) = [cur(1,1),cur(1,2)+1,2,cur(1,4)+ ...
                    low_room(6,idxR)+1];
            end
            % DU
            if (cur(1,1)>1 && ~isinf(low_room(4,idxR)))
                tmp(end+1,:) = [cur(1,1)-1,cur(1,2),1,cur(1,4)+ ...
                    low_room(4,idxR)+1];
            end
            % DL
            if (cur(1,2)>1 && ~isinf(low_room(3,idxR)))
                tmp(end+1,:) = [cur(1,1),cur(1,2)-1,4,cur(1,4)+ ...
                    low_room(3,idxR)+1];
            end
        end
        % If we come from right we can try L, U, D
        if (cur(1,3)==4)
            % RL
            if (cur(1,2)>1 && ~isinf(low_room(1,idxR)))
                tmp(end+1,:) = [cur(1,1),cur(1,2)-1,4,cur(1,4)+ ...
                    low_room(1,idxR)+1];
            end
            % RU
            if (cur(1,1)>1 && ~isinf(low_room(5,idxR)))
                tmp(end+1,:) = [cur(1,1)-1,cur(1,2),1,cur(1,4)+ ...
                    low_room(5,idxR)+1];
            end
            % RD
            if (cur(1,1)<H && ~isinf(low_room(6,idxR)))
                tmp(end+1,:) = [cur(1,1)+1,cur(1,2),3,cur(1,4)+ ...
                    low_room(6,idxR)+1];
            end
        end
        % Check if we had this already
        for i = 1:size(tmp,1)
            key = char(tmp(i,1:3));
            if (~isKey(seen,key) || tmp(i,4) < seen(key))
                seen(key) = tmp(i,4);
                todo(end+1,:) = tmp(i,:);
            end
        end
    end
end

% BFS through map
function [lowest] = BFSRoom(map,start,finish)
    
    % Initialization
    [H,W] = size(map);
    % Put start nodes into todo
    todo(:,1:2) = start(:,1:2); todo(:,3) = 0; todo(:,4) = 0;

    seen = dictionary(string.empty, logical.empty); 
    for i = 1:size(todo,1)
        seen(char(todo(i,1:2))) = true;
    end

    % BFS
    while (~isempty(todo))
        % Take current todo
        cur = todo(1,:);
        % Check if we reached the end
        if (all(ismember(todo(1,1:2),finish,'rows')))
            % Reached an end
            lowest = todo(1,4);
            return
        end
        % Continue
        todo(1,:) = [];
        % Do all possible steps
        tmp = [];
        % Up if we didn't just come from there and it is a '.'
        if (cur(1,1)>1)
            if (cur(1,3)~=3 && map(cur(1,1)-1,cur(1,2))=='.')
                % Set todo
                tmp(end+1,:) = [cur(1,1)-1,cur(1,2),1,cur(1,4)+1];
            end
        end
        % Right if we didn't just come from there and it is a '.'
        if (cur(1,2)<W)
            if (cur(1,3)~=4 && map(cur(1,1),cur(1,2)+1)=='.')
                % Set todo
                tmp(end+1,:) = [cur(1,1),cur(1,2)+1,2,cur(1,4)+1];
            end
        end
        % Down if we didn't just come from there and it is a '.'
        if (cur(1,1)<H)
            if (cur(1,3)~=1 && map(cur(1,1)+1,cur(1,2))=='.')
                % Set todo
                tmp(end+1,:) = [cur(1,1)+1,cur(1,2),3,cur(1,4)+1];
            end
        end
        % Left if we didn't just come from there and it is a '.'
        if (cur(1,2)>1)
            if (cur(1,3)~=2 && map(cur(1,1),cur(1,2)-1)=='.')
                % Set todo
                tmp(end+1,:) = [cur(1,1),cur(1,2)-1,4,cur(1,4)+1];
            end
        end
        % Check if we had this already
        for i = 1:size(tmp,1)
            key = char(tmp(i,1:2)); 
            if (~isKey(seen, key)) 
                seen(key) = true;
                todo(end+1,:) = tmp(i,:);
            end
        end
    end
    lowest = inf;
end

% Function to mundanely deploy a room
function [map_R] = DeployMundane(rooms,all_map,dep)

    % For the deployment we need to go through the deployment one by one
    % character and place the according maps
    map_R = '';
    [H_m,W_m] = size(all_map{1,1});
    [H_d,W_d] = size(dep);
    for i = 1:H_d
        for j = 1:W_d
            % Get indices
            idx = rooms == dep(i,j);
            % Build map
            map_R(H_m*(i-1)+1:H_m*(i-1)+H_m,W_m*(j-1)+1:W_m*(j-1)+W_m) = ...
                all_map{idx,1};
        end
    end
end

% Function to expand room T recursively
function [deploy_T] = ExpandRecursive(rooms,deployment,dep)

    % For the deployment we need to go through the deployment one by one
    % character and place the according maps
    deploy_T = '';
    [H_T,W_T] = size(dep);
    [H,W] = size(deployment{1,1});
    for i = 1:H_T
        for j = 1:W_T
            % Get indices
            idx = rooms == dep(i,j);
            % Build map
            deploy_T(H*(i-1)+1:H*(i-1)+H,W*(j-1)+1:W*(j-1)+W) = ...
                deployment{idx,1};
        end
    end
end