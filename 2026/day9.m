clc; clearvars;
% Advent of code 2026 - day 9 - part 1+2
% Open file and take needed data
file_id = fopen("day9.dat");
data = textscan(file_id,strcat('%s'), ...
    'delimiter','!','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);
% Get map
data = data{1,1};
map(1,:) = data{1,1};
% Get seed, password start and length
for i = 2:size(data,1)
    map(i,:) = data{i,1};
end
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to replace damaged traces on a PCB board.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Possible shapes
shapes = ['|','-','F','7','L','J'];
% Base pinting times
base = [2,3,5,7,11,13];

% Our mainboard has '.' for broken traces and for as many of them as
% possible we need to replace them with a proper piece
% We basically have to check each broken trace
% And do that until nothing changes anymore
changes = 1;
while(changes>0)
    % Place pieces
    [changes,map] = RepairTraces(map);
end

% Now the counting logic is also a bit more elaborate this time
result1 = 0;
for i=1:length(shapes)
    % Find the locations of our current shape
    [r,c] = find(map==shapes(i));
    % Multiply base time by position
    if (~isempty(c))
        for j = 1:length(r)
            result1 = result1+base(i)*(1+(r(j)-1)+(c(j)-1)*1000);
        end
    end
end

fprintf('%10f\n',result1)
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - We need to fix the rest of the board.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% For each remaining '.' we need to find a fix. Let's do a DFS for that
profile on
skip = 0;
[map,skip] = DFSMapFix(map,skip);

% Same counting logic
result2 = 0;
for i=1:length(shapes)
    % Find the locations of our current shape
    [r,c] = find(map==shapes(i));
    % Multiply base time by position
    if (~isempty(c))
        for j = 1:length(r)
            result2 = result2+base(i)*(1+(r(j)-1)+(c(j)-1)*1000);
        end
    end
end
fprintf('%10f\n',result2)
toc


% Function to fix remaining '.' using DFS
function [map,skip] = DFSMapFix(map,skip)
    % We always initialize with remaining '.' on the current map
    [r_tr,c_tr] = find(map=='.');
    % If we are here with no r_tr left, we found a solution
    if (isempty(r_tr))
        % We need to check if the whole loop is closed
        [closed,~] = CheckClosure(map);
        if (closed==1)
            skip = 1;
            return
        else
            skip = 0;
            return
        end
    end
    % Get all options for all '.'. That shows impossible solutions early
    % and always takes the ones with less options early which makes the DFS
    % less costly. 
    best = inf;
    for k = 1:numel(r_tr)
        opts = GetOptions(map,r_tr(k),c_tr(k));
        % Check if there is a sub-loop caused already by one of the options
        opts = FilterSubloops(map,r_tr(k),c_tr(k),opts);
        if isempty(opts)
            skip = 0; 
            return
        end
        if numel(opts) < best
            best = numel(opts); 
            r = r_tr(k); c = c_tr(k); 
            options = opts;
        end
    end
    % Go through the options
    for j=1:numel(options)
        map(r,c) = options(j);
        % Use part 1 solution here to fill everything possible
        changes = 1;
        map_tmp = map;
        while(changes>0)
            % Place pieces
            [changes,map_tmp] = RepairTraces(map_tmp);
        end
        % Check if we have a closed loop smaller than the map - for all
        % tiles changed by repairtraces
        [changed_r,changed_c] = find(map_tmp ~= map);      
        dead = false;
        for k = 1:numel(changed_r)
            [closed,looped] = CheckClosure(map_tmp, ...
                [changed_r(k),changed_c(k)]);
            if looped && ~closed
                dead = true;
                break
            end
        end
        if dead
            continue
        end
        % Otherwise, we continue
        [map_out,skip] = DFSMapFix(map_tmp,skip);
        if skip == 1
            map = map_out;
            return
        end
    end
    % No branch worked: backtrack
    skip = 0;                       
end

% Function to filter sub-loops from options directly
function options = FilterSubloops(map,r,c,options)
    keep = true(size(options));
    for k = 1:numel(options)
        map(r,c) = options(k);
        [closed,looped] = CheckClosure(map,[r,c]);
        keep(k) = ~(looped && ~closed);
    end
    options = options(keep);
end

% Function to check if loop is closed
function [closed,looped] = CheckClosure(map,start)
    if nargin < 2
        [r0, c0] = find(map ~= '#', 1);
        start = [r0, c0];
    end
    closed = false;
    looped = false;
    % First step: leave the start piece through one of its openings
    switch map(start(1), start(2))
        case {'|','7','F'}, step = [1 0];    % down
        case {'L','J'},     step = [-1 0];   % up
        case '-',           step = [0 1];    % right
        otherwise,          return           % '.', '#'
    end
    pos = [start; start + step];
    steps = 1;
    % We need to go once through the loop to see if it's closed
    while (~isequal(pos(end,:), start))
        % Check current position and go to next one
        if (map(pos(end-1,1),pos(end-1,2))=='-' && pos(end-1,2)<pos(end,2))
            % We come from left
            if (map(pos(end,1),pos(end,2))=='-')
                pos(end+1,:) = [pos(end,1),pos(end,2)+1];
            elseif (map(pos(end,1),pos(end,2))=='J')
                pos(end+1,:) = [pos(end,1)-1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='7')
                pos(end+1,:) = [pos(end,1)+1,pos(end,2)];
            end 
        elseif (map(pos(end-1,1),pos(end-1,2))=='-' && pos(end-1,2)>pos(end,2))
            % We come from right
            if (map(pos(end,1),pos(end,2))=='-')
                pos(end+1,:) = [pos(end,1),pos(end,2)-1];
            elseif (map(pos(end,1),pos(end,2))=='F')
                pos(end+1,:) = [pos(end,1)+1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='L')
                pos(end+1,:) = [pos(end,1)-1,pos(end,2)];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='|' && pos(end-1,1)<pos(end,1))
            % We come from up
            if (map(pos(end,1),pos(end,2))=='|')
                pos(end+1,:) = [pos(end,1)+1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='J')
                pos(end+1,:) = [pos(end,1),pos(end,2)-1];
            elseif (map(pos(end,1),pos(end,2))=='L')
                pos(end+1,:) = [pos(end,1),pos(end,2)+1];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='|' && pos(end-1,1)>pos(end,1))
            % We come from down
            if (map(pos(end,1),pos(end,2))=='|')
                pos(end+1,:) = [pos(end,1)-1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='F')
                pos(end+1,:) = [pos(end,1),pos(end,2)+1];
            elseif (map(pos(end,1),pos(end,2))=='7')
                pos(end+1,:) = [pos(end,1),pos(end,2)-1];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='J' && pos(end-1,1)>pos(end,1))
            % We come from down
            if (map(pos(end,1),pos(end,2))=='|')
                pos(end+1,:) = [pos(end,1)-1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='7')
                pos(end+1,:) = [pos(end,1),pos(end,2)-1];
            elseif (map(pos(end,1),pos(end,2))=='F')
                pos(end+1,:) = [pos(end,1),pos(end,2)+1];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='J' && pos(end-1,2)>pos(end,2))
            % We come from right
            if (map(pos(end,1),pos(end,2))=='-')
                pos(end+1,:) = [pos(end,1),pos(end,2)-1];
            elseif (map(pos(end,1),pos(end,2))=='F')
                pos(end+1,:) = [pos(end,1)+1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='L')
                pos(end+1,:) = [pos(end,1)-1,pos(end,2)];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='L' && pos(end-1,1)>pos(end,1))
            % We come from down
            if (map(pos(end,1),pos(end,2))=='|')
                pos(end+1,:) = [pos(end,1)-1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='7')
                pos(end+1,:) = [pos(end,1),pos(end,2)-1];
            elseif (map(pos(end,1),pos(end,2))=='F')
                pos(end+1,:) = [pos(end,1),pos(end,2)+1];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='L' && pos(end-1,2)<pos(end,2))
            % We come from left
            if (map(pos(end,1),pos(end,2))=='-')
                pos(end+1,:) = [pos(end,1),pos(end,2)+1];
            elseif (map(pos(end,1),pos(end,2))=='7')
                pos(end+1,:) = [pos(end,1)+1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='J')
                pos(end+1,:) = [pos(end,1)-1,pos(end,2)];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='F' && pos(end-1,1)<pos(end,1))
            % We come from up
            if (map(pos(end,1),pos(end,2))=='|')
                pos(end+1,:) = [pos(end,1)+1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='L')
                pos(end+1,:) = [pos(end,1),pos(end,2)+1];
            elseif (map(pos(end,1),pos(end,2))=='J')
                pos(end+1,:) = [pos(end,1),pos(end,2)-1];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='F' && pos(end-1,2)<pos(end,2))
            % We come from left
            if (map(pos(end,1),pos(end,2))=='-')
                pos(end+1,:) = [pos(end,1),pos(end,2)+1];
            elseif (map(pos(end,1),pos(end,2))=='7')
                pos(end+1,:) = [pos(end,1)+1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='J')
                pos(end+1,:) = [pos(end,1)-1,pos(end,2)];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='7' && pos(end-1,1)<pos(end,1))
            % We come from up
            if (map(pos(end,1),pos(end,2))=='|')
                pos(end+1,:) = [pos(end,1)+1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='L')
                pos(end+1,:) = [pos(end,1),pos(end,2)+1];
            elseif (map(pos(end,1),pos(end,2))=='J')
                pos(end+1,:) = [pos(end,1),pos(end,2)-1];
            end
        elseif (map(pos(end-1,1),pos(end-1,2))=='7' && pos(end-1,2)>pos(end,2))
            % We come from right
            if (map(pos(end,1),pos(end,2))=='-')
                pos(end+1,:) = [pos(end,1),pos(end,2)-1];
            elseif (map(pos(end,1),pos(end,2))=='F')
                pos(end+1,:) = [pos(end,1)+1,pos(end,2)];
            elseif (map(pos(end,1),pos(end,2))=='L')
                pos(end+1,:) = [pos(end,1)-1,pos(end,2)];
            end
        end
        % Dead end: '.'
        if size(pos,1) < 3
            return
        end
        % Keep only previous and current
        pos = pos(2:3,:);          
        steps = steps + 1;
    end
    % Check if all fields have been touched
    looped = true;
    closed = (steps == numel(map) - nnz(map=='#'));
