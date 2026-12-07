clc; clearvars;
% Advent of code 2026 - day 7 - part 1+2
% Open file and take needed data
file_id = fopen("day7.dat");
data = textscan(file_id,strcat('%s'), ...
    'delimiter','#','MultipleDelimsAsOne',1);
% Close file
fclose(file_id);

% Instructions
instructions = data{1,1};
% Get points out
P = {};
for i = 1:size(instructions,1)
    s = instructions{i,:};
    [~,c] = find(s=='i');
    P{end+1,1} = s(1:c-2);
    % Now we can have 'at', 'between' or 'coordinates'
    if (s(c+3)=='b')
        % We have between
        % Find points between which we are
        [~,c2] = find(s=='a');
        P{end+1,1} = s(c+11:c2-2);
        P{end+1,1} = s(c2+4:end);
    else
        % We have coordinates from another point
        % Find point from where we are 
        [~,c2] = find(s=='m');
        P{end+1,1} = s(c2+2:end);
    end
end
P = unique(strtrim(P));            
locations = NaN(numel(P), 2);

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 1 - We need to find the shovel location.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% % We need to go through instructions
% Whenever we could execute one we remove it from the list
tmp = instructions;
idx = 1;
while ~isempty(tmp)
    % Disentangle string first
    % String before 'is' is our point
    [~,c] = find(tmp{idx,:}=='i');
    P_tmp = tmp{idx,1}(1:c-2);
    % Now we can have 'at', 'between' or 'coordinates'
    if (tmp{idx,1}(c+3)=='a')
        % We have 'at' - find the comma
        [~,c2] = find(tmp{idx,:}==',');
        loc = [str2double(tmp{idx,1}(c+6:c2-1)), ...
            str2double(tmp{idx,1}(c2+1:end))];
        % We need to find the correct point
        i = find(strcmp(P(:,1), P_tmp), 1);
        % Put location
        locations(i,:) = loc;
        done = 1;
    elseif (tmp{idx,1}(c+3)=='b')
        % We have between
        % Find points between which we are
        [~,c2] = find(tmp{idx,:}=='a');
        P_tmp1 = tmp{idx,1}(c+11:c2-2);
        P_tmp2 = tmp{idx,1}(c2+4:end);
        % We need to find those points in our list
        i = find(strcmp(P(:,1), P_tmp1), 1);
        j = find(strcmp(P(:,1), P_tmp2), 1);
        % We need to check if we have both of the locations
        if (isnan(locations(i,1))||isnan(locations(j,1)))
            % We need to skip
            done = 0;
        else
            % We can get the new location
            % Find the destination point
            k = find(strcmp(P(:,1), P_tmp), 1);
            locations(k,1) = (locations(i,1)+locations(j,1))/2;
            locations(k,2) = (locations(i,2)+locations(j,2))/2;
            done = 1;
        end
    else
        % We have coordinates from another point
        % Find point from where we are 
        [~,c2] = find(tmp{idx,:}=='m');
        P_tmp2 = tmp{idx,1}(c2+2:end);
        i = find(strcmp(P(:,1), P_tmp2), 1);
        % Does this point have a location already?
        if (isnan(locations(i,1)))
            % No - we need to skip
            done = 0;
        else
            % Yes - proceed
            % Now get values
            [~,c3] = find(tmp{idx,:}==',');
            x_tmp = str2double(tmp{idx,1}(c+3:c3-1));
            y_tmp = str2double(tmp{idx,1}(c3+1:c2-5));
            % Find point for which we want to add location
            j = find(strcmp(P(:,1), P_tmp), 1);
            if (isnan(locations(j,1)))
                locations(j,1:2) = [0,0];
            end
            locations(j,1) = locations(i,1)+x_tmp;
            locations(j,2) = locations(i,2)+y_tmp;
            done = 1;
        end
    end
    % Check if we can do the first instruction, otherwise increment
    if (done==0)
        idx=idx+1;
    else
        tmp{idx,1} = [];
        tmp(cellfun('isempty', tmp)) = [];
        idx = 1;
    end
    if (idx>size(tmp,1))
        break
    end
end
% Get the result for shovel
P_tmp = 'SHOVEL';
% We need to find the correct point
i = find(strcmp(P(:,1), P_tmp), 1);

result1 = locations(i,1:2);

fprintf('%d,%d',result1(1),result1(2))
fprintf('\n')
toc

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
% Part 2 - We need to find X.
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
tic

% Unfortunately, we do not have it yet
eqns = sym([]);
pts  = sym([]);

% Make an equation out of each instruction
for idx = 1:size(tmp,1)
    % Disentangle string first
    % String before 'is' is our point
    [~,c] = find(tmp{idx,:}=='i');
    P_tmp = tmp{idx,1}(1:c-2);
    % Now we can have 'at', 'between' or 'coordinates'
    if (tmp{idx,1}(c+3)=='a')
        % We have 'at' - find the comma
        [~,c2] = find(tmp{idx,:}==',');
        loc = [str2double(tmp{idx,1}(c+6:c2-1)), ...
            str2double(tmp{idx,1}(c2+1:end))];
        neweq = sym(P_tmp,[1 2]) == loc;
    elseif (tmp{idx,1}(c+3)=='b')
        % We have between
        [~,c2] = find(tmp{idx,:}=='a');
        P_tmp2 = tmp{idx,1}(c+11:c2-2);
        P_tmp3 = tmp{idx,1}(c2+4:end);
        neweq = sym(P_tmp,[1 2]) == (sym(P_tmp2,[1 2]) + sym(P_tmp3,[1 2]))/2;
    else
        % We have coordinates from another point
        % Find point from where we are 
        [~,c2] = find(tmp{idx,:}=='m');
        P_tmp2 = tmp{idx,1}(c2+2:end);
        % Get offsets
        [~,c3] = find(tmp{idx,:}==',');
        off = [str2double(tmp{idx,1}(c+3:c3-1)), ...
               str2double(tmp{idx,1}(c3+1:c2-4))];
        neweq = sym(P_tmp,[1 2]) == sym(P_tmp2,[1 2]) + off;
    end
    eqns = [eqns, neweq];
    pts  = [pts, sym(P_tmp,[1 2])];
end

% Substitute every point Part 1 already located
known = find(~isnan(locations(:,1)));
kv = sym([]);  kx = [];
for n = known.'
    kv = [kv, sym(P{n}, [1 2])];
    kx = [kx, locations(n,:)];
end
eqns = subs(eqns, kv, kx);

% Drop equations that no longer contain unknowns
noVars = arrayfun(@(e) isempty(symvar(e)), eqns);
% bad = noVars & ~arrayfun(@isAlways, eqns);
eqns(noVars) = [];

% Solve for every remaining unknown, allowing free parameters
sol = solve(eqns, symvar(eqns), 'ReturnConditions', true);

target = 'X';
v = sym(target, [1 2]);
f1 = char(v(1));  f2 = char(v(2));

S = [sol.(f1), sol.(f2)];
result2 = double(S);
fprintf('%g,%g\n', result2(1), result2(2))

toc