end

% Find options for a given '.'
function options = GetOptions(map,r,c)
    % Get options -, |, L, J, 7, F
    % Get the four connecting sides that are not out of bounds
    neighbor = '';
    if (r>1) % Up
        neighbor(end+1,1) = map(r-1,c);
    end
    if (c<size(map,1)) % Right
        neighbor(end+1,1) = map(r,c+1);
    end
    if (r<size(map,2)) % Down
        neighbor(end+1,1) = map(r+1,c);
    end
    if (c>1) % Left
        neighbor(end+1,1) = map(r,c-1);
    end
    options = '';
    if (r==1)
        % Upper edge - no |, J, L
        % Check F
        if (any(neighbor(1)==['-','.','J','7']) && ...
            any(neighbor(2)==['.','L','J','|']) && ...
            any(neighbor(3)==['#','|','J','7','.']))
            options(end+1) = 'F';
        end
        % Check 7
        if (any(neighbor(1)==['#','|','L','F','.']) && ...
            any(neighbor(2)==['.','L','J','|']) && ...
            any(neighbor(3)==['.','-','F','L']))
            options(end+1) = '7';
        end
        % Check -
        if (any(neighbor(1)==['-','.','J','7']) && ...
            any(neighbor(2)==['.','F','7','#','-']) && ...
            any(neighbor(3)==['.','-','F','L','.']))
            options(end+1) = '-';
        end
    elseif (c==size(map,1))
        % Right edge - no -, L, F
        % Check J
        if (any(neighbor(1)==['|','.','F','7']) && ...
            any(neighbor(2)==['.','#','F','7','-']) && ...
            any(neighbor(3)==['-','.','F','L']))
            options(end+1) = 'J';
        end
        % Check 7
        if (any(neighbor(1)==['#','L','J','.','-']) && ...
            any(neighbor(2)==['.','L','J','|']) && ...
            any(neighbor(3)==['.','-','F','L']))
            options(end+1) = '7';
        end
        % Check |
        if (any(neighbor(1)==['|','.','F','7']) && ...
            any(neighbor(2)==['.','J','|','L']) && ...
            any(neighbor(3)==['#','J','.','7','|']))
            options(end+1) = '|';
        end
    elseif(r==size(map,2))
        % Bottom edge - no F, 7, |
        % Check J
        if (any(neighbor(1)==['|','.','F','7']) && ...
            any(neighbor(2)==['.','#','F','L','|']) && ...
            any(neighbor(3)==['-','.','F','L']))
            options(end+1) = 'J';
        end
        % Check L
        if (any(neighbor(1)==['|','.','F','7']) && ...
            any(neighbor(2)==['.','7','-','J']) && ...
            any(neighbor(3)==['.','|','J','7','#']))
            options(end+1) = 'L';
        end
        % Check -
        if (any(neighbor(1)==['#','.','L','J','-']) && ...
            any(neighbor(2)==['.','J','-','7']) && ...
            any(neighbor(3)==['L','-','.','F']))
            options(end+1) = '-';
        end
    elseif(c==1)
        % Left edge - no -, 7, J
        % Check F
        if (any(neighbor(1)==['-','.','L','J','#']) && ...
            any(neighbor(2)==['.','7','J','-']) && ...
            any(neighbor(3)==['.','L','J','|']))
            options(end+1) = 'F';
        end
        % Check L
        if (any(neighbor(1)==['.','F','7','|']) && ...
            any(neighbor(2)==['.','7','-','J']) && ...
            any(neighbor(3)==['.','-','F','7','#']))
            options(end+1) = 'L';
        end
        % Check |
        if (any(neighbor(1)==['.','F','7','|']) && ...
            any(neighbor(2)==['.','#','F','L','|']) && ...
            any(neighbor(3)==['.','L','J','|']))
            options(end+1) = '|';
        end
    else 
        % No edge
        % Check F
        if (any(neighbor(1)==['-','.','L','J','#']) && ...
            any(neighbor(2)==['.','7','J','-']) && ...
            any(neighbor(3)==['.','L','J','|']) && ...
            any(neighbor(4)==['.','7','J','|','#']))
            options(end+1) = 'F';
        end
        % Check L
        if (any(neighbor(1)==['.','F','7','|']) && ...
            any(neighbor(2)==['.','7','-','J']) && ...
            any(neighbor(3)==['.','-','F','7','#']) && ...
            any(neighbor(4)==['.','7','J','|','#']))
            options(end+1) = 'L';
        end
        % Check J
        if (any(neighbor(1)==['|','.','F','7']) && ...
            any(neighbor(2)==['.','F','L','|','#']) && ...
            any(neighbor(3)==['.','F','7','-','#']) && ...
            any(neighbor(4)==['.','L','F','-']))
            options(end+1) = 'J';
        end
        % Check 7
        if (any(neighbor(1)==['.','L','J','-','#']) && ...
            any(neighbor(2)==['.','L','F','|','#']) && ...
            any(neighbor(3)==['.','|','J','L']) && ...
            any(neighbor(4)==['.','L','F','-']))
            options(end+1) = '7';
        end
        % Check -
        if (any(neighbor(1)==['.','#','L','J','-']) && ...
            any(neighbor(2)==['.','-','J','7']) && ...
            any(neighbor(3)==['.','7','F','-','#']) && ...
            any(neighbor(4)==['.','L','F','-']))
            options(end+1) = '-';
        end
        % Check |
        if (any(neighbor(1)==['.','F','7','|']) && ...
            any(neighbor(2)==['.','#','F','L','|']) && ...
            any(neighbor(3)==['.','L','J','|']) && ...
            any(neighbor(4)==['.','7','J','|','#']))
            options(end+1) = '|';
        end
    end
end

% Function to replace broken traces
function [changes,map] = RepairTraces(map)

    % Initialize
    changes = 0;
    % Let's get each '.' first on the current map
    [r_tr,c_tr] = find(map=='.');
    for i = 1:length(r_tr)
        % Now consider all cases that we can have
        % Get the four connecting sides that are not out of bounds
        neighbor = '';
        if (r_tr(i)>1) % Up
            neighbor(end+1,1) = map(r_tr(i)-1,c_tr(i));
        end
        if (c_tr(i)<size(map,1)) % Right
            neighbor(end+1,1) = map(r_tr(i),c_tr(i)+1);
        end
        if (r_tr(i)<size(map,2)) % Down
            neighbor(end+1,1) = map(r_tr(i)+1,c_tr(i));
        end
        if (c_tr(i)>1) % Left
            neighbor(end+1,1) = map(r_tr(i),c_tr(i)-1);
        end
        % Check how many of the 4 sides are free - we can basically put a
        % piece if 1 or 2 sides are free and none if more are free
        if (sum(neighbor=='.')==1)
            % If only 1 is free we have a special situation
            % Check if we are in the corner
            if (size(neighbor,1)==2)
                % Check if we can just place the piece
                if (r_tr(i)==1 && c_tr(i)==1) % Top left
                    map(r_tr(i),c_tr(i)) = 'F';
                elseif (r_tr(i)==1 && c_tr(i)==size(map,2)) % Top right
                    map(r_tr(i),c_tr(i)) = '7';
                elseif (r_tr(i)==size(map,1) && c_tr(i)==1) % Bottom left
                    map(r_tr(i),c_tr(i)) = 'L';
                else % Bottom right
                    map(r_tr(i),c_tr(i)) = 'J';
                end
                changes = changes+1;
                continue
            % Check if we are on the edge of the map
            elseif (size(neighbor,1)==3)
                % Go through cases
                if (r_tr(i)==1) % Upper edge - no |,L,J
                    % Check which side is free
                    if (neighbor(1)=='.') % Right is free -,F
                        if (any(neighbor(3)==['L','-','F']) && ...
                            any(neighbor(2)==['F','#','7','-']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '-';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(2)==['L','|','J']) && ...
                            any(neighbor(3)==['J','7','|','#']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'F';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(2)==['L','|','J']) && ...
                            any(neighbor(3)==['F','L','-']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '7';
                            changes = changes+1;
                            continue
                        end
                    elseif (neighbor(2)=='.') % Bottom is free 7,F
                        if (any(neighbor(1)==['7','-','J']) && ...
                            any(neighbor(3)==['7','#','J','|']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'F';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['F','#','L','|']) && ...
                            any(neighbor(3)==['F','-','L']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '7';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['7','-','J']) && ...
                            any(neighbor(3)==['F','-','L']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '-';
                            changes = changes+1;
                            continue
                        end
                    else % Left is free -,7
                        if (any(neighbor(1)==['7','-','J']) && ...
                            any(neighbor(2)==['F','#','7','-']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '-';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['F','#','L','|']) && ...
                            any(neighbor(2)==['J','L','|']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '7';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['-','J','7']) && ...
                            any(neighbor(2)==['J','L','|']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'F';
                            changes = changes+1;
                            continue
                        end
                    end
                elseif (r_tr(i)==size(map,1)) % Bottom edge - no |,7,F
                    % Check which side is free
                    if (neighbor(1)=='.') % Up is free
                       if (any(neighbor(2)==['7','-','J']) && ...
                            any(neighbor(3)==['7','#','J','|']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'L';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(2)==['F','#','L','|']) && ...
                            any(neighbor(3)==['F','-','L']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'J';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(2)==['-','7','J']) && ...
                            any(neighbor(3)==['F','-','L']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '-';
                            changes = changes+1;
                            continue
                        end
                    elseif (neighbor(2)=='.') % right is free
                        if (any(neighbor(1)==['L','-','#','J']) && ...
                            any(neighbor(3)==['F','-','L']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '-';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(3)==['J','7','|','#']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'L';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(3)==['F','L','-']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'J';
                            changes = changes+1;
                            continue
                        end
                    else % Left is free
                        if (any(neighbor(1)==['L','-','#','J']) && ...
                            any(neighbor(2)==['7','-','J']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '-';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(2)==['F','L','|','#']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'J';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(2)==['-','J','7']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'L';
                            changes = changes+1;
                            continue
                        end
                    end
                elseif (c_tr(i)==1) % Left edge  - no -,7,J
                    % Check which side is free
                    if (neighbor(1)=='.') % Up is free
                       if (any(neighbor(2)==['-','J','7']) && ...
                            any(neighbor(3)==['F','7','-','#']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'L';
                            changes = changes+1;
                            continue
                       elseif (any(neighbor(2)==['F','#','|','L']) && ...
                            any(neighbor(3)==['|','L','J']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '|';
                            changes = changes+1;
                            continue  
                        elseif (any(neighbor(2)==['-','7','J']) && ...
                            any(neighbor(3)==['|','L','J']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'F';
                            changes = changes+1;
                            continue  
                       end
                    elseif (neighbor(2)=='.') % Right is free
                        if (any(neighbor(1)==['|','F','7']) && ...
                            any(neighbor(3)==['F','7','-','#']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'L';
                            changes = changes+1;
                            continue
                       elseif (any(neighbor(1)==['L','#','-','J']) && ...
                            any(neighbor(3)==['|','L','J']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'F';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['|','F','7']) && ...
                            any(neighbor(3)==['|','L','J']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '|';
                            changes = changes+1;
                            continue  
                       end
                    else % Down is free
                        if (any(neighbor(1)==['L','J','-','#']) && ...
                            any(neighbor(2)==['-','J','7']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'F';
                            changes = changes+1;
                            continue
                       elseif (any(neighbor(1)==['F','|','7']) && ...
                            any(neighbor(2)==['|','L','F','#']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '|';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['F','|','7']) && ...
                            any(neighbor(2)==['-','J','7']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'L';
                            changes = changes+1;
                            continue 
                       end
                    end
                else % Right edge - no -,F,L
                    % Check which side is free
                    if (neighbor(1)=='.') % Up is free
                       if (any(neighbor(2)==['|','J','L']) && ...
                            any(neighbor(3)==['J','7','|','#']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '|';
                            changes = changes+1;
                            continue
                       elseif (any(neighbor(2)==['F','#','-','7']) && ...
                            any(neighbor(3)==['-','L','F']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'J';
                            changes = changes+1;
                            continue 
                        elseif (any(neighbor(2)==['|','J','L']) && ...
                            any(neighbor(3)==['-','L','F']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '7';
                            changes = changes+1;
                            continue  
                       end
                    elseif (neighbor(2)=='.') % Bottom is free
                        if (any(neighbor(1)==['|','F','7']) && ...
                            any(neighbor(3)==['J','7','|','#']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '|';
                            changes = changes+1;
                            continue
                       elseif (any(neighbor(1)==['L','#','-','J']) && ...
                            any(neighbor(3)==['-','L','F']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '7';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['|','7','F']) && ...
                            any(neighbor(3)==['-','L','F']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'J';
                            changes = changes+1;
                            continue 
                       end
                    else % Left is free
                        if (any(neighbor(1)==['|','7','F']) && ...
                            any(neighbor(2)==['7','F','-','#']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = 'J';
                            changes = changes+1;
                            continue
                       elseif (any(neighbor(1)==['L','#','-','J']) && ...
                            any(neighbor(2)==['|','L','J']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '7';
                            changes = changes+1;
                            continue
                        elseif (any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(2)==['|','L','J']))
                            % Place piece
                            map(r_tr(i),c_tr(i)) = '|';
                            changes = changes+1;
                            continue
                       end
                    end
                end
            % We are somewhere in the "middle" of the map
            else
                % Check forced cases
                % We have '-' in the following cases
                if (any(neighbor(2)==['J','-','7']) && ...
                        any(neighbor(4)==['L','-','F']))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = '-';
                    changes = changes+1;
                    continue
                % We have '|' in the following cases
                elseif (any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(3)==['J','|','L']))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = '|';
                    changes = changes+1;
                    continue
                    % We have '7' in the following cases
                elseif ((any(neighbor(3)==['|','J','L']) && ...
                        any(neighbor(4)==['-','F','L'])) || ...
                        (any(neighbor(1)==['#','J','L','-']) && ...
                        any(neighbor(2)==['#','F','L','|'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = '7';
                    changes = changes+1;
                    continue
                % We have 'J' in the following cases
                elseif ((any(neighbor(1)==['F','|','7']) && ...
                        any(neighbor(4)==['F','-','L'])) || ...
                        (any(neighbor(2)==['#','F','L','|']) && ...
                        any(neighbor(3)==['#','F','7','-'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = 'J';
                    changes = changes+1;
                    continue
                % We have 'F' in the following cases
                elseif ((any(neighbor(2)==['-','J','7']) && ...
                        any(neighbor(3)==['|','J','L'])) || ...
                        (any(neighbor(1)==['#','J','L','-']) && ...
                        any(neighbor(4)==['#','7','J','|'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = 'F';
                    changes = changes+1;
                    continue
                % We have 'L' in the following cases
                elseif ((any(neighbor(1)==['F','|','7']) && ...
                        any(neighbor(2)==['J','-','7'])) || ...
                        (any(neighbor(3)==['#','F','7','-']) && ...
                        any(neighbor(4)==['#','J','7','|'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = 'L';
                    changes = changes+1;
                    continue
                end
                % We have three pieces positioned and one free
                if (neighbor(1)=='.') % Top is free
                    % I can come from left and right and down are blocked
                    if (any(neighbor(4)==['L','-','F']) && ...
                        any(neighbor(2)==['|','L','F','#']) && ...
                        any(neighbor(3)==['-','7','F','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'J';
                        changes = changes+1;
                        continue  
                    % I can come from right and down and left are blocked
                    elseif (any(neighbor(2)==['7','-','J']) && ...
                        any(neighbor(3)==['-','F','7','#']) && ...
                        any(neighbor(4)==['|','7','J','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'L';
                        changes = changes+1;
                        continue 
                    % I can come from down and right and left are blocked
                    elseif (any(neighbor(3)==['|','L','J']) && ...
                        any(neighbor(2)==['|','F','L','#']) && ...
                        any(neighbor(4)==['|','7','J','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '|';
                        changes = changes+1;
                        continue 
                    end
                elseif (neighbor(2)=='.') % Right is free                    
                    % I can come from left and up and down are blocked
                    if (any(neighbor(4)==['L','-','F']) && ...
                        any(neighbor(1)==['J','L','-','#']) && ...
                        any(neighbor(3)==['-','7','F','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '-';
                        changes = changes+1;
                        continue 
                    % I can from up and left and down are blocked
                    elseif (any(neighbor(1)==['|','7','F']) && ...
                        any(neighbor(4)==['J','7','|','#']) && ...
                        any(neighbor(3)==['-','7','F','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'L';
                        changes = changes+1;
                        continue 
                    % I can from down and up and left are blocked
                    elseif (any(neighbor(3)==['|','L','J']) && ...
                        any(neighbor(1)==['L','J','-','#']) && ...
                        any(neighbor(4)==['|','7','J','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'F';
                        changes = changes+1;
                        continue 
                    end
                elseif (neighbor(3)=='.') % Bottom is free
                    % I can come from left and up and right are blocked
                    if (any(neighbor(4)==['L','-','F']) && ...
                        any(neighbor(1)==['J','L','-','#']) && ...
                        any(neighbor(2)==['L','|','F','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '7';
                        changes = changes+1;
                        continue 
                    % I can from up and left and right are blocked
                    elseif (any(neighbor(1)==['|','7','F']) && ...
                        any(neighbor(4)==['J','7','|','#']) && ...
                        any(neighbor(2)==['|','L','F','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '|';
                        changes = changes+1;
                        continue 
                    % I can from right and up and left are blocked
                    elseif (any(neighbor(2)==['J','7','-']) && ...
                        any(neighbor(1)==['L','J','-','#']) && ...
                        any(neighbor(4)==['|','7','J','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'F';
                        changes = changes+1;
                        continue 
                    end
                else % Left is free
                    % I can come from right and up and down are blocked
                    if (any(neighbor(2)==['J','-','7']) && ...
                        any(neighbor(1)==['J','L','-','#']) && ...
                        any(neighbor(3)==['7','-','F','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '-';
                        changes = changes+1;
                        continue 
                    % I can from up and bottom and right are blocked
                    elseif (any(neighbor(1)==['|','7','F']) && ...
                        any(neighbor(3)==['F','7','-','#']) && ...
                        any(neighbor(2)==['|','L','F','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'J';
                        changes = changes+1;
                        continue 
                    % I can from bottom and up and right are blocked
                    elseif (any(neighbor(3)==['J','L','|']) && ...
                        any(neighbor(1)==['L','J','-','#']) && ...
                        any(neighbor(2)==['|','F','L','#']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '7';
                        changes = changes+1;
                        continue 
                    end
                end
            end
        elseif (sum(neighbor=='.')==2)
            % Continue checking which piece to place
            % Check if we have a corner situation
            if (size(neighbor,1)==2)
                % We can just place the piece
                if (r_tr(i)==1 && c_tr(i)==1) % Top left
                    map(r_tr(i),c_tr(i)) = 'F';
                elseif (r_tr(i)==1 && c_tr(i)==size(map,2)) % Top right
                    map(r_tr(i),c_tr(i)) = '7';
                elseif (r_tr(i)==size(map,1) && c_tr(i)==1) % Bottom left
                    map(r_tr(i),c_tr(i)) = 'L';
                else % Bottom right
                    map(r_tr(i),c_tr(i)) = 'J';
                end
                changes = changes+1;
                continue
            % Check if we are on an edge of the map
            elseif (size(neighbor,1)==3)
                % Go through cases
                if (r_tr(i)==1) % Upper edge - no |,L,J
                    % Three cases
                    % Left to right
                    if ((any(neighbor(3)==['L','-','F']) && ...
                            any(neighbor(1)==['J','-','7'])) || ...
                            any(neighbor(2)==['#','7','F','-']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '-';
                        changes = changes+1;
                        continue
                    % Left to down
                    elseif ((any(neighbor(3)==['L','-','F']) && ...
                            any(neighbor(2)==['J','|','L'])) || ...
                            (any(neighbor(1)==['L','|','#','F'])))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '7';
                        changes = changes+1;
                        continue
                    % Down to right
                    elseif ((any(neighbor(2)==['L','|','J']) && ...
                            any(neighbor(1)==['J','-','7'])) || ...
                            (any(neighbor(3)==['J','|','#','7'])))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'F';
                        changes = changes+1;
                        continue
                    end
                elseif (r_tr(i)==size(map,1)) % Bottom edge - no |,7,F
                    % Three cases
                    % Left to right
                    if ((any(neighbor(3)==['L','-','F']) && ...
                            any(neighbor(2)==['J','-','7'])) || ...
                            any(neighbor(1)==['-','#','L','J']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '-';
                        changes = changes+1;
                        continue
                    % Up to left
                    elseif ((any(neighbor(3)==['L','-','F']) && ...
                            any(neighbor(1)==['7','|','F'])) || ...
                            (any(neighbor(2)==['F','|','#','L'])))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'J';
                        changes = changes+1;
                        continue
                    % Up to right
                    elseif ((any(neighbor(2)==['7','-','J']) && ...
                            any(neighbor(1)==['7','|','F'])) || ...
                            (any(neighbor(3)==['7','|','#','J'])))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'L';
                        changes = changes+1;
                        continue
                    end
                elseif (c_tr(i)==1) % Left edge  - no -,7,J
                    % Three cases 
                    % Down to Up
                    if ((any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(3)==['J','|','L'])) || ...
                            any(neighbor(2)==['#','L','F','|']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '|';
                        changes = changes+1;
                        continue
                    % Down to right
                    elseif ((any(neighbor(2)==['7','-','J']) && ...
                            any(neighbor(3)==['J','|','L'])) || ...
                            (any(neighbor(1)==['L','-','#','J'])))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'F';
                        changes = changes+1;
                        continue
                    % Up to right
                    elseif ((any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(2)==['-','J','7'])) || ...
                            (any(neighbor(3)==['7','-','#','F'])))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'L';
                        changes = changes+1;
                        continue
                    end
                else % Right edge - no -,F,L
                    % Three cases
                    % Down to up
                    if ((any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(2)==['J','|','L'])) || ...
                            any(neighbor(3)==['#','J','|','7']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '|';
                        changes = changes+1;
                        continue
                    % Down to left
                    elseif ((any(neighbor(3)==['-','L','F']) && ...
                            any(neighbor(2)==['J','|','L'])) || ...
                            (any(neighbor(1)==['L','-','#','J'])))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '7';
                        changes = changes+1;
                        continue
                    % Up to left
                    elseif ((any(neighbor(3)==['-','L','F']) && ...
                            any(neighbor(1)==['F','|','7'])) || ...
                            (any(neighbor(2)==['7','-','#','F'])))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'J';
                        changes = changes+1;
                        continue
                    end
                end
            % We are somewhere in the "middle" of the map
            else
                % Again go through cases - we can have each case
                if ((any(neighbor(4)==['-','L','F']) && ...
                        any(neighbor(2)==['J','-','7'])) || ...
                        (any(neighbor(1)==['-','L','J','#']) && ...
                        any(neighbor(3)==['F','-','7','#'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = '-';
                    changes = changes+1;
                    continue
                elseif ((any(neighbor(1)==['|','7','F']) && ...
                        any(neighbor(3)==['J','|','L'])) || ...
                        (any(neighbor(2)==['|','L','F','#']) && ...
                        any(neighbor(4)==['J','|','7','#'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = '|';
                    changes = changes+1;
                    continue
                elseif ((any(neighbor(2)==['-','7','J']) && ...
                        any(neighbor(3)==['J','|','L'])) || ...
                        (any(neighbor(1)==['-','L','J','#']) && ...
                        any(neighbor(4)==['J','|','7','#'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = 'F';
                    changes = changes+1;
                    continue
                elseif ((any(neighbor(4)==['-','L','F']) && ...
                        any(neighbor(3)==['J','|','L'])) || ...
                        (any(neighbor(1)==['-','L','J','#']) && ...
                        any(neighbor(2)==['F','|','L','#'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = '7';
                    changes = changes+1;
                    continue
                elseif ((any(neighbor(1)==['|','7','F']) && ...
                        any(neighbor(2)==['J','-','7'])) || ...
                        (any(neighbor(3)==['-','7','F','#']) && ...
                        any(neighbor(4)==['J','|','7','#'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = 'L';
                    changes = changes+1;
                    continue
                elseif ((any(neighbor(1)==['|','7','F']) && ...
                        any(neighbor(4)==['-','F','L'])) || ...
                        (any(neighbor(2)==['|','L','F','#']) && ...
                        any(neighbor(3)==['F','-','7','#'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = 'J';
                    changes = changes+1;
                    continue
                end
            end
        elseif (sum(neighbor=='.')==0)
            % All neighbors are occupied
            % Continue checking which piece to place
            % Check if we have a corner situation
            if (size(neighbor,1)==2)
                % We can just place the piece
                if (r_tr(i)==1 && c_tr(i)==1) % Top left
                    map(r_tr(i),c_tr(i)) = 'F';
                elseif (r_tr(i)==1 && c_tr(i)==size(map,2)) % Top right
                    map(r_tr(i),c_tr(i)) = '7';
                elseif (r_tr(i)==size(map,1) && c_tr(i)==1) % Bottom left
                    map(r_tr(i),c_tr(i)) = 'L';
                else % Bottom right
                    map(r_tr(i),c_tr(i)) = 'J';
                end
                changes = changes+1;
                continue
            % Check if we are on an edge of the map
            elseif (size(neighbor,1)==3)
                % Go through cases
                if (r_tr(i)==1) % Upper edge - no |,L,J
                    % We have '-' in the following cases
                    if ((any(neighbor(3)==['L','-','F']) && ...
                            any(neighbor(1)==['J','-','7'])) || ...
                            any(neighbor(2)==['#','F','7','-']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '-';
                        changes = changes+1;
                        continue
                    % We have 'F' in the following cases
                    elseif ((any(neighbor(2)==['L','|','J']) && ...
                            any(neighbor(1)==['J','-','7'])) || ...
                            any(neighbor(3)==['#','7','J','|']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'F';   
                        changes = changes+1;
                        continue
                    % We have '7' in the following cases
                    elseif ((any(neighbor(2)==['L','|','J']) && ...
                            any(neighbor(3)==['L','-','F'])) || ...
                            any(neighbor(1)==['#','F','L','|']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '7';  
                        changes = changes+1;
                        continue
                    end
                elseif (r_tr(i)==size(map,1)) % Bottom edge - no |,7,F
                    % We have '-' in the following cases
                    if ((any(neighbor(3)==['L','-','F']) && ...
                            any(neighbor(2)==['J','-','7'])) || ...
                            any(neighbor(1)==['#','-','L','J']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '-';
                        changes = changes+1;
                        continue
                    % We have 'J' in the following cases
                    elseif ((any(neighbor(1)==['F','|','7']) && ...
                            any(neighbor(3)==['F','-','L'])) || ...
                            any(neighbor(2)==['#','F','L','|']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'J';
                        changes = changes+1;
                        continue
                    % We have 'L' in the following cases
                    elseif ((any(neighbor(1)==['F','|','7']) && ...
                            any(neighbor(2)==['J','-','7'])) || ...
                            any(neighbor(3)==['#','J','7','|']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'L';
                        changes = changes+1;
                        continue
                    end
                elseif (c_tr(i)==1) % Left edge  - no -,7,J
                    % We have '|' in the following cases
                    if ((any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(3)==['J','|','L'])) || ...
                            any(neighbor(2)==['#','F','|','L']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '|';
                        changes = changes+1;
                        continue
                    % We have 'F' in the following cases
                    elseif ((any(neighbor(2)==['-','J','7']) && ...
                            any(neighbor(3)==['|','J','L'])) || ...
                            any(neighbor(1)==['#','J','L','-']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'F';
                        changes = changes+1;
                        continue
                    % We have 'L' in the following cases
                    elseif ((any(neighbor(1)==['F','|','7']) && ...
                            any(neighbor(2)==['J','-','7'])) || ...
                            any(neighbor(3)==['#','F','7','-']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'L';
                        changes = changes+1;
                        continue
                    end
                else % Right edge - no -,F,L
                    % We have '|' in the following cases
                    if ((any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(2)==['J','|','L'])) || ...
                            any(neighbor(3)==['#','J','7','|']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '|';
                        changes = changes+1;
                        continue
                    % We have '7' in the following cases
                    elseif ((any(neighbor(2)==['|','J','L']) && ...
                            any(neighbor(3)==['-','F','L'])) || ...
                            any(neighbor(1)==['#','J','L','-']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = '7';
                        changes = changes+1;
                        continue
                    % We have 'J' in the following cases
                    elseif ((any(neighbor(1)==['F','|','7']) && ...
                            any(neighbor(3)==['F','-','L'])) || ...
                            any(neighbor(2)==['#','F','7','-']))
                        % Place piece
                        map(r_tr(i),c_tr(i)) = 'J';
                        changes = changes+1;
                        continue
                    end
                end
            % We are somewhere in the "middle" of the map
            else
                % Again go through cases - now we can have each piece
                % We have '-' in the following cases
                if ((any(neighbor(2)==['J','-','7']) && ...
                        any(neighbor(4)==['L','-','F'])) || ...
                        (any(neighbor(1)==['J','-','L','#']) && ...
                        any(neighbor(3)==['7','-','F','#'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = '-';
                    changes = changes+1;
                    continue
                % We have '|' in the following cases
                elseif ((any(neighbor(1)==['7','|','F']) && ...
                            any(neighbor(3)==['J','|','L'])) || ...
                        (any(neighbor(2)==['L','|','F','#']) && ...
                        any(neighbor(4)==['7','J','|','#'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = '|';
                    changes = changes+1;
                    continue
                    % We have '7' in the following cases
                elseif ((any(neighbor(3)==['|','J','L']) && ...
                        any(neighbor(4)==['-','F','L'])) || ...
                        (any(neighbor(1)==['#','J','L','-']) && ...
                        any(neighbor(2)==['#','F','L','|'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = '7';
                    changes = changes+1;
                    continue
                % We have 'J' in the following cases
                elseif ((any(neighbor(1)==['F','|','7']) && ...
                        any(neighbor(4)==['F','-','L'])) || ...
                        (any(neighbor(2)==['#','F','L','|']) && ...
                        any(neighbor(3)==['#','F','7','-'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = 'J';
                    changes = changes+1;
                    continue
                % We have 'F' in the following cases
                elseif ((any(neighbor(2)==['-','J','7']) && ...
                        any(neighbor(3)==['|','J','L'])) || ...
                        (any(neighbor(1)==['#','J','L','-']) && ...
                        any(neighbor(4)==['#','7','J','|'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = 'F';
                    changes = changes+1;
                    continue
                % We have 'L' in the following cases
                elseif ((any(neighbor(1)==['F','|','7']) && ...
                        any(neighbor(2)==['J','-','7'])) || ...
                        (any(neighbor(3)==['#','F','7','-']) && ...
                        any(neighbor(4)==['#','J','7','|'])))
                    % Place piece
                    map(r_tr(i),c_tr(i)) = 'L';
                    changes = changes+1;
                    continue
                end
            end
        end
    end
end